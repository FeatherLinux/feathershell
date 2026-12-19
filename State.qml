pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Shared UI state: which popup or overlay is open, and on which screen.
Singleton {
    id: root

    property bool launcherOpen: false
    property bool controlCenterOpen: false
    property bool notificationCenterOpen: false

    // Bar dropdown menus: "feather", "app", "window" or "".
    property string menu: ""
    property string menuScreen: ""

    // Screen that overlays (launcher, control center, ...) open on.
    property string overlayScreen: ""

    readonly property string focusedScreen: Hyprland.focusedMonitor?.name ?? ""

    function screenByName(name) {
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
    }

    function closeAll() {
        launcherOpen = false;
        controlCenterOpen = false;
        notificationCenterOpen = false;
        menu = "";
    }

    function toggleMenu(name, screenName) {
        const wasOpen = menu === name && menuScreen === screenName;
        closeAll();
        if (!wasOpen) {
            menu = name;
            menuScreen = screenName;
        }
    }

    // A click on a bar button first clears the overlay's focus grab and then
    // reaches the button. Without this, that click would reopen the overlay at once.
    property var _dismissedAt: ({})

    function dismiss(name) {
        _dismissedAt[name] = Date.now();
        if (name === "launcher") launcherOpen = false;
        else if (name === "controlcenter") controlCenterOpen = false;
        else if (name === "notifications") notificationCenterOpen = false;
    }

    function _justDismissed(name) {
        return Date.now() - (_dismissedAt[name] ?? 0) < 300;
    }

    function _pinScreen(screenName) {
        overlayScreen = screenName || focusedScreen;
    }

    function toggleLauncher(screenName) {
        if (!launcherOpen && _justDismissed("launcher")) return;
        const v = !launcherOpen;
        closeAll();
        _pinScreen(screenName);
        launcherOpen = v;
    }

    function toggleControlCenter(screenName) {
        if (!controlCenterOpen && _justDismissed("controlcenter")) return;
        const v = !controlCenterOpen;
        closeAll();
        _pinScreen(screenName);
        controlCenterOpen = v;
    }

    function toggleNotificationCenter(screenName) {
        if (!notificationCenterOpen && _justDismissed("notifications")) return;
        const v = !notificationCenterOpen;
        closeAll();
        _pinScreen(screenName);
        notificationCenterOpen = v;
    }

    function run(cmd) {
        if (cmd && cmd.length > 0)
            Quickshell.execDetached(["sh", "-c", cmd]);
    }
}
