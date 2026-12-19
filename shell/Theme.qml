pragma Singleton
import QtQuick
import Quickshell

// Visual tokens for the macOS-like look. Everything reads colors from here.
Singleton {
    readonly property bool dark: Config.darkMode

    // Typography
    readonly property string font: "Inter"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int fontSize: 13

    // Metrics
    readonly property int barHeight: 30
    readonly property int radius: 12
    readonly property int radiusLarge: 18
    readonly property int tileRadius: 14
    readonly property int animFast: 120
    readonly property int anim: 220

    // Colors
    readonly property color text: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color textDim: dark ? "#a1a1a6" : "#6e6e73"
    readonly property color barBg: dark ? Qt.rgba(0.11, 0.11, 0.12, 0.55) : Qt.rgba(0.97, 0.97, 0.98, 0.55)
    readonly property color panelBg: dark ? Qt.rgba(0.17, 0.17, 0.18, 0.78) : Qt.rgba(0.95, 0.95, 0.96, 0.78)
    readonly property color dockBg: dark ? Qt.rgba(0.2, 0.2, 0.21, 0.45) : Qt.rgba(1, 1, 1, 0.38)
    readonly property color tileBg: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.65)
    readonly property color stroke: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.1)
    readonly property color hover: dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color hoverSoft: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.04)
    readonly property color separator: dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.1)
    readonly property color shadow: Qt.rgba(0, 0, 0, dark ? 0.5 : 0.25)
    readonly property color accent: Config.accentColor
    readonly property color textOnAccent: "#ffffff"

    // Traffic lights (kept in sync with src/decoration)
    readonly property color close: "#ff5f57"
    readonly property color minimize: "#febc2e"
    readonly property color zoom: "#28c840"
}
