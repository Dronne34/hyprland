#!/usr/bin/env bash

DIR="$HOME/.config/screen"
CACHE="/tmp/current_wallpaper"
CURRENT=$(cat "$CACHE" 2>/dev/null)

# Alege o imagine aleatorie diferită de cea curentă
WALL=$(find "$DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) ! -path "$CURRENT" | shuf -n 1)

# Fallback dacă există o singură imagine în folder
[ -z "$WALL" ] && WALL="$CURRENT"

echo "$WALL" >"$CACHE"

# Pornește noul swaybg înainte să îl oprească pe cel vechi (fără ecran negru!)
swaybg -i "$WALL" -m fill >/dev/null 2>&1 &
sleep 0.2
pkill -o swaybg 2>/dev/null
