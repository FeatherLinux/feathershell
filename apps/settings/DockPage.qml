import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.feathershell
import org.feathershell.ui

Page {
    title: "Desktop & Dock"

    Group {
        title: "Dock"
        Layout.fillWidth: true
        SettingRow {
            title: "Size"
            Slider {
                width: 220
                from: 32; to: 80; stepSize: 2
                value: FeatherSettings.dockIconSize
                onMoved: v => {
                    FeatherSettings.dockIconSize = v;
                    if (FeatherSettings.dockMagnifiedSize < v) FeatherSettings.dockMagnifiedSize = v;
                }
            }
        }
        SettingRow {
            title: "Magnification"
            Switch { checked: FeatherSettings.dockMagnification; onToggled: FeatherSettings.dockMagnification = !checked }
        }
        SettingRow {
            visible: FeatherSettings.dockMagnification
            title: "Magnified size"
            Slider {
                width: 220
                from: FeatherSettings.dockIconSize; to: 128; stepSize: 2
                value: FeatherSettings.dockMagnifiedSize
                onMoved: v => FeatherSettings.dockMagnifiedSize = v
            }
        }
        SettingRow {
            title: "Automatically hide and show the Dock"
            Switch { checked: FeatherSettings.dockAutoHide; onToggled: FeatherSettings.dockAutoHide = !checked }
        }
    }

    Group {
        title: "Apps in the Dock"
        Layout.fillWidth: true
        Repeater {
            model: FeatherSettings.pinnedApps
            SettingRow {
                required property string modelData
                required property int index
                title: modelData
                Row {
                    spacing: 6
                    Button {
                        text: "↑"
                        implicitWidth: 30
                        enabled: index > 0
                        onClicked: {
                            const a = FeatherSettings.pinnedApps.slice();
                            a.splice(index - 1, 0, a.splice(index, 1)[0]);
                            FeatherSettings.pinnedApps = a;
                        }
                    }
                    Button { text: "Remove"; onClicked: FeatherSettings.unpin(modelData) }
                }
            }
        }
        SettingRow {
            visible: FeatherSettings.pinnedApps.length === 0
            title: "Right-click an app in the Dock to keep it there."
        }
    }

    Group {
        title: "Menu Bar"
        Layout.fillWidth: true
        SettingRow {
            title: "Show desktops"
            Switch { checked: FeatherSettings.showWorkspaces; onToggled: FeatherSettings.showWorkspaces = !checked }
        }
        SettingRow {
            title: "Clock"
            SegmentedControl {
                model: ["12-hour", "24-hour"]
                currentIndex: FeatherSettings.clockFormat.includes("AP") ? 0 : 1
                onActivated: i => FeatherSettings.clockFormat = i === 0 ? "ddd MMM d   h:mm AP" : "ddd MMM d   HH:mm"
            }
        }
    }
    Item { Layout.fillHeight: true }
}
