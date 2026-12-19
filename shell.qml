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

    // KWin: provide the global-menu registrar from startup, so apps export
    // their menus (needs the FeatherShell Qt plugin; see bin/feathershell).
    LazyLoader {
        active: Windows.kwin
        source: Windows.kwin ? "services/KWinAppMenu.qml" : ""
    }

    // Hyprland binds: bind = SUPER, SPACE, global, feathershell:launcher
    // (On KWin, bind keys to `qs -c feathershell ipc call launcher toggle`.)
    LazyLoader {
        active: Windows.hyprland
        Scope {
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
        }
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
        function state(): string {
            return JSON.stringify({ menu: ShellState.menu, menuScreen: ShellState.menuScreen,
                focused: ShellState.focusedScreen, screens: Quickshell.screens.map(s => s.name),
                activeApp: Windows.activeAppId, menuService: Windows.activeMenuService });
        }
        // e.g. `debug openMenu global-0` opens the focused app's first menu
        function openMenu(name: string): void { ShellState.debugNoGrab = name !== ""; ShellState.toggleMenu(name, ShellState.focusedScreen); }
        function toplevels(): string {
            return JSON.stringify(Windows.toplevels.map(t => ({
                app: Windows.appIdOf(t), title: Windows.titleOf(t),
                minimized: Windows.isMinimized(t), active: Windows.isActive(t)
            })));
        }
    }
}
