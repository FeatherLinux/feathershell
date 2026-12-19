# FeatherShell

A macOS-style desktop shell for **Hyprland**, built with [Quickshell](https://quickshell.org).

- **Menu bar**: feather menu (About, Settings, Sleep, Restart, Shut Down, Lock, Log Out), the focused app's name in bold with its app and Window menus, workspace dots, system tray, battery, Wi-Fi, volume, Control Center and clock
- **Dock**: pinned and running apps, cursor magnification, running dots, launch bounce, right-click menus listing each app's windows, and Trash
- **Control Center**: Wi-Fi, Bluetooth, Do Not Disturb, Dark Mode, display and sound sliders, now playing
- **Spotlight-style launcher**: fuzzy app search, opened with `Super+Space`
- **Notifications**: banners at the top right and a notification center (click the clock or press `Super+N`)
- **Traffic-light window buttons on the left** from the [hyprbars](https://github.com/hyprwm/hyprland-plugins) plugin. Yellow minimizes the window to the dock, green zooms it.

## Install

```sh
./install.sh --deps            # pacman: quickshell, Inter, Material Symbols, brightnessctl, ...
./scripts/build-hyprbars.sh    # builds the traffic-light plugin against your Hyprland
./install.sh --hypr            # links the shell and loads hypr/feathershell.lua from hyprland.lua
```

Hyprland 0.57+ only reads `~/.config/hypr/hyprland.lua`; the old `hyprland.conf` format is gone. Restart Hyprland after installing.
To run it by hand: `qs -c feathershell`.

## Configure

Edit `config.json`. Changes apply live.

| key | meaning |
| --- | --- |
| `darkMode` | dark appearance (the Control Center toggle also writes this) |
| `pinnedApps` | desktop-entry ids for the dock, e.g. `org.kde.dolphin` |
| `dockIconSize` / `dockMagnifiedSize` | dock icon size and size when magnified |
| `dockAutoHide` | hide the dock until the cursor touches the bottom edge |
| `clockFormat` | Qt date format for the menu bar clock |
| `commands.*` | commands for the feather menu items |

## Keys and IPC

| bind | action |
| --- | --- |
| `Super+Space` | launcher |
| `Super+A` | Control Center |
| `Super+N` | notification center |
| `Super+Shift+M` | show minimized windows |

`qs -c feathershell ipc call launcher toggle` (also `controlcenter toggle`, `notifications toggle`, `notifications dnd`).

## Layout

```
shell.qml          entry: bars and docks per screen, overlays, shortcuts, IPC
Config/Theme/ShellState singletons: config.json, design tokens, which popup is open
services/          Audio, Brightness, Network, Bluetooth, Media, Notifs, Apps, Windows
bar/ dock/ controlcenter/ launcher/ notifications/ widgets/
hypr/feathershell.lua    blur layer rule, Mac-like windows, binds, autostart
hypr/hyprbars.lua        traffic-light buttons (loaded when hyprbars.so is built)
```

How minimize works: there is no real minimize in Hyprland, so the yellow button moves the window to
`special:minimized`. The dock dims apps whose windows are all there, and clicking the icon brings them back.

Window actions use Hyprland 0.57's Lua dispatchers, e.g. `hyprctl dispatch "hl.dsp.window.close()"`.

## KWin + Qt6 (FeatherLinux)

FeatherShell's main target is KWin. The Hyprland setup still works (branch
`master`, and this branch detects Hyprland at runtime), but new work goes here.

Custom components use the `org.feathershell` namespace:

| Part | Path | Name |
|---|---|---|
| Window decoration (KDecoration3, C++) | `kwin/decoration` | `org.feathershell.decoration` |
| QML module: global menu (Qt6, C++) | `kwin/plugin` | `import org.feathershell` |

```sh
./kwin/build.sh          # builds both (needs cmake, extra-cmake-modules, kdecoration, qt6-base)
./bin/feathershell       # runs the shell with the QML module on the import path
```

To use the decoration, point KWin at it in `kwinrc`:

```ini
[org.kde.kdecoration2]
library=org.feathershell.decoration
```

(KWin finds it through `QT_PLUGIN_PATH`, e.g. `kwin/decoration/build/plugins`, until it is installed system-wide.)

On KWin the bar shows the focused Qt/KDE app's own menus. Keyboard shortcuts
aren't registered by the shell there yet; bind keys in System Settings to
`qs -c feathershell ipc call launcher toggle` (or `controlcenter`, `notifications`).

## Test without leaving your desktop

Hyprland can run nested in a window inside another Wayland session. Save this as `/tmp/fs-test.lua`
(adjust the path) and run `Hyprland -c /tmp/fs-test.lua`:

```lua
hl.monitor({ output = "", mode = "1600x1000", position = "auto", scale = 1 })
hl.on("hyprland.start", function() hl.exec_cmd("kitty") end)
dofile(os.getenv("HOME") .. "/projects/feathershell/hypr/feathershell.lua")
```
