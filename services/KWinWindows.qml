import QtQuick
import Quickshell
import org.kde.taskmanager as TaskManager

// KWin backend for Windows (see Windows.qml), built on KDE's task manager
// library (the same one Plasma's taskbar uses).
Scope {
    id: root

    property var toplevels: []

    readonly property var active: toplevels.find(t => t.active) ?? null
    readonly property string activeAppId: active?.appId ?? ""
    readonly property string activeTitle: active?.title ?? ""
    readonly property string activeMenuService: active?.menuService ?? ""
    readonly property string activeMenuPath: active?.menuPath ?? ""
    readonly property bool canFloat: false
    readonly property bool canCenter: false

    readonly property var workspaces: (desktops.desktopIds ?? []).map((id, i) => ({
        id: id, name: desktops.desktopNames[i] ?? "", monitor: "",
        current: id === desktops.currentDesktop
    }))

    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortDisabled
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
        filterMinimized: false
    }

    TaskManager.VirtualDesktopInfo { id: desktops }

    // The model is a QAbstractItemModel; mirror it into plain JS objects.
    Connections {
        target: tasks
        function onDataChanged() { rebuild.restart(); }
        function onRowsInserted() { rebuild.restart(); }
        function onRowsRemoved() { rebuild.restart(); }
        function onModelReset() { rebuild.restart(); }
        function onLayoutChanged() { rebuild.restart(); }
    }
    Timer {
        id: rebuild
        interval: 16
        onTriggered: root.rebuildList()
    }
    Component.onCompleted: rebuildList()

    function rebuildList() {
        const R = TaskManager.AbstractTasksModel;
        const out = [];
        for (let i = 0; i < tasks.count; i++) {
            const idx = tasks.index(i, 0);
            if (!tasks.data(idx, R.IsWindow) || tasks.data(idx, R.SkipTaskbar))
                continue;
            const ids = tasks.data(idx, R.WinIdList) ?? [];
            out.push({
                key: String(ids[0] ?? ("row" + i)),
                appId: tasks.data(idx, R.AppId) ?? "",
                title: tasks.data(idx, Qt.DisplayRole) ?? "",
                active: !!tasks.data(idx, R.IsActive),
                minimized: !!tasks.data(idx, R.IsMinimized),
                menuService: tasks.data(idx, R.ApplicationMenuServiceName) ?? "",
                menuPath: tasks.data(idx, R.ApplicationMenuObjectPath) ?? ""
            });
        }
        toplevels = out;
    }

    // Finds the current model index for a window object (rows move around).
    function _index(t) {
        if (!t) return null;
        const R = TaskManager.AbstractTasksModel;
        for (let i = 0; i < tasks.count; i++) {
            const idx = tasks.index(i, 0);
            const ids = tasks.data(idx, R.WinIdList) ?? [];
            if (String(ids[0]) === t.key) return idx;
        }
        return null;
    }

    function appIdOf(t) { return t?.appId ?? ""; }
    function titleOf(t) { return t?.title ?? ""; }
    function isMinimized(t) { return !!t?.minimized; }
    function isActive(t) { return !!t?.active; }

    function sameApp(a, b) {
        return a && b && a.toLowerCase() === b.toLowerCase();
    }
    function windowsFor(appId) {
        return toplevels.filter(t => sameApp(t.appId, appId));
    }

    function focus(t) { const i = _index(t); if (i) tasks.requestActivate(i); }
    function restore(t) { focus(t); }
    function minimize(t) { const i = _index(t); if (i && !t.minimized) tasks.requestToggleMinimized(i); }
    function close(t) { const i = _index(t); if (i) tasks.requestClose(i); }
    function quitApp(appId) { for (const t of windowsFor(appId)) close(t); }

    function minimizeActive() { if (active) minimize(active); }
    function zoomActive() { const i = _index(active); if (i) tasks.requestToggleMaximized(i); }
    function fullscreenActive() { const i = _index(active); if (i) tasks.requestToggleFullScreen(i); }
    function floatActive() {}
    function centerActive() {}
    function closeActive() { if (active) close(active); }
    function focusWorkspace(id) { desktops.requestActivate(id); }
}
