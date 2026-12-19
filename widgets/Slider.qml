import QtQuick
import qs

// macOS Control Center style slider: a thick rounded track with an icon inside.
Item {
    id: root

    property real value: 0
    property string icon: ""
    signal moved(real value)

    implicitHeight: 26

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
        clip: true

        Rectangle {
            width: Math.max(track.height, track.width * root.value)
            height: parent.height
            radius: height / 2
            color: Theme.dark ? "#f5f5f7" : "#ffffff"
            border.width: Theme.dark ? 0 : 1
            border.color: Theme.stroke
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: Theme.animFast } }
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            x: 6
            name: root.icon
            size: 15
            color: "#6e6e73"
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        function update(mx) {
            root.moved(Math.max(0, Math.min(1, mx / width)));
        }
        onPressed: m => update(m.x)
        onPositionChanged: m => { if (pressed) update(m.x); }
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
