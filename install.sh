#!/usr/bin/env bash
# FeatherShell installer.
#   ./install.sh           link the shell into ~/.config/quickshell/feathershell
#   ./install.sh --hypr    also add the Hyprland snippet to hyprland.conf
#   ./install.sh --deps    also install the required packages with pacman
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
qsdir="$HOME/.config/quickshell"
hyprconf="$HOME/.config/hypr/hyprland.conf"

for arg in "$@"; do
    case "$arg" in
        --deps)
            sudo pacman -S --needed quickshell inter-font ttf-material-symbols-variable \
                brightnessctl playerctl networkmanager bluez pipewire wireplumber
            ;;
        --hypr) want_hypr=1 ;;
        *) echo "unknown option: $arg" >&2; exit 1 ;;
    esac
done

mkdir -p "$qsdir"
if [[ -e "$qsdir/feathershell" && ! -L "$qsdir/feathershell" ]]; then
    echo "!! $qsdir/feathershell exists and is not a symlink; leaving it alone" >&2
    exit 1
fi
ln -sfn "$here" "$qsdir/feathershell"
echo ":: linked $qsdir/feathershell -> $here"

if [[ "${want_hypr:-0}" == 1 ]]; then
    line="source = $here/hypr/feathershell.conf"
    if grep -qxF "$line" "$hyprconf"; then
        echo ":: hyprland.conf already sources FeatherShell"
    else
        cp "$hyprconf" "$hyprconf.bak.$(date +%s)"
        printf '\n# FeatherShell\n%s\n' "$line" >> "$hyprconf"
        echo ":: added FeatherShell to $hyprconf (backup saved next to it)"
    fi
    if grep -qE '^\s*exec-once\s*=\s*waybar' "$HOME/.config/hypr/"*.conf 2>/dev/null; then
        echo "!! waybar is still autostarted; comment out 'exec-once = waybar' in autostart.conf"
    fi
    [[ -f "$HOME/.local/lib/hyprland/hyprbars.so" ]] || \
        echo "!! hyprbars not built yet: run ./scripts/build-hyprbars.sh for the traffic-light buttons"
fi

echo ":: run with: qs -c feathershell"
