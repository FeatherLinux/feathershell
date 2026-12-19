import QtQuick
import QtQuick.Effects
import qs

// Translucent rounded panel with a hairline border and soft shadow.
// Hyprland blurs what is behind it (see the layer rules in hypr/feathershell.conf).
Item {
    id: root

    property color color: Theme.panelBg
    property real radius: Theme.radius
    property bool shadow: true
    default property alias content: inner.data

    RectangularShadow {
        anchors.fill: bg
        visible: root.shadow
        radius: root.radius
        blur: 28
        spread: 0
        offset.y: 8
        color: Theme.shadow
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root.radius
        color: root.color
        border.width: 1
        border.color: Theme.stroke
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
