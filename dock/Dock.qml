import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets

// Bottom dock: pinned apps, then running apps that aren't pinned, then Trash.
// Icons magnify around the cursor like macOS.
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
    readonly property bool revealed: !Config.dockAutoHide || hover.hovered || menuOpen

    anchors { bottom: true; left: true; right: true }
    implicitHeight: maxSize + pad * 2 + bottomGap + 40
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
            : hover.hovered ? dock.height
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

    // ---- magnification -----------------------------------------------------

    readonly property int count: apps.length + 1 // + Trash
    readonly property real baseRowWidth: count * base + (count - 1) * spacing + sepWidth
    readonly property real hoverX: hover.hovered ? hover.point.position.x : -1

    function sizeFor(i) {
        if (hoverX < 0) return base;
        const start = (width - baseRowWidth) / 2;
        const center = start + i * (base + spacing) + base / 2 + (i >= apps.length ? sepWidth : 0);
        const d = Math.abs(hoverX - center);
        const range = base * 3;
        if (d >= range) return base;
        return base + (maxSize - base) * (Math.cos(Math.PI * d / range) + 1) / 2;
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
            width: row.width + dock.pad * 2
            height: dock.shelfHeight
            radius: Theme.radiusLarge
            color: Theme.dockBg
        }

        RowLayout {
            id: row
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: shelf.bottom
            anchors.bottomMargin: dock.pad
            spacing: dock.spacing

            Repeater {
                model: dock.apps

                DockItem {
                    required property var modelData
                    required property int index
                    Layout.alignment: Qt.AlignBottom
                    app: modelData
                    size: dock.sizeFor(index)
                    dockWindow: dock
                    onMenuOpenChanged: dock.menuOpen = menuOpen
                }
            }

            // separator before Trash
            Item {
                Layout.alignment: Qt.AlignBottom
                Layout.preferredWidth: dock.sepWidth - dock.spacing
                Layout.preferredHeight: dock.base
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: parent.height * 0.8
                    color: Theme.separator
                }
            }

            DockItem {
                Layout.alignment: Qt.AlignBottom
                app: ({ key: "trash", trash: true, windows: [], pinned: true,
                        entry: null, appId: "", name: "Trash" })
                size: dock.sizeFor(dock.apps.length)
                dockWindow: dock
            }
        }
    }
}
