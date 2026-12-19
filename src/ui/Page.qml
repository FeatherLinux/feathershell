import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts

// A scrolling settings page with a title. Put Groups inside.
QQC.ScrollView {
    id: root
    property string title
    default property alias content: column.data

    contentWidth: availableWidth
    clip: true

    ColumnLayout {
        id: column
        x: 24
        width: root.availableWidth - 48
        spacing: 18

        Item { Layout.preferredHeight: 4 }
        Label {
            text: root.title
            font.pixelSize: 20
            font.weight: Font.Bold
        }
    }
}
