import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets
import org.feathershell

Item {
    id: root

    property var app
    property real size: 52
    property var dockWindow
    property bool menuOpen: false
    property real menuDismissedAt: 0

    // Dragging: the dock tracks the pointer (window coordinates).
    property bool draggable: false
    signal dragStarted()
    signal dragMoved(point p)
    signal dragEnded()
    signal dragCanceled()

    readonly property bool trash: app?.trash === true
    readonly property bool launchpad: app?.launchpad === true
    readonly property var windows: app?.windows ?? []
    readonly property bool running: windows.length > 0
    readonly property var visibleWindows: windows.filter(w => !Windows.isMinimized(w))
    readonly property bool allMinimized: running && visibleWindows.length === 0
    readonly property string name: trash ? "Trash" : launchpad ? "Launchpad" : (app?.entry?.name ?? Apps.nameFor(app?.appId))

    implicitWidth: size
    implicitHeight: size
    Behavior on size { NumberAnimation { duration: 60 } }

    IconImage {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        implicitSize: root.size
        asynchronous: true
        source: root.trash ? Quickshell.iconPath("user-trash-full", "user-trash")
            : root.launchpad ? Quickshell.iconPath("org.feathershell.launchpad", "view-app-grid")
            : root.app.entry ? Quickshell.iconPath(root.app.entry.icon, "application-x-executable")
            : Apps.iconFor(root.app.appId)
        opacity: root.allMinimized ? 0.55 : 1
        transform: Translate { id: bounce; y: 0 }
    }

    // Launch bounce
    SequentialAnimation {
        id: bounceAnim
        loops: 2
        NumberAnimation { target: bounce; property: "y"; to: -root.size * 0.35; duration: 260; easing.type: Easing.OutQuad }
        NumberAnimation { target: bounce; property: "y"; to: 0; duration: 260; easing.type: Easing.InQuad }
    }

    // Running indicator
    Rectangle {
        visible: root.running
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 1
        width: 4
        height: 4
        radius: 2
        color: Theme.text
        opacity: 0.75
    }

    // Name tooltip
    GlassRect {
        visible: mouse.containsMouse && !root.menuOpen && !mouse.dragged
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 10
        width: tip.implicitWidth + 20
        height: 24
        radius: 7
        shadow: false
        Label { id: tip; anchors.centerIn: parent; text: root.name; font.pixelSize: 12 }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        // Keep the pointer while dragging, even outside the dock.
        preventStealing: true

        property point pressPos
        property bool dragged: false
        onPressed: m => { pressPos = Qt.point(m.x, m.y); dragged = false; }
        onPositionChanged: m => {
            if (!root.draggable || !(pressedButtons & Qt.LeftButton)) return;
            if (!dragged && Math.hypot(m.x - pressPos.x, m.y - pressPos.y) > 8) {
                dragged = true;
                root.dragStarted();
            }
            if (dragged) root.dragMoved(mapToItem(null, m.x, m.y));
        }
        onReleased: if (dragged) root.dragEnded()
        onCanceled: if (dragged) { dragged = false; root.dragCanceled(); }
        Component.onDestruction: if (dragged) root.dragCanceled()
        onClicked: m => {
            if (dragged) { dragged = false; return; } // that was a drag
            if (m.button === Qt.RightButton) {
                // the right-click that dismissed the menu shouldn't reopen it
                if (!root.menuOpen && Date.now() - root.menuDismissedAt < 300) return;
                root.menuOpen = !root.menuOpen;
            }
            else if (m.button === Qt.MiddleButton) root.launch();
            else root.activate();
        }
    }

    function launch() {
        if (trash) { ShellState.run("xdg-open trash:/"); return; }
        if (launchpad) { ShellState.toggleLaunchpad(root.dockWindow.screen.name); return; }
        if (app.entry) {
            app.entry.execute();
            if (!running) bounceAnim.restart();
        }
    }

    function activate() {
        if (trash || !running) { launch(); return; }
        if (allMinimized) {
            for (const w of windows) Windows.restore(w);
            return;
        }
        // Already focused: cycle through this app's windows.
        const activeIdx = visibleWindows.findIndex(w => Windows.isActive(w));
        const next = activeIdx >= 0 ? visibleWindows[(activeIdx + 1) % visibleWindows.length] : visibleWindows[0];
        Windows.focus(next);
    }

    readonly property var menuItems: {
        if (launchpad) return [{ text: "Open Launchpad", action: () => launch() }];
        if (trash) return [{ text: "Open", action: () => launch() },
                           { text: "Empty Trash", action: () => ShellState.run("gio trash --empty") }];
        const items = windows.map(w => ({
            text: (Windows.isMinimized(w) ? "◇ " : "") + (Windows.titleOf(w) || name),
            action: () => Windows.focus(w)
        }));
        if (items.length) items.push({ separator: true });
        if (app.entry) items.push({ text: running ? "New Window" : "Open", action: () => launch() });
        // Pinned entries are keyed by desktop-file id (the dock's app.key).
        const pinId = app.entry?.id ?? app.key;
        items.push(app.pinned
            ? { text: "Remove from Dock", action: () => FeatherSettings.unpin(app.key) }
            : { text: "Keep in Dock", action: () => FeatherSettings.pin(pinId) });
        if (running) {
            items.push({ text: "Hide", action: () => { for (const w of visibleWindows) Windows.minimize(w); } });
            items.push({ separator: true });
            items.push({ text: "Quit", action: () => { for (const w of windows) Windows.close(w); } });
        }
        return items;
    }

    MenuPopup {
        anchorItem: root
        barWindow: root.dockWindow
        above: true
        menuWidth: 220
        open: root.menuOpen
        items: root.menuItems
        onDismissed: { root.menuOpen = false; root.menuDismissedAt = Date.now(); }
    }
}
