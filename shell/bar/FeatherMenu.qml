import QtQuick
import qs
import qs.widgets

MenuPopup {
    readonly property var cmd: Config.commands
    menuWidth: 230
    items: [
        { text: "About This Computer", action: () => ShellState.run(cmd.about) },
        { separator: true },
        { text: "FeatherShell Settings…", action: () => ShellState.run(cmd.settings) },
        { text: "Control Center", action: () => ShellState.toggleControlCenter() },
        { separator: true },
        { text: "Force Quit Active App", action: () => ShellState.run("qdbus6 org.kde.KWin /KWin org.kde.KWin.killWindow") },
        { separator: true },
        { text: "Sleep", action: () => ShellState.run(cmd.sleep) },
        { text: "Restart…", action: () => ShellState.run(cmd.restart) },
        { text: "Shut Down…", action: () => ShellState.run(cmd.shutdown) },
        { separator: true },
        { text: "Lock Screen", action: () => ShellState.run(cmd.lock) },
        { text: "Log Out", action: () => ShellState.run(cmd.logout) }
    ]
}
