#!/usr/bin/env bash
# Builds the hyprbars plugin against the installed Hyprland headers
# (this Hyprland build has no hyprpm) and installs it to ~/.local/lib/hyprland.
set -euo pipefail

ver=$(pkg-config --modversion hyprland)
src="${XDG_CACHE_HOME:-$HOME/.cache}/feathershell/hyprland-plugins"
dest="$HOME/.local/lib/hyprland"

echo ":: Hyprland $ver"
if [[ -d "$src/.git" ]]; then
    git -C "$src" fetch --tags --quiet
else
    git clone --quiet https://github.com/hyprwm/hyprland-plugins "$src"
fi

# Use the newest plugin tag that matches this Hyprland version, else main.
tag=$(git -C "$src" tag --list "v${ver}*" | sort -V | tail -n1)
if [[ -n "$tag" ]]; then
    echo ":: checking out $tag"
    git -C "$src" checkout --quiet "$tag"
else
    echo ":: no tag for v$ver, using main (if it fails to build, pick a matching commit)"
    git -C "$src" checkout --quiet main
    git -C "$src" pull --quiet --ff-only
fi

make -C "$src/hyprbars" all
mkdir -p "$dest"
install -m644 "$src/hyprbars/hyprbars.so" "$dest/hyprbars.so"
echo ":: installed $dest/hyprbars.so"
