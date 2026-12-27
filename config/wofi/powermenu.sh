#!/usr/bin/env bash

if pgrep -x "wofi" >/dev/null; then
  pkill -x "wofi"
  exit 0
fi

op_lock=$(printf "<span size='20000'>\U000f033e</span>    Lock")
op_suspend=$(printf "<span size='20000'>\U000f04b2</span>    Suspend")
op_logout=$(printf "<span size='20000'>\U000f0343</span>    Logout")
op_reboot=$(printf "<span size='20000'>\U000f0709</span>    Reboot")
op_shutdown=$(printf "<span size='20000'>\U000f0425</span>    Shutdown")

options="$op_lock\n$op_suspend\n$op_logout\n$op_reboot\n$op_shutdown"

chosen=$(echo -e "$options" | wofi --dmenu \
  --allow-markup \
  --prompt "Power Menu" \
  --width 700 \
  --height 500 \
  --location center \
  --cache-file /dev/null \
  --hide-scroll)

case "$chosen" in
*Lock*)
  hyprlock
  ;;
*Suspend*)
  systemctl suspend
  ;;
*Logout*)
  loginctl terminate-session "$XDG_SESSION_ID" || pkill -TERM Hyprland
  ;;
*Reboot*)
  systemctl reboot
  ;;
*Shutdown*)
  systemctl poweroff
  ;;
esac
