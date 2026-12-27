#!/usr/bin/env bash

case "$1" in
up)
  pamixer --unmute
  pamixer --increase 10 --set-limit 100
  ;;
down)
  pamixer --unmute
  pamixer --decrease 10
  ;;
mute)
  pamixer --toggle-mute
  ;;
esac

if [ "$(pamixer --get-mute)" = "true" ]; then
  dunstify -r 3456 -t 1500 -i audio-volume-muted \
    -h string:bgcolor:#2B323A -h string:fgcolor:#FFFFFF -h string:frcolor:#ff5555 \
    "Volume: Muted"
else
  vol=$(pamixer --get-volume)
  dunstify -r 3456 -t 1500 -i audio-volume-high \
    -h string:bgcolor:#2F3345 -h string:fgcolor:#FFFFFF -h string:frcolor:#009CFF \
    -h int:value:"$vol" \
    "Volume: ${vol}%"
fi

canberra-gtk-play -i audio-volume-change -d "changeVolume" 2>/dev/null &
