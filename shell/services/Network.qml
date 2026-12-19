pragma Singleton
import QtQuick
import Quickshell
import org.feathershell as FS

// Network state for the bar and Control Center (NetworkManager, via the
// org.feathershell module), plus icon and label helpers.
Singleton {
    readonly property bool wifiEnabled: FS.Network.wifiEnabled
    readonly property bool wifiConnected: FS.Network.wifiConnected
    readonly property string ssid: FS.Network.ssid
    readonly property int signal: FS.Network.signal
    readonly property bool wiredConnected: FS.Network.wiredConnected
    readonly property bool connected: FS.Network.connected

    readonly property string icon: {
        if (wiredConnected && !wifiConnected) return "lan";
        if (!wifiEnabled) return "wifi_off";
        if (!wifiConnected) return "wifi_find";
        if (signal > 66) return "wifi";
        if (signal > 33) return "wifi_2_bar";
        return "wifi_1_bar";
    }
    readonly property string label: {
        if (wifiConnected) return ssid;
        if (wiredConnected) return "Ethernet";
        return wifiEnabled ? "Not Connected" : "Off";
    }

    function setWifi(on) { FS.Network.wifiEnabled = on; }
}
