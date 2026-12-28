#!/usr/bin/env bash
echo
tput setaf 3
echo "Installing packages and setup for Hyprland (Wayland)!"
tput sgr0
echo

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIR="$HOME/Github/extra"
GH="github.com"
RAW_SUB="raw"
GH_USER="githubusercontent.com"
AUR_SUB="aur"
ARCH_DOM="archlinux"
TLD="org"
USER_GH="Dronne34"
ST_REPO="st-9.3" # <-- Verifică dacă repo-ul tău pe GitHub se numește st-9.3 sau st

GREEN='\033[0;32m'
NC='\033[0m'

command -v git >/dev/null 2>&1 || {
  echo "Git not installed"; exit 1
}

# 1. Instalare pachete oficiale din pkglist_oficiale.txt
echo -e "Installing official packages..."
sudo pacman -Syu --needed --noconfirm base-devel curl zsh
if [ -f "$REPO_DIR/pkglist_oficiale.txt" ]; then
  sudo pacman -S --needed --noconfirm - <"$REPO_DIR/pkglist_oficiale.txt"
fi
echo -e "${GREEN}Official packages installed!${NC}\n"
xdg-user-dirs-update --force

# 2. Instalare pachete AUR din pkglist_aur.txt (pe disc, nu in /tmp)
echo -e "Installing AUR packages..."
mkdir -p "$HOME/.cache"
if [ -f "$REPO_DIR/pkglist_aur.txt" ]; then
  while read -r package; do
    [[ -z "$package" ]] && continue
    if ! pacman -Qm "$package" &>/dev/null; then
      echo -e "-> Installing $package from AUR..."
      rm -rf "$HOME/.cache/aur-$package"
      git clone "https://${AUR_SUB}.${ARCH_DOM}.${TLD}/${package}.git" "$HOME/.cache/aur-$package"
      (cd "$HOME/.cache/aur-$package" && makepkg -fsi --noconfirm)
      rm -rf "$HOME/.cache/aur-$package"
    else
      echo -e "-> $package is already installed. Skipping."
    fi
  done <"$REPO_DIR/pkglist_aur.txt"
fi

# 3. Restaurare configuratii din repo-ul curent (config/ si home/)
echo -e "Restoring dotfiles (config & home)..."
mkdir -p "$HOME/.config" "$HOME/.local"

if [ -d "$REPO_DIR/config" ]; then
  cp -rf "$REPO_DIR/config/"* "$HOME/.config/"
fi

if [ -d "$REPO_DIR/home" ]; then
  shopt -s dotglob
  for item in "$REPO_DIR/home/"*; do
    [[ "$(basename "$item")" == ".git" ]] && continue
    cp -rf "$item" "$HOME/"
  done
  shopt -u dotglob
fi

chmod +x "$HOME/.local/bin/"* "$HOME/.local/shell/"* "$HOME/.config/waybar/"*.sh "$HOME/.config/wofi/"*.sh 2>/dev/null || true
echo -e "${GREEN}Dotfiles restored!${NC}\n"

# 4. Instalare Oh-My-Zsh, Powerlevel10k, FZF si plugin-uri Autocomplete
echo -e "Installing Oh-My-Zsh, FZF and autocomplete plugins..."
rm -rf "$HOME/.fzf" "$HOME/.oh-my-zsh"

git clone --depth 1 "https://${GH}/junegunn/fzf.git" "$HOME/.fzf"
"$HOME/.fzf/install" --key-bindings --completion --no-update-rc

git clone --depth 1 "https://${GH}/ohmyzsh/ohmyzsh.git" "$HOME/.oh-my-zsh"
git clone --depth 1 "https://${GH}/zsh-users/zsh-autosuggestions" "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
git clone --depth 1 "https://${GH}/zsh-users/zsh-completions" "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-completions"
git clone --depth 1 "https://${GH}/zsh-users/zsh-syntax-highlighting.git" "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
git clone --depth 1 "https://${GH}/romkatv/powerlevel10k.git" "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
echo -e "${GREEN}Oh-My-Zsh & autocomplete done!${NC}\n"

# 5. Clonare si compilare terminal st (repo separat)
echo -e "Building and installing st terminal..."
mkdir -p "$HOME/Github"
rm -rf "$HOME/Github/$ST_REPO"
git clone "https://${GH}/${USER_GH}/${ST_REPO}.git" "$HOME/Github/$ST_REPO"
(cd "$HOME/Github/$ST_REPO" && sudo make clean install)
echo -e "${GREEN}st terminal installed!${NC}\n"

# 6. Teme, Iconite si Cursor (Arc-Dark, Numix, Bibata-Modern-Ice)
mkdir -p "$DIR" "$HOME/.icons" "$HOME/.themes"
cd "$DIR"

echo -e "Installing numix-icons..."
wget -q --show-progress "https://${RAW_SUB}.${GH_USER}/${USER_GH}/numix-icons/main/Numix.tar.gz"
tar -xf Numix.tar.gz
cp -rf Numix "$HOME/.icons/"
rm -rf Numix*

echo -e "Installing cursor Bibata-Modern-Ice..."
wget -q --show-progress "https://${GH}/ful1e5/Bibata_Cursor/releases/download/v2.0.4/Bibata-Modern-Ice.tar.xz"
tar -xf Bibata-Modern-Ice.tar.xz
cp -rf Bibata-Modern-Ice "$HOME/.icons/"
rm -rf Bibata-*

echo -e "Installing Arc-Dark theme..."
mkdir -p /tmp/arc-extract && cd /tmp/arc-extract
DEB_HOST="ftp.de.debian"
DEB_PATH="debian/pool/main/a/arc-theme/arc-theme_20221218-1_all.deb"
wget -q --show-progress "http://${DEB_HOST}.${TLD}/${DEB_PATH}"
ar x arc-theme_20221218-1_all.deb
tar -xf data.tar.xz
cp -rf usr/share/themes/Arc* "$HOME/.themes/"
sudo cp -rf usr/share/themes/Arc* /usr/share/themes/
cd "$DIR"
rm -rf /tmp/arc-extract

# Aplicare tema Arc-Dark, iconite Papirus-Dark si cursor Bibata pe Wayland
gsettings set org.gnome.desktop.interface gtk-theme 'Arc-Dark' || true
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice' || true
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
echo -e "${GREEN}Themes and icons done!${NC}\n"

# 7. Restaurare fisiere din system/ (99-elan-touchpad.rules, pacman.conf, etc.)
echo -e "Applying system configuration files..."
if [ -d "$REPO_DIR/system" ]; then
  [ -f "$REPO_DIR/system/pacman.conf" ] && sudo cp -f "$REPO_DIR/system/pacman.conf" /etc/
  [ -f "$REPO_DIR/system/vconsole.conf" ] && sudo cp -f "$REPO_DIR/system/vconsole.conf" /etc/
  [ -f "$REPO_DIR/system/oblivion.xml" ] && sudo mkdir -p /usr/share/gtksourceview-4/styles && sudo cp -f "$REPO_DIR/system/oblivion.xml" /usr/share/gtksourceview-4/styles/
  [ -f "$REPO_DIR/system/99-elan-touchpad.rules" ] && sudo cp -f "$REPO_DIR/system/99-elan-touchpad.rules" /etc/udev/rules.d/
  sudo udevadm control --reload-rules && sudo udevadm trigger
fi
# Activare UTF-8 (necesar pentru simbolurile Nerd Fonts in terminal si Neovim)
sudo sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
sudo locale-gen
echo "LANG=en_US.UTF-8" | sudo tee /etc/locale.conf
fc-cache -fv

# 8. Servicii si plugin-uri Tmux
sudo systemctl start man-db.service || true
ya pkg install

echo -e "${GREEN}All done for Hyprland! Reboot and enjoy.${NC}"
