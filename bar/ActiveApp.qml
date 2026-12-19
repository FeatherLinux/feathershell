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
        active: State.menu === "app" && State.menuScreen === root.screenName
        onClicked: State.toggleMenu("app", root.screenName)

        Label {
            id: appLabel
            anchors.centerIn: parent
            text: root.appName
            font.weight: Font.Bold
        }
    }

    HoverButton {
        id: windowBtn
        visible: root.appId !== ""
        Layout.preferredHeight: 22
        Layout.preferredWidth: windowLabel.implicitWidth + 20
        active: State.menu === "window" && State.menuScreen === root.screenName
        onClicked: State.toggleMenu("window", root.screenName)

        Label { id: windowLabel; anchors.centerIn: parent; text: "Window" }
    }

    MenuPopup {
        anchorItem: appBtn
        barWindow: root.barWindow
        open: State.menu === "app" && State.menuScreen === root.screenName
        onDismissed: if (State.menu === "app") State.menu = ""
        items: [
            { text: "About " + root.appName, enabled: root.appId !== "",
              action: () => State.run("notify-send -a FeatherShell '" + root.appName.replace(/'/g, "") + "' 'App ID: " + root.appId.replace(/'/g, "") + "'") },
            { separator: true },
            { text: "Hide " + root.appName, shortcut: "⌘H", enabled: root.appId !== "", action: () => Windows.minimizeActive() },
            { separator: true },
            { text: "Quit " + root.appName, shortcut: "⌘Q", enabled: root.appId !== "", action: () => Windows.quitApp(root.appId) }
        ]
    }

    MenuPopup {
        anchorItem: windowBtn
        barWindow: root.barWindow
        open: State.menu === "window" && State.menuScreen === root.screenName
        onDismissed: if (State.menu === "window") State.menu = ""
        items: [
            { text: "Minimize", action: () => Windows.minimizeActive() },
            { text: "Zoom", action: () => Windows.zoomActive() },
            { text: "Enter Full Screen", action: () => Windows.fullscreenActive() },
            { separator: true },
            { text: "Float / Tile", action: () => Windows.floatActive() },
            { text: "Center", action: () => Windows.centerActive() },
            { separator: true },
            { text: "Close Window", shortcut: "⌘W", action: () => Windows.closeActive() }
        ]
    }
}
