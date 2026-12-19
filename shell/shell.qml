//@ pragma UseQApplication
//@ pragma IconTheme breeze

import QtQuick
import Quickshell
import Quickshell.Io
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

    // Provide the global-menu registrar from startup, so apps export their menus.
    AppMenuService {}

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
