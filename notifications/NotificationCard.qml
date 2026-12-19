import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs
import qs.services
import qs.widgets

// One macOS-style notification banner.
GlassRect {
    id: root

    required property Notification notif
    property bool popup: false
    signal expired()

    radius: 16
    implicitHeight: body.implicitHeight + 24

    readonly property string appIconSource: {
        const n = notif;
        if (!n) return "";
        if (n.appIcon) return n.appIcon.startsWith("/") || n.appIcon.includes("://")
            ? n.appIcon : Quickshell.iconPath(n.appIcon, true);
        return Apps.iconFor(n.desktopEntry || n.appName);
    }

    Timer {
        running: root.popup && !hover.hovered && root.notif?.urgency !== NotificationUrgency.Critical
        interval: root.notif?.expireTimeout > 0 ? root.notif.expireTimeout : 5000
        onTriggered: root.expired()
    }

    HoverHandler { id: hover }

    RowLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        IconImage {
            Layout.alignment: Qt.AlignTop
            implicitSize: 32
            source: root.appIconSource
            visible: source != ""
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: root.notif?.summary ?? ""
                    font.weight: Font.DemiBold
                }
                Label {
                    text: root.notif?.appName ?? ""
                    color: Theme.textDim
                    font.pixelSize: 11
                }
            }
            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notif?.body ?? ""
                wrapMode: Text.Wrap
                maximumLineCount: 4
                color: Theme.text
                opacity: 0.85
                font.pixelSize: 12
            }
            Image {
                Layout.fillWidth: true
                Layout.preferredHeight: visible ? 120 : 0
                visible: (root.notif?.image ?? "") !== "" && status === Image.Ready
                source: root.notif?.image ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                visible: (root.notif?.actions?.length ?? 0) > 0
                spacing: 6
                Repeater {
                    model: root.notif?.actions ?? []
                    Rectangle {
                        required property NotificationAction modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        radius: 7
                        color: actMouse.containsMouse ? Theme.hover : Theme.tileBg
                        border.width: 1
                        border.color: Theme.stroke
                        Label {
                            anchors.centerIn: parent
                            text: parent.modelData.text
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: actMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: parent.modelData.invoke()
                        }
                    }
                }
            }
        }
    }

    // Close button, shown on hover (top-left like macOS)
    Rectangle {
        visible: hover.hovered
        x: -6
        y: -6
        width: 20
        height: 20
        radius: 10
        color: Theme.panelBg
        border.width: 1
        border.color: Theme.stroke
        Icon { anchors.centerIn: parent; name: "close"; size: 13 }
        MouseArea { anchors.fill: parent; onClicked: root.notif.dismiss() }
    }
}
