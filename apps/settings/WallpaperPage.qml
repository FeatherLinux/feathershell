import QtQuick
import QtQuick.Layouts
import QtQuick.Dialogs
import QtCore
import org.feathershell
import org.feathershell.ui

Page {
    title: "Wallpaper"

    readonly property bool isImage: Wallpaper.type === "image"
    // The default wallpaper is stored as an empty path.
    function selected(path) {
        return isImage && (Wallpaper.path === path || (Wallpaper.path === "" && path === defaultPath));
    }
    readonly property string defaultPath: Wallpaper.available.find(w => w.path.endsWith("/wallpapers/Next"))?.path ?? ""

    // What's on the desktop now
    Group {
        Layout.fillWidth: true
        Item {
            width: parent.width
            height: 150
            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 16
                Rectangle {
                    Layout.preferredWidth: 192; Layout.preferredHeight: 120
                    radius: 8
                    clip: true
                    color: isImage ? "black" : Wallpaper.color
                    border.width: 1
                    border.color: Theme.controlBorder
                    Image {
                        anchors.fill: parent
                        anchors.margins: 1
                        visible: isImage
                        source: Wallpaper.source
                        sourceSize: Qt.size(384, 240)
                        asynchronous: true
                        fillMode: Wallpaper.fillMode === "fit" ? Image.PreserveAspectFit
                                : Wallpaper.fillMode === "center" ? Image.Pad : Image.PreserveAspectCrop
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Label {
                        text: isImage ? (Wallpaper.available.find(w => selected(w.path))?.name ?? "Custom image") : "Solid color"
                        font.weight: Font.DemiBold
                    }
                    SegmentedControl {
                        enabled: isImage
                        opacity: enabled ? 1 : 0.5
                        model: ["Fill", "Fit", "Center"]
                        currentIndex: ["fill", "fit", "center"].indexOf(Wallpaper.fillMode)
                        onActivated: i => Wallpaper.fillMode = ["fill", "fit", "center"][i]
                    }
                    Button { text: "Add Photo…"; onClicked: picker.open() }
                }
            }
        }
    }

    Group {
        Layout.fillWidth: true
        SettingRow {
            title: "Dim wallpaper in dark mode"
            Switch { checked: Wallpaper.dimInDarkMode; onToggled: Wallpaper.dimInDarkMode = !checked }
        }
    }

    Label { text: "Pictures"; font.weight: Font.DemiBold; Layout.topMargin: 6 }
    Flow {
        Layout.fillWidth: true
        spacing: 10
        Repeater {
            model: Wallpaper.available
            Rectangle {
                id: tile
                required property var modelData
                width: 120; height: 76; radius: 7
                color: "black"
                border.width: selected(modelData.path) ? 3 : 0
                border.color: Theme.accent
                Image {
                    anchors.fill: parent
                    anchors.margins: selected(tile.modelData.path) ? 3 : 0
                    source: tile.modelData.preview
                    sourceSize: Qt.size(240, 152)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }
                // marks wallpapers with a dark-mode version
                Rectangle {
                    visible: tile.modelData.hasDark
                    anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                    width: 14; height: 14; radius: 7
                    color: "#80000000"
                    Rectangle { x: 3; y: 3; width: 8; height: 8; radius: 4; color: "white"
                        Rectangle { x: 3; y: -1; width: 7; height: 7; radius: 4; color: "#000000" } }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wallpaper.path = tile.modelData.path
                }
                ToolTipText { text: tile.modelData.name; visible: tileHover.hovered }
                HoverHandler { id: tileHover }
            }
        }
    }

    Label { text: "Colors"; font.weight: Font.DemiBold; Layout.topMargin: 6 }
    Flow {
        Layout.fillWidth: true
        spacing: 10
        Repeater {
            model: ["#1c4a7a", "#2e2e33", "#000000", "#5b3a8c", "#1f6f5c", "#8c2f39", "#c97b2a", "#d9d9de"]
            Rectangle {
                required property string modelData
                width: 52; height: 34; radius: 7
                color: modelData
                border.width: !isImage && Qt.colorEqual(Wallpaper.color, modelData) ? 3 : 1
                border.color: !isImage && Qt.colorEqual(Wallpaper.color, modelData) ? Theme.accent : Theme.controlBorder
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Wallpaper.color = parent.modelData }
            }
        }
    }
    Item { Layout.fillHeight: true }

    component ToolTipText: Rectangle {
        property alias text: tipLabel.text
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 }
        width: Math.min(tipLabel.implicitWidth + 10, parent.width - 8); height: tipLabel.implicitHeight + 4
        radius: 4
        color: "#b0000000"
        Label { id: tipLabel; anchors.centerIn: parent; width: parent.width - 10; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter; color: "white"; font.pixelSize: 11 }
    }

    FileDialog {
        id: picker
        title: "Choose a Picture"
        nameFilters: ["Images (*.jpg *.jpeg *.png *.webp *.jxl *.avif)"]
        currentFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
        onAccepted: Wallpaper.addImage(selectedFile)
    }
}
