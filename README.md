# FeatherShell

The desktop environment of FeatherLinux: a macOS-like desktop built on
**KWin** and **Qt 6**. Window buttons sit on the left, apps show their menus
in the top bar, and a dock sits at the bottom.

## What's in the repo

| Path | What | Name |
|---|---|---|
| `shell/` | The shell: menu bar, dock, Control Center, launcher, notifications (QML, runs in Quickshell) | — |
| `src/decoration/` | Window title bars with traffic lights (KWin decoration, C++) | `org.feathershell.decoration` |
| `src/qml/` | Services for the shell and apps: settings, Wi-Fi, brightness, sound, global shortcuts, global menu | `import org.feathershell` |
| `src/ui/` | FeatherUI, the shared QML controls the apps use | `import org.feathershell.ui` |
| `src/platformtheme/` | Qt platform theme: makes every Qt app follow FeatherShell's colors, fonts and dialogs | `QT_QPA_PLATFORMTHEME=feathershell` |
| `src/common/` | The settings file and color palette, shared by all of the above | — |
| `apps/settings/` | FeatherShell Settings | `org.feathershell.settings` |
| `session/` | Login session: `startfeathershell`, `feathershell-session`, login screen entry | — |
| `dev/` | Scripts to run a session in a window while developing | — |

## Build

Needs Qt 6.8+, KDE Frameworks 6 (Config, CoreAddons, GlobalAccel,
NetworkManagerQt, Kirigami, BluezQt), PulseAudioQt, KDecoration3, KWin,
`org.kde.taskmanager` (plasma-workspace), Quickshell, and the Inter font.

```sh
cmake -B build
cmake --build build
```

The build tree can be used directly: everything lands in `build/bin`,
`build/qml` and `build/plugins`.

## Try it without logging out

```sh
dev/nested.sh                       # a whole FeatherShell session in a window
dev/in-nested.sh dolphin            # start an app inside it
dev/in-nested.sh feathershell-settings
dev/in-nested.sh feathershell-session --logout
```

The nested session has its own D-Bus and leaves your current desktop alone.

## Install

```sh
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build
sudo cmake --install build
```

This adds **FeatherShell** to the login screen's session list.

## How a session runs

1. `startfeathershell` sets the environment (`XDG_CURRENT_DESKTOP=FeatherShell:KDE`,
   `QT_QPA_PLATFORMTHEME=feathershell`) and starts KWin.
2. KWin gets its own config folder, `~/.config/feathershell/kwin/`. KWin always
   reads `kwinrc` from its config folder, so this keeps FeatherShell's window
   settings out of a Plasma session on the same account.
3. KWin runs `feathershell-session`. It starts the shell (and restarts it if it
   crashes), the polkit agent and power management.
   `feathershell-session --logout` ends the session.

## Settings

Everything is stored in `~/.config/feathershellrc` and changed with the
Settings app. Changes apply right away to the shell, the title bars, and Qt
apps. KDE apps that were already open fully switch between light and dark the
next time they start.

Shortcuts are registered with KDE's global shortcuts service:

| Key | Opens |
|---|---|
| Super+Space | Launcher |
| Super+A | Control Center |
| Super+N | Notification Center |

Change them in Settings → Keyboard.

## Known limits

- The global menu works for Qt and KDE apps. Firefox, Chrome, Electron and
  most GTK apps don't publish their menus on Wayland.
- GTK4 and libadwaita apps always draw their own title bars. Firefox uses
  FeatherShell's title bar once **Title Bar** is ticked in Customize Toolbar.
- Display arrangement and keyboard shortcut editing open KDE's own settings
  modules for now.
