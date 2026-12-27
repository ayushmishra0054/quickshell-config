#!/usr/bin/env bash
set -euo pipefail

img="$(realpath "$1")"
cache="$HOME/.cache/myshell"
mkdir -p "$cache"
echo "$img" > "$cache/wallpaper"

# 1. show it. CHECK hyprpaper's docs for your installed version: this IPC syntax is a guess
hyprctl hyprpaper wallpaper ",$img"

# 2. palette, blurred copy and config snippets
"$HOME/.local/bin/palette.py" "$img" > /dev/null

# 3. reload the consumers (Quickshell reloads itself, hyprlock reads its config at lock time)
hyprctl reload
pkill -USR1 -x kitty || true   # kitty reloads its config on SIGUSR1