import QtQuick
import QtQuick.Layouts
import org.feathershell
import org.feathershell.ui

Page {
    title: "Displays"

    Group {
        Layout.fillWidth: true
        SettingRow {
            title: "Brightness"
            iconName: "video-display"
            subtitle: Brightness.available ? "" : "This display's brightness can't be set here"
            Slider {
                visible: Brightness.available
                width: 260
                value: Brightness.value
                onMoved: v => Brightness.value = Math.max(0.02, v)
            }
        }
        SettingRow {
            title: "Resolution, scale and arrangement"
            subtitle: "Opens KDE's display settings"
            clickable: true
            onClicked: Qt.openUrlExternally("systemsettings://kcm_kscreen")
            Label { text: "›"; dim: true; font.pixelSize: 18 }
        }
    }
    Item { Layout.fillHeight: true }
}
