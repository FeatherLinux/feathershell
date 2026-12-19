#!/bin/sh
# Runs a command inside the session started by dev/nested.sh, e.g.
#   dev/in-nested.sh dolphin
#   dev/in-nested.sh qs -p shell ipc call launcher toggle
here="$(cd "$(dirname "$0")/.." && pwd)"
env="${XDG_RUNTIME_DIR:-/tmp}/feathershell/session-${NESTED_SOCKET:-wayland-feather}.env"
[ -f "$env" ] || { echo "no nested session running ($env missing)" >&2; exit 1; }
. "$env"
export PATH="$here/build/bin:$PATH"
export QT_PLUGIN_PATH="$here/build/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
export QML_IMPORT_PATH="$here/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
export XDG_DATA_DIRS="$here/build/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export QML_IMPORT_PATH="$here/build/share/feathershell/qml:$QML_IMPORT_PATH"
export QT_QPA_PLATFORMTHEME=feathershell XDG_CURRENT_DESKTOP=FeatherShell:KDE
exec "$@"
