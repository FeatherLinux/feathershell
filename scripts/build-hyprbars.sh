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

# Use the plugin tag for this exact Hyprland version, else the newest tag for
# the same major.minor (e.g. v0.57.0 for Hyprland 0.57.2), else main.
tag=$(git -C "$src" tag --list "v${ver}" | tail -n1)
[[ -n "$tag" ]] || tag=$(git -C "$src" tag --list "v${ver%.*}.*" | sort -V | tail -n1)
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
