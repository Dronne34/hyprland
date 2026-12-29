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
  notify-send -e -u low -t 2000 \
    --app-name="volume" \
    -h string:x-canonical-private-synchronous:volume \
    -h int:value:0 \
    "🔇  Volume: Muted"
else
  vol=$(pamixer --get-volume)
  notify-send -e -u low -t 2000 \
    --app-name="volume" \
    -h string:x-canonical-private-synchronous:volume \
    -h int:value:"$vol" \
    "🔊  Volume: ${vol}%"
fi


canberra-gtk-play -i audio-volume-change -d "changeVolume" 2>/dev/null &
