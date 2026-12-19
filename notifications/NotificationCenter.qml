import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.services
import qs.widgets

// Notification history plus a date header, opened by clicking the clock (Super+N).
LazyLoader {
    active: ShellState.notificationCenterOpen

    PanelWindow {
        id: win

        screen: ShellState.screenByName(ShellState.overlayScreen)
        anchors { top: true; right: true; bottom: true }
        margins { top: 4; right: 4; bottom: 8 }
        exclusionMode: ExclusionMode.Normal
        implicitWidth: 380 + 24
        color: "transparent"

        WlrLayershell.namespace: "feathershell-notificationcenter"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            active: true
            windows: [win]
            onCleared: ShellState.dismiss("notifications")
        }

        SystemClock { id: clock; precision: SystemClock.Minutes }

        Item {
            anchors.fill: parent
            anchors.margins: 12
            focus: true
            Keys.onEscapePressed: ShellState.notificationCenterOpen = false

            ColumnLayout {
                anchors.fill: parent
                spacing: 10

                // Date widget
                GlassRect {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 96
                    radius: Theme.radiusLarge
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 0
                        Label {
                            text: Qt.formatDateTime(clock.date, "dddd").toUpperCase()
                            color: Theme.close
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        Label {
                            text: Qt.formatDateTime(clock.date, "MMMM d")
                            font.pixelSize: 26
                            font.weight: Font.Light
                        }
                        Label {
                            text: Qt.formatDateTime(clock.date, "h:mm AP")
                            color: Theme.textDim
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 4
                    Layout.rightMargin: 4
                    Label {
                        Layout.fillWidth: true
                        text: "Notifications"
                        font.weight: Font.Bold
                        color: Theme.dark ? Theme.text : "#ffffff"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, Theme.dark ? 0 : 0.35)
                    }
                    Rectangle {
                        visible: Notifs.history.length > 0
                        implicitWidth: clearLabel.implicitWidth + 16
                        implicitHeight: 22
                        radius: 11
                        color: Theme.panelBg
                        Label { id: clearLabel; anchors.centerIn: parent; text: "Clear All"; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: Notifs.clearAll() }
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: Notifs.history.slice().reverse()
                    topMargin: 6
                    leftMargin: 6

                    delegate: NotificationCard {
                        required property var modelData
                        width: ListView.view.width - 12
                        notif: modelData
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 30
                        visible: parent.count === 0
                        text: "No Notifications"
                        color: Theme.dark ? Theme.textDim : "#ffffff"
                    }
                }
            }
        }
    }
}
