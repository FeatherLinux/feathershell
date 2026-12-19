#!/bin/sh
# Runs a whole FeatherShell session in a window on your current desktop,
# from this checkout's build tree (cmake -B build && cmake --build build).
# It gets its own D-Bus, so it can't touch your desktop's apps or services.
here="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$here/build/bin:$PATH"
export QT_PLUGIN_PATH="$here/build/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
export QML_IMPORT_PATH="$here/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
export XDG_DATA_DIRS="$here/build/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export FEATHERSHELL_SHELL_DIR="$here/shell"
export FEATHERSHELL_DATA_DIR="$here/session"
export FEATHERSHELL_NESTED=1
socket="${1:-wayland-feather}"
exec dbus-run-session -- startfeathershell --socket "$socket" --width 1600 --height 1000 --no-lockscreen
