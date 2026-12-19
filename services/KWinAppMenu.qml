import QtQuick
import Quickshell
import FeatherShell

// Instantiates the AppMenuRegistrar singleton at startup (KWin only).
Scope {
    Component.onCompleted: console.info("FeatherShell: global menu registrar", AppMenuRegistrar.active ? "active" : "unavailable")
}
