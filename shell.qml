//@ pragma UseQApplication
//@ pragma IconTheme breeze

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs
import qs.services
import qs.bar
import qs.dock
import qs.controlcenter
import qs.launcher
import qs.notifications

ShellRoot {
    // One menu bar and dock per monitor
    Variants {
        model: Quickshell.screens
        TopBar {}
    }

    Variants {
        model: Quickshell.screens
        Dock {}
    }

    ControlCenter {}
    Launcher {}
    NotificationCenter {}
    NotificationPopups {}

    // Hyprland binds: bind = SUPER, SPACE, global, feathershell:launcher
    GlobalShortcut {
        appid: "feathershell"
        name: "launcher"
        description: "Toggle the app launcher"
        onPressed: State.toggleLauncher()
    }
    GlobalShortcut {
        appid: "feathershell"
        name: "controlcenter"
        description: "Toggle Control Center"
        onPressed: State.toggleControlCenter()
    }
    GlobalShortcut {
        appid: "feathershell"
        name: "notifications"
        description: "Toggle the notification center"
        onPressed: State.toggleNotificationCenter()
    }

    // CLI: qs -c feathershell ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { State.toggleLauncher(); }
    }
    IpcHandler {
        target: "controlcenter"
        function toggle(): void { State.toggleControlCenter(); }
    }
    IpcHandler {
        target: "notifications"
        function toggle(): void { State.toggleNotificationCenter(); }
        function dnd(): void { Notifs.dnd = !Notifs.dnd; }
    }
}
