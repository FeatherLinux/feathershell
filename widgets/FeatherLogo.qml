import QtQuick
import QtQuick.Shapes
import qs

// The FeatherShell mark, shown at the left end of the menu bar.
Item {
    id: root
    property color color: Theme.text
    implicitWidth: 16
    implicitHeight: 16

    Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { xScale: root.width / 24; yScale: root.height / 24 }

        // vane
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: root.color
            PathSvg { path: "M20.5 3.5 C13 3.2 7.2 7.8 6.4 15.6 L8.4 17.6 C16.2 16.8 20.8 11 20.5 3.5 Z" }
        }
        // quill
        ShapePath {
            strokeWidth: 1.8
            strokeColor: root.color
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg { path: "M3.5 20.5 L15.5 8.5" }
        }
        // barbs (cut into the vane)
        ShapePath {
            strokeWidth: 1.2
            strokeColor: Theme.dark ? "#2a2a2c" : "#f2f2f4"
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg { path: "M10.2 13.8 L15.2 13.6 M12.6 11.4 L18.1 10.9" }
        }
    }
}
