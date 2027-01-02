#!/usr/bin/env bash

DATA_DIR="$HOME/.local/share/Blista-Kanjo-Emoji"
EMOJI_SRC="$DATA_DIR/emoji"
KAOMOJI_SRC="$DATA_DIR/kaomoji"
CACHE_FILE="$HOME/.cache/hypr-emoji.txt"

if [ ! -s "$EMOJI_SRC" ]; then
  notify-send "Hypr Emoji" "Lipsește fișierul: $EMOJI_SRC" 2>/dev/null
  exit 1
fi

# Reconstruiește cache-ul dacă lipsește sau dacă fișierele sursă s-au modificat
if [ ! -s "$CACHE_FILE" ] || [ "$EMOJI_SRC" -nt "$CACHE_FILE" ] || { [ -f "$KAOMOJI_SRC" ] && [ "$KAOMOJI_SRC" -nt "$CACHE_FILE" ]; }; then
  grep -v "skin tone" "$EMOJI_SRC" |
    sed -E 's/;.*$//; s/⊛ //g; s/&/\&amp;/g; s/^[[:space:]]+//; s/[[:space:]]+/ /g' >"$CACHE_FILE"

  # Adaugă și fișierul kaomoji dacă îl creezi în același folder
  if [ -s "$KAOMOJI_SRC" ]; then
    sed -E 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' "$KAOMOJI_SRC" >>"$CACHE_FILE"
  fi
fi

# Deschide meniul wofi
CHOSEN=$(wofi --dmenu --prompt "Emoji:" --insensitive --width 1100 --height 650 <"$CACHE_FILE")
[ -z "$CHOSEN" ] && exit 0

# Extrage simbolul curat
if [[ "$CHOSEN" == *"[kaomoji:"* ]]; then
  SYMBOL=$(echo "$CHOSEN" | sed 's/ \[kaomoji:.*//')
else
  SYMBOL=$(echo "$CHOSEN" | awk '{print $1}')
fi

# Copiază în clipboard și lipește în fereastra activă
echo -n "$SYMBOL" | wl-copy

if command -v wtype >/dev/null 2>&1; then
  sleep 0.1
  wtype "$SYMBOL"
fi
