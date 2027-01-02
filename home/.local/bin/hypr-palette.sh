#!/usr/bin/env bash

# Lista extinsă de culori: "Paletă - Nume | HEX | RGBA (80%)"
COLORS=(
  # --- CATPPUCCIN MOCHA ---
  "Catppuccin - Blue | #89b4fa | rgba(137, 180, 250, 0.8)"
  "Catppuccin - Lavender | #b4befe | rgba(180, 190, 254, 0.8)"
  "Catppuccin - Sapphire | #74c7ec | rgba(116, 199, 236, 0.8)"
  "Catppuccin - Sky | #89dceb | rgba(137, 220, 235, 0.8)"
  "Catppuccin - Teal | #94e2d5 | rgba(148, 226, 213, 0.8)"
  "Catppuccin - Green | #a6e3a1 | rgba(166, 227, 161, 0.8)"
  "Catppuccin - Yellow | #f9e2af | rgba(249, 226, 175, 0.8)"
  "Catppuccin - Peach | #fab387 | rgba(250, 179, 135, 0.8)"
  "Catppuccin - Red | #f38ba8 | rgba(243, 139, 168, 0.8)"
  "Catppuccin - Mauve | #cba6f7 | rgba(203, 166, 247, 0.8)"
  "Catppuccin - Pink | #f5c2e7 | rgba(245, 194, 231, 0.8)"
  "Catppuccin - Base | #1e1e2e | rgba(30, 30, 46, 0.8)"
  "Catppuccin - Mantle | #181825 | rgba(24, 24, 37, 0.8)"
  "Catppuccin - Surface0 | #313244 | rgba(49, 50, 68, 0.8)"

  # --- NORD ---
  "Nord - Frost Cyan | #88c0d0 | rgba(136, 192, 208, 0.8)"
  "Nord - Frost Teal | #8fbcbb | rgba(143, 188, 187, 0.8)"
  "Nord - Frost Blue | #81a1c1 | rgba(129, 161, 193, 0.8)"
  "Nord - Deep Blue | #5e81ac | rgba(94, 129, 172, 0.8)"
  "Nord - Aurora Red | #bf616a | rgba(191, 97, 106, 0.8)"
  "Nord - Aurora Orange | #d08770 | rgba(208, 135, 112, 0.8)"
  "Nord - Aurora Yellow | #ebcb8b | rgba(235, 203, 139, 0.8)"
  "Nord - Aurora Green | #a3be8c | rgba(163, 190, 140, 0.8)"
  "Nord - Aurora Purple | #b48ead | rgba(180, 142, 173, 0.8)"
  "Nord - Polar Night 1 | #2e3440 | rgba(46, 52, 64, 0.8)"
  "Nord - Polar Night 2 | #3b4252 | rgba(59, 66, 82, 0.8)"
  "Nord - Snow Storm | #eceff4 | rgba(236, 239, 244, 0.8)"

  # --- TOKYO NIGHT ---
  "Tokyo - Blue | #7aa2f7 | rgba(122, 162, 247, 0.8)"
  "Tokyo - Cyan | #7dcfff | rgba(125, 207, 255, 0.8)"
  "Tokyo - Purple | #bb9af7 | rgba(187, 154, 247, 0.8)"
  "Tokyo - Magenta | #ff007c | rgba(255, 0, 124, 0.8)"
  "Tokyo - Green | #9ece6a | rgba(158, 206, 106, 0.8)"
  "Tokyo - Orange | #ff9e64 | rgba(255, 158, 100, 0.8)"
  "Tokyo - Red | #f7768e | rgba(247, 118, 142, 0.8)"
  "Tokyo - Storm Bg | #24283b | rgba(36, 40, 59, 0.8)"
  "Tokyo - Night Bg | #1a1b26 | rgba(26, 27, 38, 0.8)"

  # --- GRUVBOX ---
  "Gruvbox - Red | #fb4934 | rgba(251, 73, 52, 0.8)"
  "Gruvbox - Green | #b8bb26 | rgba(184, 187, 38, 0.8)"
  "Gruvbox - Yellow | #fabd2f | rgba(250, 189, 47, 0.8)"
  "Gruvbox - Blue | #83a598 | rgba(131, 165, 152, 0.8)"
  "Gruvbox - Purple | #d3869b | rgba(211, 134, 155, 0.8)"
  "Gruvbox - Aqua | #8ec07c | rgba(142, 192, 124, 0.8)"
  "Gruvbox - Orange | #fe8019 | rgba(254, 128, 25, 0.8)"
  "Gruvbox - Dark Bg | #282828 | rgba(40, 40, 40, 0.8)"

  # --- DRACULA & ROSE PINE ---
  "Dracula - Purple | #bd93f9 | rgba(189, 147, 249, 0.8)"
  "Dracula - Pink | #ff79c6 | rgba(255, 121, 198, 0.8)"
  "Dracula - Cyan | #8be9fd | rgba(139, 233, 253, 0.8)"
  "Dracula - Green | #50fa7b | rgba(80, 250, 123, 0.8)"
  "Dracula - Bg | #282a36 | rgba(40, 42, 54, 0.8)"
  "RosePine - Love | #eb6f92 | rgba(235, 111, 146, 0.8)"
  "RosePine - Gold | #f6c177 | rgba(246, 193, 119, 0.8)"
  "RosePine - Rose | #ebbcba | rgba(235, 188, 186, 0.8)"
  "RosePine - Pine | #31748f | rgba(49, 116, 143, 0.8)"
  "RosePine - Iris | #c4a7e7 | rgba(196, 167, 231, 0.8)"
  "RosePine - Base | #191724 | rgba(25, 23, 36, 0.8)"
)

# Construiește meniul cu pătrățele colorate
MENU=""
for item in "${COLORS[@]}"; do
  name=$(echo "$item" | cut -d'|' -f1 | xargs)
  hex=$(echo "$item" | cut -d'|' -f2 | xargs)
  rgba=$(echo "$item" | cut -d'|' -f3 | xargs)
  MENU+="<span foreground='$hex'>███</span> <b>$name</b>  <span alpha='70%'>($hex)</span> | $rgba\n"
done

# 1. Lista principală pe 2 coloane cu selecție la un singur click
SELECTED=$(printf "%b" "$MENU" | wofi --dmenu \
  --allow-markup \
  --insensitive \
  --single-click \
  --columns 2 \
  --width 1100 \
  --height 650 \
  --prompt "Alege culoarea (HEX / RGBA)...")

# 2. Meniul secundar de format (HEX / RGBA 80% / RGBA 100%) tot cu un singur click
if [ -n "$SELECTED" ]; then
  HEX_CODE=$(echo "$SELECTED" | grep -oP '#[0-9a-fA-F]{6}' | head -n1)
  RGBA_80=$(echo "$SELECTED" | grep -oP 'rgba\([^)]+\)')
  RGBA_100="${RGBA_80/0.8/1.0}"

  FORMAT=$(printf "HEX: %s\nRGBA (80%%): %s\nRGBA (100%%): %s" "$HEX_CODE" "$RGBA_80" "$RGBA_100" |
    wofi --dmenu --single-click --width 420 --height 210 --prompt "Alege formatul de copiat...")

  if [ -n "$FORMAT" ]; then
    CHOSEN_CODE=$(echo "$FORMAT" | cut -d':' -f2- | xargs)
    echo -n "$CHOSEN_CODE" | wl-copy
    notify-send "Culoare copiată" "$CHOSEN_CODE"
  fi
fi
