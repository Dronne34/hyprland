#!/usr/bin/env bash

export LC_ALL=C.UTF-8
export LANG=C.UTF-8

# Asigură accesul la serverul de notificări (SwayNC) chiar dacă scriptul rulează din fundal fără terminal
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=${XDG_RUNTIME_DIR}/bus}"

# Folosește flock pentru a evita suprapunerea fără ca scriptul să se omoare singur
LOCK_FILE="/tmp/ncmpcpp_notify-${USER}.lock"
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
  exit 0
fi

MUSIC_DIR="${HOME}/Music"
TMP_COVER_PATH="/tmp/ncmpcpp_cover-${USER}.jpg"
TMP_RAW_COVER="/tmp/ncmpcpp_raw-${USER}"
LAST_SONG_FILE="/tmp/ncmpcpp_last_song-${USER}"
CHECK_EXIFTOOL=$(command -v exiftool)

# Mică întârziere (150ms) pentru a lăsa MPD să stabilizeze melodia la apăsări rapide
sleep 0.15

# Citește numele fișierului și artistul din MPD
current_file=$(mpc --host=localhost --port=6500 --format "%file%" current)
current_artist=$(mpc --host=localhost --port=6500 --format "%artist%" current | tr -d '"' | tr -cd '[:print:]')
status=$(mpc --host=localhost --port=6500 status | sed -n '2p' | awk '{print $1}')

# Oprește scriptul dacă playerul nu redă activ (ex: pauză, stop sau playlist golit)
if [ "$status" != "[playing]" ] || [ -z "$current_file" ]; then
  if [ -z "$status" ]; then
    rm -f "$LAST_SONG_FILE"
  fi
  exit 0
fi

# Verifică dacă melodia curentă este aceeași cu ultima notificată (evită notificarea la resume)
if [ -f "$LAST_SONG_FILE" ] && [ "$(cat "$LAST_SONG_FILE")" = "$current_file" ]; then
  exit 0
fi
echo "$current_file" >"$LAST_SONG_FILE"

# Folosește numele fișierului (fără folder și fără extensie) ca titlu curat
base_name="$(basename "$current_file")"
current_title="${base_name%.*}"

# Elimină eventualele spații de la început
current_title="${current_title#"${current_title%%[![:space:]]*}"}"
current_artist="${current_artist#"${current_artist%%[![:space:]]*}"}"

[ -z "$current_artist" ] && current_artist="Now Playing"

# Taie titlul și artistul
MAX_TITLE_LEN=24
if [ ${#current_title} -gt $MAX_TITLE_LEN ]; then
  current_title="$(printf '%s' "$current_title" | cut -c 1-$MAX_TITLE_LEN)..."
fi

MAX_ARTIST_LEN=24
if [ ${#current_artist} -gt $MAX_ARTIST_LEN ]; then
  current_artist="$(printf '%s' "$current_artist" | cut -c 1-$MAX_ARTIST_LEN)..."
fi

# Curăță obligatoriu coperțile vechi înainte de a extrage una nouă
rm -f "$TMP_COVER_PATH" "$TMP_RAW_COVER"

# Extract and resize album cover to 128x128
SONG="$MUSIC_DIR/$current_file"

if [ -n "$CHECK_EXIFTOOL" ]; then
  PICTURE_TAG="-Picture"
  [[ "$SONG" = *".m4a" ]] && PICTURE_TAG="-CoverArt"

  exiftool -b "$PICTURE_TAG" "$SONG" >"$TMP_RAW_COVER" 2>/dev/null
  if [ -s "$TMP_RAW_COVER" ]; then
    ffmpeg -y -i "$TMP_RAW_COVER" -vf "scale=128:128:force_original_aspect_ratio=decrease,pad=128:128:(ow-iw)/2:(oh-ih)/2" "$TMP_COVER_PATH" -loglevel error
  fi
  rm -f "$TMP_RAW_COVER"
else
  ffmpeg -y -i "$SONG" -an -vf "scale=128:128:force_original_aspect_ratio=decrease,pad=128:128:(ow-iw)/2:(oh-ih)/2" "$TMP_COVER_PATH" -loglevel error
fi

# Verifică dacă imaginea a fost creată și este validă
if [ -s "$TMP_COVER_PATH" ] && identify "$TMP_COVER_PATH" >/dev/null 2>&1; then
  ICON_PATH="$TMP_COVER_PATH"
elif [ -f "${XDG_DATA_HOME:-$HOME/.local/share}/icons/vinyl.svg" ]; then
  ICON_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/icons/vinyl.svg"
else
  ICON_PATH="audio-x-generic"
fi

# Send synchronous notification to SwayNC
notify-send -e -u normal -t 5000 \
  --app-name="ncmpcpp" \
  -h string:x-canonical-private-synchronous:music \
  -i "$ICON_PATH" \
  "$current_title" "$current_artist"
