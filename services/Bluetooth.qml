pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth adapter state via Quickshell's native BlueZ binding.
Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var connectedDevices: adapter ? adapter.devices.values.filter(d => d.connected) : []

    readonly property string label: {
        if (!available) return "Unavailable";
        if (!enabled) return "Off";
        if (connectedDevices.length === 1) return connectedDevices[0].name;
        if (connectedDevices.length > 1) return connectedDevices.length + " Devices";
        return "On";
    }

    function toggle() {
        if (adapter) adapter.enabled = !adapter.enabled;
    }
}
