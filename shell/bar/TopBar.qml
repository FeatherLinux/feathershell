import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.widgets

// macOS-style menu bar: feather menu, bold app name, Window menu on the left;
// workspaces, tray, status icons, Control Center and clock on the right.
PanelWindow {
    id: bar

    required property var modelData
    screen: modelData
    readonly property string screenName: modelData.name

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: "transparent"

    WlrLayershell.namespace: "feathershell-bar"
    BackgroundEffect.blurRegion: Region { item: barBg }
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        id: barBg
        anchors.fill: parent
        color: Theme.barBg
        Behavior on color { ColorAnimation { duration: Theme.anim } }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.separator
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 2

        // Feather menu
        HoverButton {
            id: logoBtn
            Layout.preferredWidth: 34
            Layout.preferredHeight: 22
            active: ShellState.menu === "feather" && ShellState.menuScreen === bar.screenName
            onClicked: ShellState.toggleMenu("feather", bar.screenName)
            FeatherLogo { anchors.centerIn: parent; width: 15; height: 15 }
        }

        ActiveApp {
            barWindow: bar
            screenName: bar.screenName
        }

        Item { Layout.fillWidth: true }

        Workspaces {
            visible: Config.showWorkspaces
            screenName: bar.screenName
        }

        StatusArea {
            barWindow: bar
            screenName: bar.screenName
        }
    }

    FeatherMenu {
        anchorItem: logoBtn
        barWindow: bar
        open: ShellState.menu === "feather" && ShellState.menuScreen === bar.screenName
        onDismissed: ShellState.dismissMenu("feather")
    }
}
