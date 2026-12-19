pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Backlight brightness via brightnessctl. `available` is false on desktops
// without a backlight or when brightnessctl isn't installed.
Singleton {
    id: root

    property bool available: false
    property real value: 1

    function refresh() {
        if (!getProc.running) getProc.running = true;
    }

    function set(v) {
        v = Math.max(0.01, Math.min(1, v));
        value = v;
        Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(v * 100) + "%"]);
    }

    Component.onCompleted: refresh()

    Process {
        id: getProc
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                // device,class,current,percent%,max
                const p = text.trim().split("\n")[0]?.split(",") ?? [];
                if (p.length >= 5 && parseInt(p[4]) > 0) {
                    root.available = true;
                    root.value = parseInt(p[2]) / parseInt(p[4]);
                } else {
                    root.available = false;
                }
            }
        }
        onExited: code => { if (code !== 0) root.available = false; }
    }

    // Picks up changes made by brightness keys.
    Timer {
        interval: 5000
        running: root.available
        repeat: true
        onTriggered: root.refresh()
    }
}
