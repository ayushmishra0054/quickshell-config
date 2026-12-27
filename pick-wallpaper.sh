#!/bin/sh
dir="$HOME/Pictures/Wallpapers"
choice=$(ls "$dir" | fuzzel --dmenu --prompt "wallpaper: ") || exit 0
exec "$HOME/.local/bin/set-wallpaper.sh" "$dir/$choice"