pragma Singleton
import QtQuick
import org.feathershell

// FeatherUI colors and metrics. Follows FeatherShell's light/dark and
// accent settings live (same values as the shell and the platform theme).
QtObject {
    readonly property bool dark: FeatherSettings.darkMode
    readonly property color accent: FeatherSettings.accentColor

    readonly property color window: dark ? "#1e1e1e" : "#f5f5f7"
    readonly property color sidebar: dark ? "#2a2a2c" : "#e9e9eb"
    readonly property color card: dark ? "#2a2a2c" : "#ffffff"
    readonly property color cardBorder: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color text: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color textDim: dark ? "#98989d" : "#86868b"
    readonly property color separator: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color hover: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.05)
    readonly property color control: dark ? "#3a3a3c" : "#ffffff"
    readonly property color controlBorder: dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.14)
    readonly property color track: dark ? "#48484a" : "#d9d9de"
    readonly property color negative: "#ff453a"

    readonly property string font: "Inter"
    readonly property int fontSize: 13
    readonly property int radius: 10
    readonly property int anim: 150
}
