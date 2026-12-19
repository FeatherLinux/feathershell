import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.feathershell.ui

Window {
    id: win
    property string page: "wifi"

    width: 860
    height: 600
    minimumWidth: 720
    minimumHeight: 460
    visible: true
    title: sections.find(s => s.id === page)?.name ?? "FeatherShell Settings"
    color: Theme.window

    readonly property var sections: [
        { id: "wifi", name: "Wi-Fi", icon: "network-wireless-symbolic", color: "#0a84ff", component: wifi },
        { id: "bluetooth", name: "Bluetooth", icon: "network-bluetooth", color: "#0a84ff", component: bluetooth },
        { id: "sound", name: "Sound", icon: "audio-volume-high", color: "#ff375f", component: sound, gap: true },
        { id: "displays", name: "Displays", icon: "monitor", color: "#0a84ff", component: displays },
        { id: "appearance", name: "Appearance", icon: "color-picker", color: "#1d1d1f", component: appearance, gap: true },
        { id: "wallpaper", name: "Wallpaper", icon: "preferences-desktop-wallpaper", color: "#32ade6", component: wallpaper },
        { id: "dock", name: "Desktop & Dock", icon: "view-app-grid-symbolic", color: "#1d1d1f", component: dock },
        { id: "notifications", name: "Notifications", icon: "notifications", color: "#ff3b30", component: notifications },
        { id: "keyboard", name: "Keyboard", icon: "input-keyboard-virtual", color: "#8e8e93", component: keyboard, gap: true },
        { id: "about", name: "About", icon: "help-about", color: "#8e8e93", component: about }
    ]

    Component { id: wifi; WifiPage {} }
    Component { id: bluetooth; BluetoothPage {} }
    Component { id: sound; SoundPage {} }
    Component { id: displays; DisplaysPage {} }
    Component { id: appearance; AppearancePage {} }
    Component { id: wallpaper; WallpaperPage {} }
    Component { id: dock; DockPage {} }
    Component { id: notifications; NotificationsPage {} }
    Component { id: keyboard; KeyboardPage {} }
    Component { id: about; AboutPage {} }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 230
            color: Theme.sidebar

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 2

                TextField {
                    id: search
                    Layout.fillWidth: true
                    Layout.bottomMargin: 8
                    placeholderText: "Search"
                    onAccepted: {
                        const hit = win.sections.find(s => s.name.toLowerCase().includes(text.toLowerCase()));
                        if (hit) win.page = hit.id;
                    }
                }
                Repeater {
                    model: win.sections.filter(s => search.text === "" || s.name.toLowerCase().includes(search.text.toLowerCase()))
                    SidebarItem {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.topMargin: modelData.gap && search.text === "" ? 10 : 0
                        text: modelData.name
                        iconName: modelData.icon
                        iconColor: modelData.color === "#1d1d1f" && Theme.dark ? "#48484a" : modelData.color
                        selected: win.page === modelData.id
                        onClicked: win.page = modelData.id
                    }
                }
                Item { Layout.fillHeight: true }
            }
            Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Theme.separator }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            sourceComponent: (win.sections.find(s => s.id === win.page) ?? win.sections[0]).component
        }
    }
}
