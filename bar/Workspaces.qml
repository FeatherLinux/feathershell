import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs
import qs.services

// Small dots for this monitor's workspaces; the active one is a pill.
RowLayout {
    id: root
    property string screenName
    spacing: 5
    Layout.rightMargin: 8

    Repeater {
        model: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor?.name === root.screenName)

        Rectangle {
            required property var modelData
            readonly property bool current: modelData.id === modelData.monitor?.activeWorkspace?.id
            Layout.preferredHeight: 7
            Layout.preferredWidth: current ? 18 : 7
            radius: 3.5
            color: current ? Theme.text : Theme.textDim
            opacity: current ? 0.9 : 0.5
            Behavior on Layout.preferredWidth { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                onClicked: Windows.focusWorkspace(parent.modelData.id)
            }
        }
    }
}
