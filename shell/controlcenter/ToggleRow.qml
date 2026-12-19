import QtQuick
import QtQuick.Layouts
import qs
import qs.widgets

// Round icon button plus title and status text (Wi-Fi, Bluetooth, ...).
Item {
    id: root

    property string icon
    property string title
    property string subtitle
    property bool on: false
    property bool compact: false   // vertical layout for small tiles
    signal toggled()

    implicitHeight: compact ? 70 : 40

    GridLayout {
        anchors.fill: parent
        columns: root.compact ? 1 : 2
        rowSpacing: 4
        columnSpacing: 10

        Rectangle {
            Layout.alignment: root.compact ? Qt.AlignHCenter : Qt.AlignVCenter
            Layout.preferredWidth: 30
            Layout.preferredHeight: 30
            radius: 15
            color: root.on ? Theme.accent : Theme.hover
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: 17
                color: root.on ? Theme.textOnAccent : Theme.text
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggled()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: root.compact ? Qt.AlignHCenter : Qt.AlignVCenter
            spacing: 0
            Label {
                Layout.fillWidth: true
                horizontalAlignment: root.compact ? Text.AlignHCenter : Text.AlignLeft
                text: root.title
                font.weight: Font.DemiBold
                font.pixelSize: 12
            }
            Label {
                Layout.fillWidth: true
                visible: root.subtitle !== ""
                horizontalAlignment: root.compact ? Text.AlignHCenter : Text.AlignLeft
                text: root.subtitle
                color: Theme.textDim
                font.pixelSize: 11
            }
        }
    }
}
