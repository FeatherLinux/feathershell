import QtQuick
import QtQuick.Layouts
import org.kde.bluezqt as BluezQt
import org.feathershell.ui

Page {
    id: page
    title: "Bluetooth"
    readonly property var adapter: BluezQt.Manager.usableAdapter ?? BluezQt.Manager.adapters[0] ?? null
    readonly property var devices: BluezQt.Manager.devices
    readonly property var paired: devices.filter(d => d.paired)
    readonly property var nearby: devices.filter(d => !d.paired && d.name !== "")

    // Look for new devices while the page is open.
    onAdapterChanged: if (adapter && adapter.powered && !adapter.discovering) adapter.startDiscovery()
    Component.onCompleted: if (adapter && adapter.powered && !adapter.discovering) adapter.startDiscovery()
    Component.onDestruction: if (adapter && adapter.discovering) adapter.stopDiscovery()

    Group {
        Layout.fillWidth: true
        SettingRow {
            iconName: "preferences-system-bluetooth"
            title: "Bluetooth"
            subtitle: !BluezQt.Manager.operational ? "Bluetooth service isn't running"
                    : !page.adapter ? "No Bluetooth hardware found"
                    : page.adapter.powered ? "On · visible as “" + page.adapter.name + "”" : "Off"
            Switch {
                enabled: page.adapter !== null
                checked: page.adapter?.powered ?? false
                onToggled: page.adapter.powered = !checked
            }
        }
    }

    component DeviceRow: SettingRow {
        required property var modelData
        width: parent.width
        title: modelData.name
        subtitle: modelData.connected ? "Connected" : (modelData.paired ? "Not connected" : "")
        iconName: modelData.icon || "preferences-system-bluetooth"
        Row {
            spacing: 8
            Button {
                visible: modelData.paired
                text: modelData.connected ? "Disconnect" : "Connect"
                onClicked: modelData.connected ? modelData.disconnectFromDevice() : modelData.connectToDevice()
            }
            Button {
                visible: modelData.paired
                text: "Forget"
                destructive: true
                onClicked: page.adapter.removeDevice(modelData)
            }
            Button {
                visible: !modelData.paired
                text: "Pair"
                onClicked: { modelData.trusted = true; modelData.pair(); }
            }
        }
    }

    Group {
        visible: (page.adapter?.powered ?? false) && page.paired.length > 0
        title: "My Devices"
        Layout.fillWidth: true
        Repeater { model: page.paired; DeviceRow {} }
    }
    Group {
        visible: page.adapter?.powered ?? false
        title: "Nearby Devices"
        Layout.fillWidth: true
        Repeater { model: page.nearby; DeviceRow {} }
        SettingRow {
            visible: page.nearby.length === 0
            title: page.adapter?.discovering ? "Searching…" : "No devices found"
        }
    }
    Item { Layout.fillHeight: true }
}
