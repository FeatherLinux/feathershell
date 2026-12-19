import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One line in a Group: optional icon, title and subtitle, and a control on
// the right (the row's children). Rows after the first get a separator.
Item {
    id: root
    property string title
    property string subtitle
    property string iconName
    property bool clickable: false
    default property alias control: controlBox.data
    signal clicked()

    width: parent ? parent.width : implicitWidth
    implicitHeight: Math.max(44, text.implicitHeight + 16)

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Theme.radius - 2
        color: Theme.hover
        visible: root.clickable && mouse.containsMouse
    }
    Rectangle {
        visible: !root.Positioner.isFirstItem
        x: 12
        width: parent.width - 24
        height: 1
        color: Theme.separator
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: root.clickable
        enabled: root.clickable
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Kirigami.Icon {
            visible: root.iconName !== ""
            source: root.iconName
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
        }
        ColumnLayout {
            id: text
            Layout.fillWidth: true
            spacing: 1
            Label { text: root.title; Layout.fillWidth: true }
            Label {
                visible: root.subtitle !== ""
                text: root.subtitle
                dim: true
                font.pixelSize: Theme.fontSize - 2
                Layout.fillWidth: true
            }
        }
        Item {
            id: controlBox
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            Layout.preferredWidth: implicitWidth
            Layout.preferredHeight: implicitHeight
        }
    }
}
