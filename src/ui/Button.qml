import QtQuick

// Push button. `highlighted` makes it the accent-colored default action.
Rectangle {
    id: root
    property string text
    property bool highlighted: false
    property bool destructive: false
    signal clicked()

    implicitWidth: Math.max(72, label.implicitWidth + 24)
    implicitHeight: 26
    radius: 6
    opacity: enabled ? 1 : 0.45
    color: highlighted ? (mouse.pressed ? Qt.darker(Theme.accent, 1.15) : Theme.accent)
                       : (mouse.pressed ? Theme.hover : Theme.control)
    border.width: highlighted ? 0 : 1
    border.color: Theme.controlBorder

    Label {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.highlighted ? "white" : (root.destructive ? Theme.negative : Theme.text)
        font.weight: Font.Medium
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
