import QtQuick
import QtQuick.Layouts

// A row of mutually exclusive options. Emits activated(index).
Rectangle {
    id: root
    property var model: []
    property int currentIndex: 0
    signal activated(int index)

    implicitWidth: row.implicitWidth + 4
    implicitHeight: 26
    radius: 7
    color: Theme.track

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 2
        spacing: 0
        Repeater {
            model: root.model
            Rectangle {
                required property var modelData
                required property int index
                Layout.fillHeight: true
                Layout.preferredWidth: Math.max(64, lbl.implicitWidth + 24)
                radius: 5
                color: index === root.currentIndex ? Theme.control : "transparent"
                Label { id: lbl; anchors.centerIn: parent; text: parent.modelData; font.weight: Font.Medium }
                MouseArea { anchors.fill: parent; onClicked: root.activated(parent.index) }
            }
        }
    }
}
