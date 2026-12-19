import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

RowLayout {
    id: root

    property var barWindow
    property string screenName
    spacing: 2

    // Tray
    Repeater {
        model: SystemTray.items

        HoverButton {
            id: trayBtn
            required property SystemTrayItem modelData
            Layout.preferredWidth: 26
            Layout.preferredHeight: 22
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: trayBtn.modelData.icon
            }

            onClicked: m => {
                const item = trayBtn.modelData;
                if (m.button === Qt.LeftButton && !item.onlyMenu) {
                    item.activate();
                } else if (m.button === Qt.MiddleButton) {
                    item.secondaryActivate();
                } else if (item.hasMenu) {
                    const p = trayBtn.mapToItem(null, 0, trayBtn.height + 4);
                    item.display(root.barWindow, p.x, p.y);
                }
            }
        }
    }

    // Battery (laptops only)
    HoverButton {
        id: bat
        readonly property var dev: UPower.displayDevice
        readonly property real pct: dev ? (dev.percentage > 1 ? dev.percentage : dev.percentage * 100) : 0
        readonly property bool charging: dev?.state === UPowerDeviceState.Charging || dev?.state === UPowerDeviceState.FullyCharged
        visible: dev?.isLaptopBattery ?? false
        Layout.preferredHeight: 22
        Layout.preferredWidth: batRow.implicitWidth + 14

        RowLayout {
            id: batRow
            anchors.centerIn: parent
            spacing: 4
            Label { text: Math.round(bat.pct) + "%"; font.pixelSize: 12 }
            Icon {
                size: 18
                name: {
                    const p = bat.pct;
                    if (bat.charging) return "battery_charging_full";
                    if (p > 90) return "battery_full";
                    if (p > 70) return "battery_6_bar";
                    if (p > 50) return "battery_5_bar";
                    if (p > 35) return "battery_4_bar";
                    if (p > 20) return "battery_3_bar";
                    if (p > 10) return "battery_2_bar";
                    return "battery_alert";
                }
                color: bat.pct <= 10 && !bat.charging ? Theme.close : Theme.text
            }
        }
    }

    // Network
    HoverButton {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 22
        onClicked: ShellState.toggleControlCenter(root.screenName)
        Icon { anchors.centerIn: parent; name: Network.icon; size: 17 }
    }

    // Volume: scroll to adjust, click to mute
    HoverButton {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 22
        onClicked: Audio.toggleMute()
        Icon { anchors.centerIn: parent; name: Audio.icon; size: 17 }
        WheelHandler {
            onWheel: e => Audio.setVolume(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }

    // Control Center
    HoverButton {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 22
        active: ShellState.controlCenterOpen
        onClicked: ShellState.toggleControlCenter(root.screenName)
        Icon { anchors.centerIn: parent; name: "toggle_on"; size: 18 }
    }

    // Clock (opens the notification center)
    HoverButton {
        Layout.preferredHeight: 22
        Layout.preferredWidth: clockLabel.implicitWidth + 16
        active: ShellState.notificationCenterOpen
        onClicked: ShellState.toggleNotificationCenter(root.screenName)

        SystemClock { id: clock; precision: SystemClock.Minutes }
        Label {
            id: clockLabel
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, Config.clockFormat)
            font.weight: Font.Medium
        }
    }
}
