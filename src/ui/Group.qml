import QtQuick

// Inset rounded group of SettingRows, like macOS System Settings.
Rectangle {
    id: root
    property string title
    default property alias content: column.data

    implicitHeight: (title ? header.height + 6 : 0) + column.implicitHeight
    color: "transparent"

    Label {
        id: header
        visible: root.title !== ""
        text: root.title
        font.weight: Font.DemiBold
        height: visible ? 18 : 0
        leftPadding: 2
    }
    Rectangle {
        y: root.title ? header.height + 6 : 0
        width: parent.width
        height: column.implicitHeight
        radius: Theme.radius
        color: Theme.card
        border.width: 1
        border.color: Theme.cardBorder

        Column {
            id: column
            width: parent.width
        }
    }
}
