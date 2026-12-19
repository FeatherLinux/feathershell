import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

// Spotlight-style app search. Super+Space toggles it, Esc closes it, Enter launches.
LazyLoader {
    active: ShellState.launcherOpen

    PanelWindow {
        id: win

        screen: ShellState.screenByName(ShellState.overlayScreen)
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.namespace: "feathershell-launcher"
        BackgroundEffect.blurRegion: Region { item: panel; radius: 16 }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        property var results: Apps.search(input.text)
        property int selected: 0
        onResultsChanged: selected = 0

        function launchSelected() {
            const app = results[selected];
            if (!app) return;
            ShellState.launcherOpen = false;
            Apps.launch(app);
        }

        // Click outside to close
        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.launcherOpen = false
        }

        GlassRect {
            id: panel
            width: 680
            height: 56 + (list.count > 0 ? Math.min(list.count, 8) * 48 + 13 : 0)
            x: (parent.width - width) / 2
            y: parent.height * 0.22
            radius: 16
            Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

            // Swallow clicks so they don't close the launcher
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    Layout.leftMargin: 18
                    Layout.rightMargin: 18
                    spacing: 12

                    Icon { name: "search"; size: 24; color: Theme.textDim }

                    TextInput {
                        id: input
                        Layout.fillWidth: true
                        focus: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.textOnAccent
                        font.family: Theme.font
                        font.pixelSize: 22
                        font.weight: Font.Light
                        clip: true

                        Text {
                            anchors.fill: parent
                            visible: input.text.length === 0
                            text: "Search Apps"
                            color: Theme.textDim
                            font: input.font
                        }

                        Keys.onEscapePressed: ShellState.launcherOpen = false
                        Keys.onReturnPressed: win.launchSelected()
                        Keys.onEnterPressed: win.launchSelected()
                        Keys.onUpPressed: win.selected = Math.max(0, win.selected - 1)
                        Keys.onDownPressed: win.selected = Math.min(win.results.length - 1, win.selected + 1)
                        Keys.onTabPressed: win.selected = (win.selected + 1) % Math.max(1, win.results.length)
                    }
                }

                Rectangle {
                    visible: list.count > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Theme.separator
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 6
                    clip: true
                    model: win.results
                    currentIndex: win.selected
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool current: index === win.selected

                        width: list.width
                        height: 48
                        radius: 9
                        color: current ? Theme.accent : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 12
                            spacing: 12

                            IconImage {
                                implicitSize: 32
                                asynchronous: true
                                source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                Label {
                                    Layout.fillWidth: true
                                    text: row.modelData.name
                                    font.pixelSize: 14
                                    color: row.current ? Theme.textOnAccent : Theme.text
                                }
                                Label {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: row.modelData.genericName || row.modelData.comment || ""
                                    font.pixelSize: 11
                                    color: row.current ? "#ccffffff" : Theme.textDim
                                }
                            }
                            Label {
                                visible: row.current
                                text: "↩"
                                color: Theme.textOnAccent
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: win.selected = row.index
                            onClicked: win.launchSelected()
                        }
                    }
                }
            }
        }
    }
}
