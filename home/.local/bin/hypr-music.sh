#!/usr/bin/env bash

MUSIC_DIR="${HOME}/Music"
TMP_COVER_PATH="/tmp/ncmpcpp_cover-${USER}.jpg"
TMP_RAW_COVER="/tmp/ncmpcpp_raw-${USER}"
CHECK_EXIFTOOL=$(command -v exiftool)

# Exit if $USER is in TTY
if [ "$TERM" = "linux" ]; then
  exit 1
fi

current_title="$(mpc --host=localhost --port=6500 -f %title% current | tr -d '"')"
current_artist="$(mpc --host=localhost --port=6500 -f %artist% current | tr -d '"')"

# Remove file extension name if title is empty
if [ -z "$current_title" ]; then
  file_name="$(mpc --host=localhost --port=6500 -f %file% current | tr -d '"')"
  file_name=${file_name::"-4"}
  current_title="${file_name}"
  current_artist='Unknown Artist'
fi

# Taie titlul și artistul dacă depășesc 26 de caractere (previne lățirea chenarului)
MAX_LEN=18
if [ ${#current_title} -gt $MAX_LEN ]; then
  current_title="${current_title:0:$MAX_LEN}..."
fi

if [ ${#current_artist} -gt $MAX_LEN ]; then
  current_artist="${current_artist:0:$MAX_LEN}..."
fi

# Extract and resize album cover to 128x128
SONG="$MUSIC_DIR/$(mpc --host=localhost --port=6500 --format "%file%" current)"

if [ -n "$CHECK_EXIFTOOL" ]; then
  PICTURE_TAG="-Picture"
  [[ "$SONG" = *".m4a" ]] && PICTURE_TAG="-CoverArt"

  exiftool -b "$PICTURE_TAG" "$SONG" > "$TMP_RAW_COVER" 2>/dev/null
  if [ -s "$TMP_RAW_COVER" ]; then
    ffmpeg -y -i "$TMP_RAW_COVER" -vf "scale=128:128:force_original_aspect_ratio=decrease,pad=128:128:(ow-iw)/2:(oh-ih)/2" "$TMP_COVER_PATH" -loglevel error
    rm -f "$TMP_RAW_COVER"
  else
    rm -f "$TMP_COVER_PATH"
  fi
else
  ffmpeg -y -i "$SONG" -an -vf "scale=128:128:force_original_aspect_ratio=decrease,pad=128:128:(ow-iw)/2:(oh-ih)/2" "$TMP_COVER_PATH" -loglevel error
fi

# Check if image is valid
img_data=$(identify "$TMP_COVER_PATH" 2>&1)
if [[ "$img_data" = *"insufficient"* ]] || [ ! -s "$TMP_COVER_PATH" ]; then
  if [ -f "${XDG_DATA_HOME:-$HOME/.local/share}/icons/vinyl.svg" ]; then
    TMP_COVER_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/icons/vinyl.svg"
  else
    TMP_COVER_PATH="audio-x-generic"
  fi
fi

# Send synchronous notification to SwayNC
notify-send -e -u normal -t 3000 \
  --app-name="ncmpcpp" \
  -h string:x-canonical-private-synchronous:music \
  -i "$TMP_COVER_PATH" \
  "$current_title" "$current_artist"
