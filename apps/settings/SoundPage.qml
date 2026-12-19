import QtQuick
import QtQuick.Layouts
import org.feathershell
import org.feathershell.ui

Page {
    title: "Sound"

    component DeviceList: Repeater {
        property var current
        property var choose
        delegate: SettingRow {
            required property var modelData
            clickable: true
            title: modelData.description
            onClicked: choose(modelData)
            Label { text: "✓"; color: Theme.accent; font.pixelSize: 15; visible: modelData === current }
        }
    }

    Group {
        title: "Output"
        Layout.fillWidth: true
        SettingRow {
            title: "Volume"
            iconName: Audio.output?.muted ? "audio-volume-muted" : "audio-volume-high"
            Row {
                spacing: 10
                Slider {
                    width: 220
                    anchors.verticalCenter: parent.verticalCenter
                    value: Audio.output ? Audio.output.volume / Audio.normalVolume : 0
                    onMoved: v => Audio.setLevel(Audio.output, v)
                }
                Button {
                    text: Audio.output?.muted ? "Unmute" : "Mute"
                    onClicked: if (Audio.output) Audio.output.muted = !Audio.output.muted
                }
            }
        }
        DeviceList { model: Audio.outputs; current: Audio.output; choose: d => Audio.setOutput(d) }
    }

    Group {
        title: "Input"
        Layout.fillWidth: true
        SettingRow {
            title: "Input volume"
            iconName: "audio-input-microphone"
            Slider {
                width: 220
                value: Audio.input ? Audio.input.volume / Audio.normalVolume : 0
                onMoved: v => Audio.setLevel(Audio.input, v)
            }
        }
        DeviceList { model: Audio.inputs; current: Audio.input; choose: d => Audio.setInput(d) }
    }
    Item { Layout.fillHeight: true }
}
