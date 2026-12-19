import QtQuick
import QtQuick.Layouts
import org.feathershell
import qs
import qs.services
import qs.widgets

// Global menu: the focused app's menu bar, read over D-Bus (DBusMenu) by the
// FeatherShell Qt plugin. Apps publish it through KWin's appmenu protocol.
RowLayout {
    id: root

    property var barWindow
    property string screenName
    readonly property bool hasItems: menu.items.length > 0
    spacing: 0

    AppMenu {
        id: menu
        serviceName: Windows.activeMenuService
        objectPath: Windows.activeMenuPath
    }

    // Lets the app fill lazily-built submenus before we show them.
    function prepare(item) {
        menu.aboutToShow(item.id);
        for (const c of item.children ?? [])
            if (c.submenu) prepare(c);
    }

    // MenuPopup is one level deep: submenus are shown inline, indented under a header.
    function flatten(children, depth) {
        const pad = "      ".repeat(depth);
        const out = [];
        for (const c of children ?? []) {
            if (!c.visible) continue;
            if (c.separator) {
                if (out.length && !out[out.length - 1].separator) out.push({ separator: true });
                continue;
            }
            if (c.submenu) {
                out.push({ text: pad + c.label + "  ›", enabled: false });
                out.push(...flatten(c.children, depth + 1));
                continue;
            }
            out.push({
                text: pad + (c.checkable ? (c.checked ? "✓ " : "    ") : "") + c.label,
                shortcut: c.shortcut,
                enabled: c.enabled,
                action: () => menu.trigger(c.id)
            });
        }
        while (out.length && out[out.length - 1].separator) out.pop();
        while (out.length && out[0].separator) out.shift();
        return out;
    }

    Repeater {
        model: menu.items

        HoverButton {
            id: btn
            required property var modelData
            required property int index
            readonly property string menuName: "global-" + index

            Layout.preferredHeight: 22
            Layout.preferredWidth: lbl.implicitWidth + 18
            active: ShellState.menu === menuName && ShellState.menuScreen === root.screenName
            onActiveChanged: if (active) root.prepare(modelData)
            onClicked: ShellState.toggleMenu(menuName, root.screenName)

            Label { id: lbl; anchors.centerIn: parent; text: btn.modelData.label }

            MenuPopup {
                anchorItem: btn
                barWindow: root.barWindow
                menuWidth: 280
                open: btn.active
                items: btn.active ? root.flatten(btn.modelData.children, 0) : []
                onDismissed: ShellState.dismissMenu(btn.menuName)
            }
        }
    }

    // Make sure apps export menus at all (see AppMenuRegistrar).
    Component.onCompleted: if (!AppMenuRegistrar.active) console.warn("FeatherShell: global menu registrar unavailable")
}
