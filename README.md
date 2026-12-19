# FeatherShell

The desktop environment of FeatherLinux: a macOS-like desktop built on
**KWin** and **Qt 6**. Window buttons sit on the left, apps show their menus
in the top bar, and a dock sits at the bottom.

## What's in the repo

| Path | What | Name |
|---|---|---|
| `shell/` | The shell: wallpaper, menu bar, dock, Launchpad, Control Center, launcher, notifications (QML, runs in Quickshell) | — |
| `src/decoration/` | Window title bars with traffic lights (KWin decoration, C++) | `org.feathershell.decoration` |
| `src/qml/` | Services for the shell and apps: settings, wallpaper, Wi-Fi, brightness, sound, global shortcuts, global menu | `import org.feathershell` |
| `src/ui/` | FeatherUI, the shared QML controls the apps use (plain QML) | `import org.feathershell.ui` |
| `src/platformtheme/` | Qt platform theme: makes every Qt app follow FeatherShell's colors, fonts and dialogs | `QT_QPA_PLATFORMTHEME=feathershell` |
| `src/common/` | Settings (QSettings), color palette and data paths, shared by all of the above; Qt only | — |
| `apps/settings/` | FeatherShell Settings | `org.feathershell.settings` |
| `icons/` | Icons for parts of the shell (Launchpad) | — |
| `wallpapers/` | FeatherShell's wallpapers (Feather, Drift, Dunes), drawn by a generator at build time | — |
| `session/` | Login session: `startfeathershell`, `feathershell-session`, login screen entry | — |
| `dev/` | Scripts to run a session in a window while developing | — |

## Build

Needs Qt 6.8+, KDE Frameworks 6 (CoreAddons, GlobalAccel,
NetworkManagerQt, Kirigami, BluezQt), PulseAudioQt, KDecoration3, KWin,
`org.kde.taskmanager` (plasma-workspace), Quickshell, and the Inter font.

```sh
cmake -B build
cmake --build build
```

The build tree can be used directly. Everything lands in `build/bin`,
`build/qml`, `build/plugins` and `build/share` (laid out like an install, with
symlinks to the sources so QML edits show up without rebuilding).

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

### Where files go

| What | Installed to | Why there |
|---|---|---|
| Window decoration | `<qt plugins>/org.kde.kdecoration3/` | KWin only looks there |
| Platform theme | `<qt plugins>/platformthemes/` | Qt only looks there |
| `org.feathershell` QML module (C++) | `<qt qml>/org/feathershell/` | QML modules with compiled code |
| Plugins FeatherShell loads itself | `<qt plugins>/feathershell/` | reserved for future use |
| Shell | `/usr/share/feathershell/shell` | data |
| FeatherUI and other plain-QML modules | `/usr/share/feathershell/qml/org/feathershell/ui` | data; QML needs the folder path to match the import name |
| KWin first-run settings | `/usr/share/feathershell/kwin` | data |
| Wallpapers | `/usr/share/feathershell/wallpapers` | data; light and dark versions, KDE package layout |
| App icons | `/usr/share/icons/hicolor/scalable/apps/` | where icon themes look |

Data is found through `XDG_DATA_DIRS` (`FeatherPaths` in `src/common`), so a
build tree can stand in for an install.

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

FeatherShell's own settings are stored with plain `QSettings` in
`~/.config/feathershell/feathershell.conf` and changed with FeatherShell Settings.
They don't depend on KDE or KWin, so they stay put if FeatherShell moves to
its own compositor later. (Early builds used `~/.config/feathershellrc`, which
gets moved over automatically.) Changes apply right away to the shell, the title bars, and Qt
apps. KDE apps that were already open fully switch between light and dark the
next time they start.

The dock works like the macOS one: drag icons along it to reorder them, drag
one up out of the dock to remove it, and drag apps in from the Launchpad (or
`.desktop` files from a file manager) to keep them there.

Shortcuts are registered with KDE's global shortcuts service:

| Key | Opens |
|---|---|
| Super+Space | Launcher (search) |
| Super+Shift+Space | Launchpad (all apps) |
| Super+A | Control Center |
| Super+N | Notification Center |

Change them in FeatherShell Settings → Keyboard.

## Known limits

- The global menu works for Qt and KDE apps. Firefox, Chrome, Electron and
  most GTK apps don't publish their menus on Wayland.
- GTK4 and libadwaita apps always draw their own title bars. Firefox uses
  FeatherShell's title bar once **Title Bar** is ticked in Customize Toolbar.
- Display arrangement and keyboard shortcut editing open KDE's own settings
  modules for now.

## License

FeatherShell is released under the [MIT License](LICENSE). That covers the
code and the art made for it: the wallpapers the generator draws and the icons
in `icons/` and `apps/settings/icons/`.
