pragma Singleton
import QtQuick
import Quickshell
import org.feathershell as FS

// Backlight brightness (logind, via the org.feathershell module).
Singleton {
    readonly property bool available: FS.Brightness.available
    readonly property real value: FS.Brightness.value
    function set(v) { FS.Brightness.value = Math.max(0.01, Math.min(1, v)); }
}
