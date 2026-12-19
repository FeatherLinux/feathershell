pragma Singleton
import QtQuick
import Quickshell
import org.feathershell

// User settings, from ~/.config/feathershell/feathershell.conf (shared with
// FeatherShell Settings and the platform theme; changes apply live).
Singleton {
    readonly property bool darkMode: FeatherSettings.darkMode
    readonly property color accentColor: FeatherSettings.accentColor
    readonly property var pinnedApps: FeatherSettings.pinnedApps
    readonly property real dockIconSize: FeatherSettings.dockIconSize
    readonly property real dockMagnifiedSize: FeatherSettings.dockMagnification ? FeatherSettings.dockMagnifiedSize : FeatherSettings.dockIconSize
    readonly property bool dockAutoHide: FeatherSettings.dockAutoHide
    readonly property string clockFormat: FeatherSettings.clockFormat
    readonly property bool showWorkspaces: FeatherSettings.showWorkspaces

    function setDarkMode(v) { FeatherSettings.darkMode = v; }

    // Session actions (not user settings).
    readonly property var commands: ({
        settings: "feathershell-settings",
        about: "feathershell-settings about",
        lock: "loginctl lock-session",
        logout: "feathershell-session --logout",
        sleep: "systemctl suspend",
        restart: "systemctl reboot",
        shutdown: "systemctl poweroff"
    })
}
