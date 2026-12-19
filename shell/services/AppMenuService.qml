import QtQuick
import Quickshell
import org.feathershell

// Instantiates the AppMenuRegistrar singleton at startup (KWin only).
Scope {
    Component.onCompleted: console.info("FeatherShell: global menu registrar", AppMenuRegistrar.active ? "active" : "unavailable")
}
