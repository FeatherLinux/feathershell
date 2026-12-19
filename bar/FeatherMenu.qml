import QtQuick
import qs
import qs.widgets

MenuPopup {
    readonly property var cmd: Config.commands
    menuWidth: 230
    items: [
        { text: "About This Computer", action: () => State.run(cmd.about) },
        { separator: true },
        { text: "System Settings…", action: () => State.run(cmd.settings) },
        { text: "Control Center", shortcut: "⌘C", action: () => State.toggleControlCenter() },
        { separator: true },
        { text: "Force Quit Active App", action: () => State.run("hyprctl kill") },
        { separator: true },
        { text: "Sleep", action: () => State.run(cmd.sleep) },
        { text: "Restart…", action: () => State.run(cmd.restart) },
        { text: "Shut Down…", action: () => State.run(cmd.shutdown) },
        { separator: true },
        { text: "Lock Screen", action: () => State.run(cmd.lock) },
        { text: "Log Out", action: () => State.run(cmd.logout) }
    ]
}
