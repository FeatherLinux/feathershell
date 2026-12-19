import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.widgets

Tile {
    id: root
    readonly property var player: Media.player
    visible: Media.hasPlayer
    implicitHeight: 64

    RowLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Rectangle {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            radius: 8
            color: Theme.hover
            clip: true
            Image {
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Icon {
                anchors.centerIn: parent
                visible: !(root.player?.trackArtUrl)
                name: "music_note"
                size: 22
                color: Theme.textDim
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Label {
                Layout.fillWidth: true
                text: root.player?.trackTitle || root.player?.identity || "Not Playing"
                font.weight: Font.DemiBold
                font.pixelSize: 12
            }
            Label {
                Layout.fillWidth: true
                text: root.player?.trackArtist ?? ""
                color: Theme.textDim
                font.pixelSize: 11
            }
        }

        Repeater {
            model: [
                { icon: "skip_previous", enabled: root.player?.canGoPrevious ?? false, act: () => root.player.previous() },
                { icon: root.player?.isPlaying ? "pause" : "play_arrow", enabled: root.player?.canTogglePlaying ?? false, act: () => root.player.togglePlaying() },
                { icon: "skip_next", enabled: root.player?.canGoNext ?? false, act: () => root.player.next() }
            ]
            Icon {
                required property var modelData
                name: modelData.icon
                size: 24
                opacity: modelData.enabled ? 1 : 0.35
                MouseArea {
                    anchors.fill: parent
                    enabled: parent.modelData.enabled
                    onClicked: parent.modelData.act()
                }
            }
        }
    }
}
