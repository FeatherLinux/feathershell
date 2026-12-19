#!/usr/bin/env bash
# Builds the KWin parts of FeatherShell:
#   kwin/decoration  -> Feather window decoration (KWin plugin)
#   kwin/plugin      -> FeatherShell QML module (global menu)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
for part in decoration plugin; do
    echo ":: building $part"
    cmake -S "$here/$part" -B "$here/$part/build" -DCMAKE_BUILD_TYPE=Release >/dev/null
    cmake --build "$here/$part/build" -j"$(nproc)"
done
echo ":: done"
echo "   decoration: $here/decoration/build/plugins/org.kde.kdecoration3/org.feathershell.decoration.so"
echo "   qml module: $here/plugin/build/qml/org/feathershell"
