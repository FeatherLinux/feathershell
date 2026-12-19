import QtQuick
import Quickshell
import Quickshell.Wayland
import org.feathershell
import qs

// The desktop wallpaper for one screen, on the background layer under all
// windows. Settings come from the Wallpaper service (FeatherShell Settings > Wallpaper).
PanelWindow {
    id: root
    required property var modelData
    screen: modelData

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "feathershell-wallpaper"
    color: Wallpaper.type === "color" ? Wallpaper.color : "#1c1c1e"

    readonly property real dpr: modelData.devicePixelRatio ?? 1

    // Two images, so a new wallpaper fades in over the old one.
    property Image front: a
    function show(url) {
        const back = front === a ? b : a;
        back.source = url;
    }
    Connections {
        target: Wallpaper
        function onChanged() { if (Wallpaper.source !== root.front.source) root.show(Wallpaper.source); }
    }

    component Layer: Image {
        anchors.fill: parent
        visible: Wallpaper.type === "image"
        asynchronous: true
        cache: false
        smooth: true
        // Decode at the screen's pixel size (known up front, unlike the
        // window's size, which starts out small).
        sourceSize: Qt.size(root.modelData.width * root.dpr, root.modelData.height * root.dpr)
        fillMode: Wallpaper.fillMode === "fit" ? Image.PreserveAspectFit
                : Wallpaper.fillMode === "center" ? Image.Pad : Image.PreserveAspectCrop
        opacity: root.front === this ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.InOutQuad } }
        onStatusChanged: if (status === Image.Ready && root.front !== this) root.front = this
    }
    Layer { id: a; source: Wallpaper.source }
    Layer { id: b }

    // Optional dimming in dark mode
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: Theme.dark && Wallpaper.dimInDarkMode ? 0.3 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }
    }
}
