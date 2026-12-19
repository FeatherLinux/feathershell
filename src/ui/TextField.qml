import QtQuick

// Single-line text input with a placeholder.
Rectangle {
    id: root
    property alias text: input.text
    property alias echoMode: input.echoMode
    property string placeholderText
    signal accepted()
    function forceActiveFocus() { input.forceActiveFocus(); }

    implicitWidth: 200
    implicitHeight: 28
    radius: 6
    color: Theme.control
    border.width: input.activeFocus ? 2 : 1
    border.color: input.activeFocus ? Theme.accent : Theme.controlBorder

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: "white"
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        clip: true
        onAccepted: root.accepted()
    }
    Label {
        anchors.fill: input
        text: root.placeholderText
        dim: true
        visible: input.text === "" && !input.activeFocus
    }
}
