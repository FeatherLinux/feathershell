import QtQuick
import qs

// Rounded highlight on hover/press, like macOS menu bar items.
Rectangle {
    id: root

    property bool active: false
    property alias hovered: mouse.containsMouse
    property alias acceptedButtons: mouse.acceptedButtons
    signal clicked(var mouse)

    radius: 6
    color: active ? Theme.hover : mouse.containsMouse ? Theme.hoverSoft : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: m => root.clicked(m)
    }
}
