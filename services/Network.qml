pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Network state from NetworkManager (nmcli). Refreshes whenever
// `nmcli monitor` reports a change.
Singleton {
    id: root

    property bool wifiEnabled: false
    property bool wifiConnected: false
    property string ssid: ""
    property int signal: 0
    property bool wiredConnected: false

    readonly property bool connected: wifiConnected || wiredConnected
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

    function refresh() {
        if (!statusProc.running) statusProc.running = true;
    }

    function setWifi(on) {
        wifiEnabled = on;
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]);
    }

    // nmcli -t escapes ':' inside fields as '\:'.
    function splitFields(line) {
        return line.replace(/\\:/g, "\u0001").split(":").map(s => s.replace(/\u0001/g, ":"));
    }

    Component.onCompleted: refresh()

    Process {
        id: statusProc
        command: ["sh", "-c",
            "echo \"R $(nmcli -t -f WIFI general)\"; " +
            "nmcli -t -f TYPE,STATE device | sed 's/^/D /'; " +
            "nmcli -t -f ACTIVE,SSID,SIGNAL device wifi list --rescan no | grep '^yes' | sed 's/^/W /'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let wifiOn = false, wired = false, wifiConn = false, ssid = "", sig = 0;
                for (const raw of text.split("\n")) {
                    const kind = raw.slice(0, 2), line = raw.slice(2);
                    if (kind === "R ") {
                        wifiOn = line.trim() === "enabled";
                    } else if (kind === "D ") {
                        const f = root.splitFields(line);
                        if (f[0] === "ethernet" && f[1] === "connected") wired = true;
                        if (f[0] === "wifi" && f[1] === "connected") wifiConn = true;
                    } else if (kind === "W ") {
                        const f = root.splitFields(line);
                        ssid = f[1] ?? "";
                        sig = parseInt(f[2] ?? "0") || 0;
                    }
                }
                root.wifiEnabled = wifiOn;
                root.wiredConnected = wired;
                root.wifiConnected = wifiConn;
                root.ssid = ssid;
                root.signal = sig;
            }
        }
    }

    Process {
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: debounce.restart()
        }
    }

    Timer {
        id: debounce
        interval: 400
        onTriggered: root.refresh()
    }

    // Signal strength drifts without monitor events.
    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
}
