import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets

// Control Center panel, top right under the bar.
LazyLoader {
    active: ShellState.controlCenterOpen

    PanelWindow {
        id: win

        // Full-screen and transparent: a click anywhere outside the panel closes it.
        screen: ShellState.screenByName(ShellState.overlayScreen)
        anchors { top: true; right: true; bottom: true; left: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        BackgroundEffect.blurRegion: Region { item: panel; radius: Theme.radiusLarge }

        WlrLayershell.namespace: "feathershell-controlcenter"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.dismiss("controlcenter")
        }

        GlassRect {
            id: panel
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: Theme.barHeight + 6
            anchors.rightMargin: 8
            width: 340
            height: layout.implicitHeight + 24
            radius: Theme.radiusLarge

            MouseArea { anchors.fill: parent } // keep clicks inside the panel
            focus: true
            Keys.onEscapePressed: ShellState.controlCenterOpen = false

            ColumnLayout {
                id: layout
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Connectivity + quick toggles
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Tile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 150

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            ToggleRow {
                                Layout.fillWidth: true
                                icon: Network.wiredConnected && !Network.wifiConnected ? "lan" : "wifi"
                                title: Network.wiredConnected && !Network.wifiConnected ? "Ethernet" : "Wi-Fi"
                                subtitle: Network.label
                                on: Network.wifiEnabled || Network.wiredConnected
                                onToggled: Network.setWifi(!Network.wifiEnabled)
                            }
                            ToggleRow {
                                Layout.fillWidth: true
                                icon: "bluetooth"
                                title: "Bluetooth"
                                subtitle: Bluetooth.label
                                on: Bluetooth.enabled
                                onToggled: Bluetooth.toggle()
                            }
                            ToggleRow {
                                Layout.fillWidth: true
                                icon: "notifications_paused"
                                title: "Do Not Disturb"
                                subtitle: Notifs.dnd ? "On" : "Off"
                                on: Notifs.dnd
                                onToggled: Notifs.setDnd(!Notifs.dnd)
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        spacing: 10

                        Tile {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 70
                            ToggleRow {
                                anchors.fill: parent
                                anchors.margins: 6
                                compact: true
                                icon: "dark_mode"
                                title: "Dark Mode"
                                on: Theme.dark
                                onToggled: Config.setDarkMode(!Theme.dark)
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Tile {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 70
                                ToggleRow {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    compact: true
                                    icon: "search"
                                    title: "Search"
                                    onToggled: ShellState.toggleLauncher(ShellState.overlayScreen)
                                }
                            }
                            Tile {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 70
                                ToggleRow {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    compact: true
                                    icon: "lock"
                                    title: "Lock"
                                    onToggled: { ShellState.closeAll(); ShellState.run(Config.commands.lock); }
                                }
                            }
                        }
                    }
                }

                // Display
                Tile {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 66
                    visible: Brightness.available

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6
                        Label { text: "Display"; font.weight: Font.DemiBold; font.pixelSize: 12 }
                        Slider {
                            Layout.fillWidth: true
                            icon: "light_mode"
                            value: Brightness.value
                            onMoved: v => Brightness.set(v)
                        }
                    }
                }

                // Sound
                Tile {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 66

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            Label { text: "Sound"; font.weight: Font.DemiBold; font.pixelSize: 12; Layout.fillWidth: true }
                            Label {
                                text: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%"
                                color: Theme.textDim
                                font.pixelSize: 11
                            }
                        }
                        Slider {
                            Layout.fillWidth: true
                            icon: Audio.icon
                            value: Audio.muted ? 0 : Audio.volume
                            onMoved: v => Audio.setVolume(v)
                        }
                    }
                }

                MediaTile {
                    Layout.fillWidth: true
                }
            }
        }
    }
}
