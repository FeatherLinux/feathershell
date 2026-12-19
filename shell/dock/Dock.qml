import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets
import Quickshell.Widgets
import org.feathershell

// Bottom dock: Launchpad, pinned apps, then running apps that aren't pinned,
// then Trash.
PanelWindow {
    id: dock

    required property var modelData
    screen: modelData

    readonly property real base: Config.dockIconSize
    readonly property real maxSize: Config.dockMagnifiedSize
    readonly property real spacing: 6
    readonly property real pad: 6
    readonly property real bottomGap: 6
    readonly property real sepWidth: 17
    readonly property real shelfHeight: base + pad * 2

    property bool menuOpen: false
    readonly property bool revealed: !Config.dockAutoHide || hover.hovered || menuOpen || dragging || externalDrop

    anchors { bottom: true; left: true; right: true }
    // Taller while dragging, so the dragged icon can be drawn above the dock.
    implicitHeight: maxSize + pad * 2 + bottomGap + 40 + (dragging ? 260 : 0)
    exclusiveZone: Config.dockAutoHide ? 0 : shelfHeight + bottomGap
    color: "transparent"

    WlrLayershell.namespace: "feathershell-dock"
    BackgroundEffect.blurRegion: Region { item: shelf; radius: Theme.radiusLarge }
    WlrLayershell.layer: WlrLayer.Top

    // Only the shelf (or a thin strip when hidden) takes input.
    mask: Region { item: hitArea }

    Item {
        id: hitArea
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: shelf.width
        height: !dock.revealed ? 4
            : hover.hovered || dock.dragging ? dock.height
            : dock.shelfHeight + dock.bottomGap
    }

    // ---- model -------------------------------------------------------------

    function matchesPinned(t, id, entry) {
        const app = Windows.appIdOf(t).toLowerCase();
        if (!app) return false;
        if (app === id.toLowerCase()) return true;
        if (entry?.startupClass && app === entry.startupClass.toLowerCase()) return true;
        return Apps.entryFor(app)?.id === id;
    }

    readonly property var apps: {
        const tops = Windows.toplevels;
        const used = [];
        const out = [];
        for (const id of Config.pinnedApps) {
            const entry = DesktopEntries.byId(id);
            const wins = tops.filter(t => matchesPinned(t, id, entry));
            used.push(...wins);
            out.push({ key: id, entry: entry, appId: entry?.startupClass || id, windows: wins, pinned: true });
        }
        const groups = {};
        for (const t of tops) {
            if (used.includes(t)) continue;
            const app = Windows.appIdOf(t);
            if (!app) continue;
            const k = app.toLowerCase();
            if (!groups[k]) {
                groups[k] = { key: k, entry: Apps.entryFor(app), appId: app, windows: [], pinned: false };
                out.push(groups[k]);
            }
            groups[k].windows.push(t);
        }
        return out;
    }

    // ---- drag and drop -----------------------------------------------------
    // Dragging an icon along the dock reorders it; dragging a pinned icon up
    // out of the dock removes it. Apps dragged in from the Launchpad, or
    // .desktop files from a file manager, are pinned where they're dropped.

    property string dragKey: ""          // app being dragged from the dock
    property var dragApp: null
    property point dragPoint: Qt.point(0, 0) // window coordinates
    property bool externalDrop: false    // something is being dragged over us
    property int dropIndex: -1           // position among the other apps

    readonly property bool dragging: dragKey !== ""
    readonly property real shelfTop: height - bottomGap - shelfHeight
    readonly property bool dragOut: dragging && dragPoint.y < shelfTop - 40
    readonly property bool canPinDragged: dragApp !== null && (dragApp.pinned || !!dragApp.entry)
    readonly property bool showGap: (dragging && !dragOut && canPinDragged) || externalDrop
    readonly property int pinnedCount: apps.filter(a => a.pinned && a.key !== dragKey).length
    // Lets icons slide over to open and close the gap; off otherwise so
    // magnification follows the pointer directly.
    readonly property bool animateLayout: dragging || externalDrop || settleTimer.running

    function updateDropIndex(x) {
        const slot = base + spacing;
        // Items from the left: Launchpad, then the apps (with the gap).
        const p = x - layout.start - slot;
        dropIndex = Math.max(0, Math.min(pinnedCount, Math.round((p - base / 2) / slot)));
    }

    function startDrag(app) {
        dragApp = app;
        dragKey = app.key;
        // The gap opens where the icon was.
        dropIndex = Math.min(apps.findIndex(a => a.key === app.key), pinnedCount);
    }

    function moveDrag(point) {
        dragPoint = point;
        if (!dragOut) updateDropIndex(point.x);
    }

    // The pinned list with `id` placed at `index` (among the other pinned apps).
    function pinAt(id, index) {
        const list = Config.pinnedApps.filter(p => p !== id);
        list.splice(Math.max(0, Math.min(index, list.length)), 0, id);
        FeatherSettings.pinnedApps = list;
    }

    function endDrag() {
        if (!dragging) return;
        const app = dragApp;
        if (dragOut) {
            if (app.pinned) {
                poof.show(dragPoint, ghostIcon.source);
                FeatherSettings.unpin(app.key);
            }
        } else if (canPinDragged) {
            pinAt(app.pinned ? app.key : (app.entry?.id ?? app.key), dropIndex);
        }
        settleTimer.restart();
        dragKey = "";
        dragApp = null;
        dropIndex = -1;
    }

    function cancelDrag() {
        dragKey = "";
        dragApp = null;
        dropIndex = -1;
    }

    // Desktop-file id from a drop: our own drags carry it directly; files
    // from a file manager carry a .desktop path.
    function droppedAppId(drop) {
        if (drop.formats.includes("application/x-feathershell-app"))
            return drop.getDataAsString("application/x-feathershell-app");
        for (const u of drop.urls ?? []) {
            const path = decodeURIComponent(u.toString().replace(/^file:\/\//, ""));
            if (path.endsWith(".desktop")) {
                const id = path.split("/").pop().replace(/\.desktop$/, "");
                if (DesktopEntries.byId(id)) return id;
            }
        }
        return "";
    }

    Timer { id: settleTimer; interval: 250 }

    // ---- layout ------------------------------------------------------------
    // Slots from left to right: Launchpad, apps (with a gap while dropping),
    // separator, Trash. Icons magnify around the cursor like macOS.

    readonly property var slots: {
        const out = [{ kind: "launchpad" }];
        let k = 0;
        apps.forEach((a, i) => {
            if (a.key === dragKey) return;
            if (showGap && k === dropIndex) out.push({ kind: "gap" });
            out.push({ kind: "app", index: i });
            k++;
        });
        if (showGap && k === dropIndex) out.push({ kind: "gap" });
        out.push({ kind: "sep" });
        out.push({ kind: "trash" });
        return out;
    }

    function slotOf(kind, index) {
        return slots.findIndex(s => s.kind === kind && (index === undefined || s.index === index));
    }

    readonly property real hoverX: hover.hovered && !dragging && !externalDrop ? hover.point.position.x : -1

    function magnified(center) {
        if (hoverX < 0) return base;
        const d = Math.abs(hoverX - center);
        const range = base * 3;
        if (d >= range) return base;
        return base + (maxSize - base) * (Math.cos(Math.PI * d / range) + 1) / 2;
    }

    readonly property var layout: {
        const n = slots.length;
        const baseW = slots.map(s => s.kind === "sep" ? sepWidth - spacing : base);
        const baseTotal = baseW.reduce((a, b) => a + b, 0) + spacing * (n - 1);
        let x = (width - baseTotal) / 2;
        const start = x;
        const sizes = [];
        for (let k = 0; k < n; k++) {
            sizes.push(slots[k].kind === "sep" ? baseW[k] : magnified(x + baseW[k] / 2));
            x += baseW[k] + spacing;
        }
        const total = sizes.reduce((a, b) => a + b, 0) + spacing * (n - 1);
        const xs = [];
        let ax = (width - total) / 2;
        for (let k = 0; k < n; k++) {
            xs.push(ax);
            ax += sizes[k] + spacing;
        }
        return { xs: xs, sizes: sizes, total: total, start: start };
    }

    // ---- view --------------------------------------------------------------

    Item {
        id: content
        anchors.fill: parent

        HoverHandler { id: hover }

        transform: Translate {
            y: dock.revealed ? 0 : dock.shelfHeight + dock.bottomGap + 4
            Behavior on y { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
        }

        GlassRect {
            id: shelf
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: dock.bottomGap
            width: dock.layout.total + dock.pad * 2
            height: dock.shelfHeight
            radius: Theme.radiusLarge
            color: Theme.dockBg
            Behavior on width { enabled: dock.animateLayout; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        }

        // Items sit on the shelf's floor at their slot's x.
        component Slot: DockItem {
            id: item
            property int slot: -1
            readonly property real floorY: dock.height - dock.bottomGap - dock.pad
            // (The slot list can briefly run ahead of the layout while apps change.)
            readonly property bool placed: slot >= 0 && slot < dock.layout.xs.length
            x: placed ? dock.layout.xs[slot] : x
            y: floorY - size
            size: placed ? dock.layout.sizes[slot] : dock.base
            dockWindow: dock
            Behavior on x { enabled: dock.animateLayout; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        }

        Slot {
            slot: dock.slotOf("launchpad")
            app: ({ key: "launchpad", launchpad: true, windows: [], pinned: true, entry: null, appId: "" })
        }

        Repeater {
            model: dock.apps

            Slot {
                required property var modelData
                required property int index
                app: modelData
                slot: dock.slotOf("app", index)
                // The dragged icon stays (hidden) so it keeps the pointer grab.
                opacity: modelData.key === dock.dragKey ? 0 : 1
                draggable: true
                onMenuOpenChanged: dock.menuOpen = menuOpen
                onDragStarted: dock.startDrag(modelData)
                onDragMoved: p => dock.moveDrag(p)
                onDragEnded: dock.endDrag()
                onDragCanceled: dock.cancelDrag()
            }
        }

        // separator before Trash
        Rectangle {
            readonly property int slot: dock.slotOf("sep")
            x: dock.layout.xs[slot] + (dock.layout.sizes[slot] - width) / 2
            y: dock.height - dock.bottomGap - dock.pad - dock.base * 0.9
            width: 1
            height: dock.base * 0.8
            color: Theme.separator
            Behavior on x { enabled: dock.animateLayout; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        }

        Slot {
            slot: dock.slotOf("trash")
            app: ({ key: "trash", trash: true, windows: [], pinned: true, entry: null, appId: "", name: "Trash" })
        }

        DropArea {
            anchors.fill: parent
            keys: ["application/x-feathershell-app", "text/uri-list"]
            onEntered: d => {
                if (!dock.droppedAppId(d)) { d.accepted = false; return; }
                dock.externalDrop = true;
                dock.updateDropIndex(d.x);
            }
            onPositionChanged: d => dock.updateDropIndex(d.x)
            onExited: { dock.externalDrop = false; dock.dropIndex = -1; }
            onDropped: d => {
                const id = dock.droppedAppId(d);
                if (id) {
                    dock.pinAt(id, dock.dropIndex);
                    d.accept(Qt.CopyAction);
                }
                settleTimer.restart();
                dock.externalDrop = false;
                dock.dropIndex = -1;
            }
        }
    }

    // The icon under the pointer while dragging from the dock.
    Item {
        visible: dock.dragging
        x: dock.dragPoint.x - dock.base / 2
        y: dock.dragPoint.y - dock.base / 2
        width: dock.base
        height: dock.base
        IconImage {
            id: ghostIcon
            anchors.fill: parent
            source: !dock.dragApp ? ""
                : dock.dragApp.entry ? Quickshell.iconPath(dock.dragApp.entry.icon, "application-x-executable")
                : Apps.iconFor(dock.dragApp.appId)
            opacity: 0.9
        }
        GlassRect {
            visible: dock.dragOut && (dock.dragApp?.pinned ?? false)
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: 8
            width: removeLabel.implicitWidth + 20
            height: 24
            radius: 7
            shadow: false
            Label { id: removeLabel; anchors.centerIn: parent; text: "Remove"; font.pixelSize: 12 }
        }
    }

    // A puff when an icon is dragged off the dock.
    IconImage {
        id: poof
        visible: opacity > 0
        opacity: 0
        width: dock.base
        height: dock.base
        function show(point, src) {
            source = src;
            x = point.x - width / 2;
            y = point.y - height / 2;
            poofAnim.restart();
        }
        ParallelAnimation {
            id: poofAnim
            NumberAnimation { target: poof; property: "opacity"; from: 0.9; to: 0; duration: 280; easing.type: Easing.OutQuad }
            NumberAnimation { target: poof; property: "scale"; from: 1; to: 1.8; duration: 280; easing.type: Easing.OutQuad }
        }
    }
}
