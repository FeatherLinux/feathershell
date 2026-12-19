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
./install.sh --hypr            # links the shell and sources hypr/feathershell.conf
```

Then remove `exec-once = waybar` from `~/.config/hypr/autostart.conf` and restart Hyprland.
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
| `Super+C` | Control Center |
| `Super+N` | notification center |
| `Super+Shift+M` | show minimized windows |

`qs -c feathershell ipc call launcher toggle` (also `controlcenter toggle`, `notifications toggle`, `notifications dnd`).

## Layout

```
shell.qml          entry: bars and docks per screen, overlays, shortcuts, IPC
Config/Theme/State singletons: config.json, design tokens, which popup is open
services/          Audio, Brightness, Network, Bluetooth, Media, Notifs, Apps, Windows
bar/ dock/ controlcenter/ launcher/ notifications/ widgets/
hypr/feathershell.conf   blur layer rules, hyprbars traffic lights, binds, autostart
```

How minimize works: there is no real minimize in Hyprland, so the yellow button moves the window to
`special:minimized`. The dock dims apps whose windows are all there, and clicking the icon brings them back.
