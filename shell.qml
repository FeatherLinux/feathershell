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
        onPressed: ShellState.toggleLauncher()
    }
    GlobalShortcut {
        appid: "feathershell"
        name: "controlcenter"
        description: "Toggle Control Center"
        onPressed: ShellState.toggleControlCenter()
    }
    GlobalShortcut {
        appid: "feathershell"
        name: "notifications"
        description: "Toggle the notification center"
        onPressed: ShellState.toggleNotificationCenter()
    }

    // CLI: qs -c feathershell ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggleLauncher(); }
    }
    IpcHandler {
        target: "controlcenter"
        function toggle(): void { ShellState.toggleControlCenter(); }
    }
    IpcHandler {
        target: "notifications"
        function toggle(): void { ShellState.toggleNotificationCenter(); }
        function dnd(): void { Notifs.dnd = !Notifs.dnd; }
    }

    IpcHandler {
        target: "debug"
        function toplevels(): string {
            return JSON.stringify(Windows.toplevels.map(t => ({
                addr: t.address, app: Windows.appIdOf(t), title: t.title,
                ws: t.workspace?.name ?? null, wl: t.wayland?.appId ?? null
            })));
        }
    }
}
