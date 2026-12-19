import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.feathershell.ui
import org.feathershell.settings

Page {
    title: "About"

    ColumnLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 4
        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 96
            Layout.preferredHeight: 96
            source: "computer"
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: SystemInfo.osName
            font.pixelSize: 22
            font.weight: Font.Bold
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            visible: text !== ""
            text: SystemInfo.osVersion
            dim: true
        }
    }

    Group {
        Layout.fillWidth: true
        Repeater {
            model: [
                ["Name", SystemInfo.hostName],
                ["Processor", SystemInfo.processor],
                ["Memory", SystemInfo.memory],
                ["Kernel", SystemInfo.kernel],
                ["Desktop", "FeatherShell " + SystemInfo.shellVersion + " (KWin, Qt " + SystemInfo.qtVersion + ")"]
            ]
            SettingRow {
                required property var modelData
                title: modelData[0]
                Label { text: modelData[1]; dim: true }
            }
        }
    }
    Item { Layout.fillHeight: true }
}
