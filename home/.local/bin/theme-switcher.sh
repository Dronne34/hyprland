#!/usr/bin/env bash

THEMES_DIR="$HOME/.config/themes"

SELECTED=$(find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | rofi -dmenu -i -p "Alege tema:")
[ -z "$SELECTED" ] && exit 0

THEME_PATH="$THEMES_DIR/$SELECTED"

# 1. Wallpaper (swaybg fără flicker prin suprapunere + actualizare wall-0.jpg pentru reboot)
WALLPAPER=$(find "$THEME_PATH" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | head -n 1)
if [ -n "$WALLPAPER" ]; then
    [ -d "$HOME/.config/screen" ] && cp "$WALLPAPER" "$HOME/.config/screen/wall-0.jpg"
    OLD_PID=$(pgrep -x swaybg)
    swaybg -i "$WALLPAPER" -m fill &
    disown
    sleep 0.3
    [ -n "$OLD_PID" ] && kill $OLD_PID 2>/dev/null
    pgrep -x conky > /dev/null && (pkill -x conky && conky -d &)
    pgrep -x conky > /dev/null && (pkill -x conky && conky -d &)
fi

# 2. Hyprland Lua
if [ -f "$THEME_PATH/hypr-colors.lua" ]; then
    cp "$THEME_PATH/hypr-colors.lua" "$HOME/.config/hypr/theme.lua"
    hyprctl reload
fi


# 4. Rofi
if [ -f "$THEME_PATH/rofi.rasi" ]; then
    cp "$THEME_PATH/rofi.rasi" "$HOME/.config/rofi/theme.rasi"
fi

# 5. Terminal (Alacritty & st)
if [ -f "$THEME_PATH/alacritty.toml" ]; then
    cp "$THEME_PATH/alacritty.toml" "$HOME/.config/alacritty/theme.toml"
fi

if [ -f "$THEME_PATH/st-colors.sh" ]; then
    cp "$THEME_PATH/st-colors.sh" "$HOME/.config/themes/current_st.sh"
    for pts in /dev/pts/[0-9]*; do
        [ -w "$pts" ] && bash "$THEME_PATH/st-colors.sh" > "$pts" 2>/dev/null
    done
fi

# 6. Vim
if [ -f "$THEME_PATH/vim-theme.vim" ]; then
    cp "$THEME_PATH/vim-theme.vim" "$HOME/.vim/current_theme.vim"
fi

# 7. Neovim (instanțele deschise)
if command -v nvim &> /dev/null; then
    for sock in /run/user/$(id -u)/nvim.*.0; do
        [ -S "$sock" ] && nvim --server "$sock" --remote-send "<Esc>:colorscheme $SELECTED<CR>" 2>/dev/null
    done
fi

notify-send "Temă activată" "Profilul $SELECTED a fost aplicat."
