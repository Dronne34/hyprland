#!/usr/bin/env bash

case "$1" in
up)
  brightnessctl set +10%
  ;;
down)
  brightnessctl set 10%-
  ;;
esac

bright=$(brightnessctl -m | awk -F, '{print substr($4, 0, length($4)-1)}')

notify-send -e -u low -t 5000 \
  --app-name="brightness" \
  -h string:x-canonical-private-synchronous:brightness \
  -h int:value:"$bright" \
  "☀️  Brightness: ${bright}%"
