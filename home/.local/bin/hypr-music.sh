#!/usr/bin/env bash

MUSIC_DIR="${HOME}/Music"
TMP_COVER_PATH="/tmp/ncmpcpp_cover-${USER}.jpg"
TMP_SONG="/tmp/current-song"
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

# Extract album cover
if [ -n "$CHECK_EXIFTOOL" ]; then
  SONG="$MUSIC_DIR/$(mpc --host=localhost --port=6500 --format "%file%" current)"
  PICTURE_TAG="-Picture"

  if [[ "$SONG" = *".m4a" ]]; then
    PICTURE_TAG="-CoverArt"
  fi

  exiftool -b "$PICTURE_TAG" "$SONG" > "$TMP_COVER_PATH" 2>/dev/null
else
  cp "$MUSIC_DIR/$(mpc --host=localhost --port=6500 --format %file% current)" "$TMP_SONG"

  ffmpeg \
    -hide_banner \
    -loglevel 0 \
    -y \
    -i "$TMP_SONG" \
    -vf scale=300:-1 \
    "$TMP_COVER_PATH" > /dev/null 2>&1

  rm -f "$TMP_SONG"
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
