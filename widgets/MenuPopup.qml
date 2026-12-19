import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

// Dropdown menu under a bar item.
// items: [{ text, action, shortcut?, enabled?, separator? }]
PopupWindow {
    id: root

    property Item anchorItem
    property var barWindow
    property var items: []
    property bool open: false
    property int menuWidth: 240
    property bool above: false   // open upward (dock menus)
    signal dismissed()

    color: "transparent"
    // The compositor closes a grabbing popup on any outside click (works on
    // both KWin and Hyprland).
    grabFocus: !ShellState.debugNoGrab
    onOpenChanged: visible = open
    onVisibleChanged: if (!visible && open) dismissed()
    Component.onCompleted: visible = open
    BackgroundEffect.blurRegion: Region { item: glass; radius: 10 }
    implicitWidth: menuWidth + 24
    implicitHeight: column.implicitHeight + 12 + 24

    anchor.item: anchorItem
    anchor.rect.x: -12
    anchor.rect.y: above ? 12 - 6 : (anchorItem ? anchorItem.height + 2 - 12 : 0)
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: above ? (Edges.Top | Edges.Right) : (Edges.Bottom | Edges.Right)

    GlassRect {
        id: glass
        anchors.fill: parent
        anchors.margins: 12
        radius: 10

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 6
            spacing: 0

            Repeater {
                model: root.items

                Item {
                    id: entry
                    required property var modelData
                    readonly property bool isSep: modelData.separator === true
                    readonly property bool enabled_: modelData.enabled !== false

                    Layout.fillWidth: true
                    implicitHeight: isSep ? 11 : 24

                    Rectangle {
                        visible: entry.isSep
                        anchors.centerIn: parent
                        width: parent.width - 16
                        height: 1
                        color: Theme.separator
                    }

                    Rectangle {
                        visible: !entry.isSep
                        anchors.fill: parent
                        radius: 5
                        color: hover.containsMouse && entry.enabled_ ? Theme.accent : "transparent"

                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.text ?? ""
                            color: !entry.enabled_ ? Theme.textDim : hover.containsMouse ? Theme.textOnAccent : Theme.text
                        }
                        Label {
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.shortcut ?? ""
                            color: hover.containsMouse && entry.enabled_ ? Theme.textOnAccent : Theme.textDim
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: entry.enabled_
                            onClicked: {
                                root.dismissed();
                                entry.modelData.action?.();
                            }
                        }
                    }
                }
            }
        }
    }
}
