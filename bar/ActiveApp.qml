import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.widgets

// Bold name of the focused app plus the menus that act on it.
RowLayout {
    id: root

    property var barWindow
    property string screenName

    readonly property string appId: Windows.activeAppId
    readonly property string appName: appId ? Apps.nameFor(appId) : "Desktop"
    spacing: 2

    HoverButton {
        id: appBtn
        Layout.preferredHeight: 22
        Layout.preferredWidth: appLabel.implicitWidth + 20
        active: ShellState.menu === "app" && ShellState.menuScreen === root.screenName
        onClicked: ShellState.toggleMenu("app", root.screenName)

        Label {
            id: appLabel
            anchors.centerIn: parent
            text: root.appName
            font.weight: Font.Bold
        }
    }

    // The focused app's own menus (File, Edit, ...), on KWin. The loader keeps
    // the shell working when the FeatherShell Qt plugin isn't installed.
    Loader {
        id: globalMenu
        active: Windows.kwin && Windows.activeMenuService !== ""
        source: "GlobalMenu.qml"
        Layout.preferredHeight: 22
        Layout.preferredWidth: item ? item.implicitWidth : 0
        onLoaded: {
            item.barWindow = root.barWindow;
            item.screenName = root.screenName;
        }
    }
    readonly property bool hasGlobalMenu: globalMenu.status === Loader.Ready && (globalMenu.item?.hasItems ?? false)

    HoverButton {
        id: windowBtn
        visible: root.appId !== "" && !root.hasGlobalMenu
        Layout.preferredHeight: 22
        Layout.preferredWidth: windowLabel.implicitWidth + 20
        active: ShellState.menu === "window" && ShellState.menuScreen === root.screenName
        onClicked: ShellState.toggleMenu("window", root.screenName)

        Label { id: windowLabel; anchors.centerIn: parent; text: "Window" }
    }

    MenuPopup {
        anchorItem: appBtn
        barWindow: root.barWindow
        open: ShellState.menu === "app" && ShellState.menuScreen === root.screenName
        onDismissed: ShellState.dismissMenu("app")
        items: [
            { text: "About " + root.appName, enabled: root.appId !== "",
              action: () => ShellState.run("notify-send -a FeatherShell '" + root.appName.replace(/'/g, "") + "' 'App ID: " + root.appId.replace(/'/g, "") + "'") },
            { separator: true },
            { text: "Hide " + root.appName, shortcut: "⌘H", enabled: root.appId !== "", action: () => Windows.minimizeActive() },
            { separator: true },
            { text: "Quit " + root.appName, shortcut: "⌘Q", enabled: root.appId !== "", action: () => Windows.quitApp(root.appId) }
        ]
    }

    MenuPopup {
        anchorItem: windowBtn
        barWindow: root.barWindow
        open: ShellState.menu === "window" && ShellState.menuScreen === root.screenName
        onDismissed: ShellState.dismissMenu("window")
        items: [
            { text: "Minimize", action: () => Windows.minimizeActive() },
            { text: "Zoom", action: () => Windows.zoomActive() },
            { text: "Enter Full Screen", action: () => Windows.fullscreenActive() },
            { separator: true },
            { text: "Float / Tile", action: () => Windows.floatActive(), available: Windows.canFloat },
            { text: "Center", action: () => Windows.centerActive(), available: Windows.canCenter },
            { separator: true, available: Windows.canFloat || Windows.canCenter },
            { text: "Close Window", shortcut: "⌘W", action: () => Windows.closeActive() }
        ].filter(i => i.available !== false)
    }
}
