import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Sidebar entry: a white symbol on a colored rounded square, then a label.
Rectangle {
    id: root
    property string text
    property string iconName
    property color iconColor: Theme.accent
    property bool selected: false
    signal clicked()

    implicitHeight: 30
    radius: 6
    color: selected ? Theme.accent : (mouse.containsMouse ? Theme.hover : "transparent")

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 8
        Rectangle {
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            radius: 5
            color: root.iconColor
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 14
                height: 14
                source: root.iconName
                isMask: true
                color: "white"
            }
        }
        Label {
            text: root.text
            Layout.fillWidth: true
            color: root.selected ? "white" : Theme.text
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
