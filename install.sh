#!/usr/bin/env bash
# FeatherShell installer.
#   ./install.sh           link the shell into ~/.config/quickshell/feathershell
#   ./install.sh --hypr    also load hypr/feathershell.lua from ~/.config/hypr/hyprland.lua
#   ./install.sh --deps    also install the required packages with pacman
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
qsdir="$HOME/.config/quickshell"
hyprconf="$HOME/.config/hypr/hyprland.lua"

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
    # Hyprland 0.57+ only reads Lua configs.
    if [[ ! -f "$hyprconf" ]]; then
        echo "!! $hyprconf not found." >&2
        [[ -f "$HOME/.config/hypr/hyperland.lua" ]] && \
            echo "!! Found hyperland.lua (misspelled). Rename it to hyprland.lua so Hyprland loads it, then re-run." >&2
        exit 1
    fi
    line="dofile(\"$here/hypr/feathershell.lua\")"
    if grep -qF "$here/hypr/feathershell.lua" "$hyprconf"; then
        echo ":: hyprland.lua already loads FeatherShell"
    else
        cp "$hyprconf" "$hyprconf.bak.$(date +%s)"
        printf '\n-- FeatherShell (keep this last)\n%s\n' "$line" >> "$hyprconf"
        echo ":: added FeatherShell to $hyprconf (backup saved next to it)"
    fi
    if grep -rqs "waybar" "$HOME/.config/hypr/"*.lua "$HOME/.config/hypr/modules/" 2>/dev/null; then
        echo "!! waybar is still started by your Hyprland config; remove it so it doesn't cover the menu bar"
    fi
    [[ -f "$HOME/.local/lib/hyprland/hyprbars.so" ]] || \
        echo "!! hyprbars not built yet: run ./scripts/build-hyprbars.sh for the traffic-light buttons"
fi

echo ":: run with: qs -c feathershell"
