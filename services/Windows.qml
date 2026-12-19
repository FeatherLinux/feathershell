pragma Singleton
import QtQuick
import Quickshell

// Window management for the dock and menus. Delegates to a compositor
// backend: HyprWindows on Hyprland, KWinWindows everywhere else (KWin).
Singleton {
    id: root

    readonly property bool hyprland: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ?? "") !== ""
    readonly property bool kwin: !hyprland

    Component { id: hyprBackend; HyprWindows {} }
    Component { id: kwinBackend; KWinWindows {} }
    readonly property var backend: (hyprland ? hyprBackend : kwinBackend).createObject(root)

    readonly property var toplevels: backend.toplevels
    readonly property string activeAppId: backend.activeAppId
    readonly property string activeTitle: backend.activeTitle
    readonly property string activeMenuService: backend.activeMenuService
    readonly property string activeMenuPath: backend.activeMenuPath
    readonly property bool canFloat: backend.canFloat
    readonly property bool canCenter: backend.canCenter
    readonly property var workspaces: backend.workspaces

    function appIdOf(t) { return backend.appIdOf(t); }
    function titleOf(t) { return backend.titleOf(t); }
    function isMinimized(t) { return backend.isMinimized(t); }
    function isActive(t) { return backend.isActive(t); }
    function windowsFor(appId) { return backend.windowsFor(appId); }
    function focus(t) { backend.focus(t); }
    function restore(t) { backend.restore(t); }
    function minimize(t) { backend.minimize(t); }
    function close(t) { backend.close(t); }
    function quitApp(appId) { backend.quitApp(appId); }
    function minimizeActive() { backend.minimizeActive(); }
    function zoomActive() { backend.zoomActive(); }
    function fullscreenActive() { backend.fullscreenActive(); }
    function floatActive() { backend.floatActive(); }
    function centerActive() { backend.centerActive(); }
    function closeActive() { backend.closeActive(); }
    function focusWorkspace(id) { backend.focusWorkspace(id); }
}
