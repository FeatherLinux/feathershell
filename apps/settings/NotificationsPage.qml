import QtQuick
import QtQuick.Layouts
import org.feathershell
import org.feathershell.ui

Page {
    title: "Notifications"
    Group {
        Layout.fillWidth: true
        SettingRow {
            iconName: "notifications-disabled"
            title: "Do Not Disturb"
            subtitle: "Silences notifications except urgent ones"
            Switch { checked: FeatherSettings.doNotDisturb; onToggled: FeatherSettings.doNotDisturb = !checked }
        }
    }
    Item { Layout.fillHeight: true }
}
