import QtQuick
import qs

// Material Symbols glyph, picked by ligature name (e.g. "wifi").
Text {
    property string name: ""
    property real size: 16
    property bool filled: true

    text: name
    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ "FILL": filled ? 1 : 0, "wght": 400, "opsz": 20 })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
