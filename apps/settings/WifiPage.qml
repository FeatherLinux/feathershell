import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.feathershell
import org.feathershell.ui

Page {
    title: "Wi-Fi"
    property string askingFor: ""   // network whose password field is open
    property string error: ""

    Component.onCompleted: Network.scan()
    Timer { interval: 15000; running: Network.wifiEnabled; repeat: true; onTriggered: Network.scan() }
    Connections {
        target: Network
        function onConnectFailed(ssid, message) { error = "Couldn't join “" + ssid + "”: " + message; }
    }

    Group {
        Layout.fillWidth: true
        SettingRow {
            iconName: "network-wireless"
            title: "Wi-Fi"
            subtitle: !Network.wifiAvailable ? "No Wi-Fi hardware found"
                    : Network.wifiConnected ? "Connected to " + Network.ssid
                    : Network.wifiEnabled ? "Not connected" : "Off"
            Switch {
                enabled: Network.wifiAvailable
                checked: Network.wifiEnabled
                onToggled: Network.wifiEnabled = !checked
            }
        }
        SettingRow {
            visible: Network.wiredConnected
            iconName: "network-wired"
            title: "Ethernet"
            subtitle: "Connected"
        }
    }

    Label {
        visible: error !== ""
        text: error
        color: Theme.negative
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    Group {
        visible: Network.wifiEnabled
        title: "Networks"
        Layout.fillWidth: true

        Repeater {
            model: Network.networks
            delegate: Column {
                id: net
                required property var modelData
                width: parent.width
                readonly property bool asking: askingFor === modelData.ssid

                SettingRow {
                    width: parent.width
                    clickable: !net.modelData.active
                    title: net.modelData.ssid
                    subtitle: net.modelData.active ? "Connected"
                            : Network.connecting === net.modelData.ssid ? "Joining…"
                            : net.modelData.known ? "Saved" : ""
                    iconName: net.modelData.strength > 75 ? "network-wireless-signal-excellent"
                            : net.modelData.strength > 50 ? "network-wireless-signal-good"
                            : net.modelData.strength > 25 ? "network-wireless-signal-ok" : "network-wireless-signal-weak"
                    onClicked: {
                        error = "";
                        if (net.modelData.secure && !net.modelData.known) {
                            askingFor = net.modelData.ssid;
                        } else {
                            askingFor = "";
                            Network.connectTo(net.modelData.ssid);
                        }
                    }
                    Row {
                        spacing: 8
                        Kirigami.Icon {
                            visible: net.modelData.secure
                            source: "object-locked"
                            width: 16; height: 16
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Button {
                            visible: net.modelData.active
                            text: "Disconnect"
                            onClicked: Network.disconnectWifi()
                        }
                        Button {
                            visible: net.modelData.known && !net.modelData.active
                            text: "Forget"
                            onClicked: Network.forget(net.modelData.ssid)
                        }
                    }
                }
                // Password entry for a new secured network
                Item {
                    visible: net.asking
                    width: parent.width
                    height: visible ? 48 : 0
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 44
                        anchors.rightMargin: 12
                        spacing: 8
                        TextField {
                            id: pw
                            Layout.fillWidth: true
                            echoMode: TextInput.Password
                            placeholderText: "Password"
                            onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                            onAccepted: join.clicked()
                        }
                        Button { text: "Cancel"; onClicked: askingFor = "" }
                        Button {
                            id: join
                            text: "Join"
                            highlighted: true
                            enabled: pw.text.length >= 8
                            onClicked: { Network.connectTo(net.modelData.ssid, pw.text); askingFor = ""; }
                        }
                    }
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
}
