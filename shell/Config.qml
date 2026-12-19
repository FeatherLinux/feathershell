pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User configuration, read from config.json next to shell.qml.
// The file is watched, so edits apply live.
Singleton {
    id: root

    property alias darkMode: adapter.darkMode
    property alias pinnedApps: adapter.pinnedApps
    property alias dockIconSize: adapter.dockIconSize
    property alias dockMagnifiedSize: adapter.dockMagnifiedSize
    property alias dockAutoHide: adapter.dockAutoHide
    property alias clockFormat: adapter.clockFormat
    property alias showWorkspaces: adapter.showWorkspaces
    property alias commands: adapter.commands

    function setDarkMode(v) {
        adapter.darkMode = v;
        file.writeAdapter();
    }

    FileView {
        id: file
        path: Quickshell.shellPath("config.json")
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property bool darkMode: false
            property list<string> pinnedApps: ["org.kde.dolphin", "kitty", "firefox"]
            property real dockIconSize: 52
            property real dockMagnifiedSize: 80
            property bool dockAutoHide: false
            property string clockFormat: "ddd MMM d   h:mm AP"
            property bool showWorkspaces: true

            property JsonObject commands: JsonObject {
                property string settings: "systemsettings"
                property string lock: "loginctl lock-session"
                property string logout: "hyprctl dispatch 'hl.dsp.exit()'"
                property string sleep: "systemctl suspend"
                property string restart: "systemctl reboot"
                property string shutdown: "systemctl poweroff"
                property string about: "kinfocenter"
            }
        }
    }
}
