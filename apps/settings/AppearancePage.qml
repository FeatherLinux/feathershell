import QtQuick
import QtQuick.Layouts
import org.feathershell
import org.feathershell.ui

Page {
    title: "Appearance"

    // Light / Dark preview tiles
    Group {
        Layout.fillWidth: true
        Item {
            width: parent.width
            height: 150
            Row {
                anchors.centerIn: parent
                spacing: 28
                Repeater {
                    model: [{ name: "Light", dark: false }, { name: "Dark", dark: true }]
                    Column {
                        required property var modelData
                        spacing: 6
                        Rectangle {
                            width: 112; height: 72; radius: 8
                            color: modelData.dark ? "#1e1e1e" : "#f5f5f7"
                            border.width: FeatherSettings.darkMode === modelData.dark ? 3 : 1
                            border.color: FeatherSettings.darkMode === modelData.dark ? Theme.accent : Theme.controlBorder
                            // a tiny window with traffic lights
                            Rectangle {
                                x: 14; y: 14; width: 84; height: 44; radius: 5
                                color: modelData.dark ? "#3a3a3c" : "#ffffff"
                                Row {
                                    x: 6; y: 6; spacing: 3
                                    Repeater {
                                        model: ["#ff5f57", "#febc2e", "#28c840"]
                                        Rectangle { required property string modelData; width: 6; height: 6; radius: 3; color: modelData }
                                    }
                                }
                                Rectangle { x: 6; y: 18; width: 40; height: 5; radius: 2; color: FeatherSettings.accentColor }
                            }
                            MouseArea { anchors.fill: parent; onClicked: FeatherSettings.darkMode = parent.parent.modelData.dark }
                        }
                        Label { text: modelData.name; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
            }
        }
    }

    Group {
        Layout.fillWidth: true
        SettingRow {
            title: "Accent color"
            Row {
                spacing: 8
                Repeater {
                    model: ["#0a84ff", "#a550a7", "#f74f9e", "#ff5257", "#f7821b", "#ffc600", "#62ba46", "#8c8c8c"]
                    Rectangle {
                        required property string modelData
                        width: 18; height: 18; radius: 9
                        color: modelData
                        border.width: Qt.colorEqual(FeatherSettings.accentColor, modelData) ? 3 : 0
                        border.color: Qt.lighter(modelData, 1.5)
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: FeatherSettings.accentColor = parent.modelData }
                    }
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
}
