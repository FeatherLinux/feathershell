pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Hyprland window helpers for the dock and menus. "Minimized" windows are
// parked on the special workspace `special:minimized` (yellow traffic light).
Singleton {
    id: root

    readonly property string minimizedWorkspace: "special:minimized"
    readonly property var toplevels: Hyprland.toplevels.values

    readonly property string activeAppId: ToplevelManager.activeToplevel?.appId
        ?? appIdOf(Hyprland.activeToplevel)
    readonly property string activeTitle: ToplevelManager.activeToplevel?.title
        ?? Hyprland.activeToplevel?.title ?? ""

    function appIdOf(t) {
        if (!t) return "";
        return t.wayland?.appId || t.lastIpcObject?.class || "";
    }

    function isMinimized(t) {
        return t?.workspace?.name === minimizedWorkspace;
    }

    function addr(t) {
        const a = String(t.address);
        return a.startsWith("0x") ? a : "0x" + a;
    }

    function sameApp(a, b) {
        return a && b && a.toLowerCase() === b.toLowerCase();
    }

    function windowsFor(appId) {
        return toplevels.filter(t => sameApp(appIdOf(t), appId));
    }

    function focus(t) {
        if (isMinimized(t)) restore(t);
        else Hyprland.dispatch("focuswindow address:" + addr(t));
    }

    function restore(t) {
        const ws = Hyprland.focusedWorkspace?.id ?? 1;
        Hyprland.dispatch(`movetoworkspace ${ws},address:${addr(t)}`);
    }

    function minimize(t) {
        Hyprland.dispatch(`movetoworkspacesilent ${minimizedWorkspace},address:${addr(t)}`);
    }

    function close(t) {
        Hyprland.dispatch("closewindow address:" + addr(t));
    }

    // Active-window actions used by the bar's Window menu.
    function minimizeActive() {
        Hyprland.dispatch(`movetoworkspacesilent ${minimizedWorkspace}`);
    }
    function zoomActive() { Hyprland.dispatch("fullscreen 1"); }
    function fullscreenActive() { Hyprland.dispatch("fullscreen 0"); }
    function floatActive() { Hyprland.dispatch("togglefloating"); }
    function centerActive() { Hyprland.dispatch("centerwindow"); }
    function closeActive() { Hyprland.dispatch("killactive"); }

    function quitApp(appId) {
        for (const t of windowsFor(appId)) close(t);
    }

    // Workspace membership isn't always pushed; refresh on window events.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "movewindowv2", "windowtitle"].includes(event.name))
                refresh.restart();
        }
    }

    Timer {
        id: refresh
        interval: 50
        onTriggered: Hyprland.refreshToplevels()
    }
}
