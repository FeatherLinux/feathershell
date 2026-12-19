import QtQuick

// Horizontal slider. Emits moved(value) while dragging; bind `value` to your state.
Item {
    id: root
    property real from: 0
    property real to: 1
    property real value: 0
    property real stepSize: 0
    signal moved(real value)

    implicitWidth: 200
    implicitHeight: 22

    readonly property real ratio: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        x: knob.width / 2
        width: parent.width - knob.width
        height: 4
        radius: 2
        color: Theme.track
        Rectangle {
            width: parent.width * root.ratio
            height: parent.height
            radius: 2
            color: Theme.accent
        }
    }
    Rectangle {
        id: knob
        width: 20
        height: 20
        radius: 10
        anchors.verticalCenter: parent.verticalCenter
        x: track.width * root.ratio
        color: "white"
        border.width: 0.5
        border.color: Qt.rgba(0, 0, 0, 0.18)
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function update(mx) {
            let r = Math.max(0, Math.min(1, (mx - knob.width / 2) / track.width));
            let v = root.from + r * (root.to - root.from);
            if (root.stepSize > 0)
                v = Math.round(v / root.stepSize) * root.stepSize;
            root.moved(v);
        }
        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => { if (pressed) update(mouse.x); }
    }
}
