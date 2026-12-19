//@ pragma UseQApplication
//@ pragma IconTheme breeze

import QtQuick
import Quickshell
import Quickshell.Io
import org.feathershell
import qs
import qs.services
import qs.background
import qs.bar
import qs.dock
import qs.controlcenter
import qs.launcher
import qs.launchpad
import qs.notifications

ShellRoot {
    // Wallpaper, menu bar and dock on every monitor
    Variants {
        model: Quickshell.screens
        Background {}
    }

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
    Launchpad {}
    NotificationCenter {}
    NotificationPopups {}

    // Provide the global-menu registrar from startup, so apps export their menus.
    AppMenuService {}

    // System-wide keys (KDE global shortcuts; rebind in FeatherShell Settings > Keyboard).
    GlobalShortcut {
        name: "launcher"; text: "Show Launcher"; defaultKey: "Meta+Space"
        onActivated: ShellState.toggleLauncher()
    }
    GlobalShortcut {
        name: "launchpad"; text: "Show Launchpad"; defaultKey: "Meta+Shift+Space"
        onActivated: ShellState.toggleLaunchpad()
    }
    GlobalShortcut {
        name: "controlcenter"; text: "Show Control Center"; defaultKey: "Meta+A"
        onActivated: ShellState.toggleControlCenter()
    }
    GlobalShortcut {
        name: "notifications"; text: "Show Notification Center"; defaultKey: "Meta+N"
        onActivated: ShellState.toggleNotificationCenter()
    }

    // CLI: qs -c feathershell ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggleLauncher(); }
    }
    IpcHandler {
        target: "launchpad"
        function toggle(): void { ShellState.toggleLaunchpad(); }
    }
    IpcHandler {
        target: "controlcenter"
        function toggle(): void { ShellState.toggleControlCenter(); }
    }
    IpcHandler {
        target: "notifications"
        function toggle(): void { ShellState.toggleNotificationCenter(); }
        function dnd(): void { Notifs.setDnd(!Notifs.dnd); }
    }

    IpcHandler {
        target: "debug"
        function state(): string {
            return JSON.stringify({ menu: ShellState.menu, menuScreen: ShellState.menuScreen,
                focused: ShellState.focusedScreen, screens: Quickshell.screens.map(s => s.name),
                activeApp: Windows.activeAppId, menuService: Windows.activeMenuService,
                dark: FeatherSettings.darkMode, themeDark: Theme.dark,
                launchpad: ShellState.launchpadOpen, launchpadDragging: ShellState.launchpadDragging });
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
