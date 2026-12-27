#!/usr/bin/env bash
dir="$HOME/Pictures/Wallpapers"
img="$(find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | shuf -n 1)"
exec "$HOME/.local/bin/set-wallpaper.sh" "$img"
