import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

// Stacked banners in the top-right corner of the focused screen.
PanelWindow {
    id: win

    screen: ShellState.screenByName(ShellState.focusedScreen)
    visible: Notifs.popups.length > 0 && !ShellState.notificationCenterOpen
    anchors { top: true; right: true }
    margins { top: 4; right: 4 }
    exclusionMode: ExclusionMode.Normal
    implicitWidth: 360 + 24
    implicitHeight: Math.max(1, column.implicitHeight + 24)
    color: "transparent"

    WlrLayershell.namespace: "feathershell-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    mask: Region { item: column }

    ColumnLayout {
        id: column
        x: 12
        y: 12
        width: 360
        spacing: 8

        Repeater {
            model: Notifs.popups.slice(-5).reverse()

            NotificationCard {
                required property var modelData
                Layout.fillWidth: true
                notif: modelData
                popup: true
                onExpired: Notifs.removePopup(modelData)

                // slide in from the right
                transform: Translate { id: slide; x: 380 }
                Component.onCompleted: slideIn.start()
                NumberAnimation {
                    id: slideIn
                    target: slide
                    property: "x"
                    to: 0
                    duration: 260
                    easing.type: Easing.OutCubic
                }

                TapHandler {
                    onTapped: {
                        const n = modelData;
                        const def = n.actions.find(a => a.identifier === "default");
                        if (def) def.invoke();
                        Notifs.removePopup(n);
                    }
                }
            }
        }
    }
}
