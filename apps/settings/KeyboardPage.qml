import QtQuick
import QtQuick.Layouts
import org.feathershell.ui

Page {
    title: "Keyboard"
    Group {
        title: "FeatherShell shortcuts"
        Layout.fillWidth: true
        Repeater {
            model: [
                { title: "Show Launcher", key: "Meta+Space" },
                { title: "Show Control Center", key: "Meta+A" },
                { title: "Show Notification Center", key: "Meta+N" }
            ]
            SettingRow {
                required property var modelData
                title: modelData.title
                Label { text: modelData.key.replace("Meta", "⌘ Super"); dim: true }
            }
        }
        SettingRow {
            title: "Change shortcuts…"
            subtitle: "Opens KDE's shortcut editor (FeatherShell is listed there)"
            clickable: true
            onClicked: Qt.openUrlExternally("systemsettings://kcm_keys")
            Label { text: "›"; dim: true; font.pixelSize: 18 }
        }
    }
    Item { Layout.fillHeight: true }
}
