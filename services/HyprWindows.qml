import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Hyprland backend for Windows (see Windows.qml). "Minimized" windows are
// parked on the special workspace `special:minimized` (yellow traffic light).
Scope {
    id: root

    readonly property string minimizedWorkspace: "special:minimized"
    readonly property var toplevels: Hyprland.toplevels.values

    readonly property string activeAppId: ToplevelManager.activeToplevel?.appId
        ?? appIdOf(Hyprland.activeToplevel)
    readonly property string activeTitle: ToplevelManager.activeToplevel?.title
        ?? Hyprland.activeToplevel?.title ?? ""

    readonly property string activeMenuService: ""
    readonly property string activeMenuPath: ""
    readonly property bool canFloat: true
    readonly property bool canCenter: true

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0)
        .map(w => ({ id: w.id, name: w.name, monitor: w.monitor?.name ?? "",
                     current: w.id === w.monitor?.activeWorkspace?.id }))

    function titleOf(t) { return t?.title ?? ""; }
    function isActive(t) { return t === Hyprland.activeToplevel; }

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

    // Hyprland 0.57 dispatches are Lua expressions (hl.dsp.*).
    function dispatch(expr) {
        Hyprland.dispatch(expr);
    }
    function sel(t) {
        return `'address:${addr(t)}'`;
    }

    function focus(t) {
        if (isMinimized(t)) restore(t);
        else dispatch(`hl.dsp.focus({ window = ${sel(t)} })`);
    }

    function restore(t) {
        const ws = Hyprland.focusedWorkspace?.id ?? 1;
        dispatch(`hl.dsp.window.move({ workspace = ${ws}, window = ${sel(t)} })`);
        dispatch(`hl.dsp.focus({ window = ${sel(t)} })`);
    }

    function minimize(t) {
        dispatch(`hl.dsp.window.move({ workspace = '${minimizedWorkspace}', follow = false, window = ${sel(t)} })`);
    }

    function close(t) {
        dispatch(`hl.dsp.window.close({ window = ${sel(t)} })`);
    }

    // Active-window actions used by the bar's Window menu.
    function minimizeActive() {
        dispatch(`hl.dsp.window.move({ workspace = '${minimizedWorkspace}', follow = false })`);
    }
    function zoomActive() { dispatch("hl.dsp.window.fullscreen({ mode = 'maximized' })"); }
    function fullscreenActive() { dispatch("hl.dsp.window.fullscreen()"); }
    function floatActive() { dispatch("hl.dsp.window.float({ action = 'toggle' })"); }
    function centerActive() { dispatch("hl.dsp.window.center()"); }
    function closeActive() { dispatch("hl.dsp.window.close()"); }
    function focusWorkspace(id) { dispatch(`hl.dsp.focus({ workspace = ${id} })`); }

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
