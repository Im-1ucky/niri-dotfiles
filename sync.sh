#!/bin/bash

set -e

REPO="$HOME/niri-dotfiles"

echo "Syncing configs..."

sync_dir() {
  local src="$1"
  local dest="$2"

  if [[ -L "$src" && "$(readlink -f "$src")" == "$(readlink -f "$dest")" ]]; then
    echo "Skipping symlinked $src"
    return 0
  fi

  rm -rf "$dest"
  mkdir -p "$dest"
  cp -r "$src/." "$dest/"
}

# -----------------------
# .config
# -----------------------

mkdir -p "$REPO/.config"

sync_dir ~/.config/btop "$REPO/.config/btop"
sync_dir ~/.config/fastfetch "$REPO/.config/fastfetch"
sync_dir ~/.config/ghostty "$REPO/.config/ghostty"
sync_dir ~/.config/gtk-3.0 "$REPO/.config/gtk-3.0"
sync_dir ~/.config/gtk-4.0 "$REPO/.config/gtk-4.0"

sync_dir ~/.config/hypr "$REPO/.config/hypr"
rm -f "$REPO/.config/hypr/generated-theme.conf"

sync_dir ~/.config/kitty "$REPO/.config/kitty"
rm -f "$REPO/.config/kitty/current-theme.conf"
rm -f "$REPO/.config/kitty/generated-theme.conf"
rm -f "$REPO/.config/kitty/"*.bak

sync_dir ~/.config/Kvantum "$REPO/.config/Kvantum"

sync_dir ~/.config/niri "$REPO/.config/niri"
rm -f "$REPO/.config/niri/generated-theme.kdl"

sync_dir ~/.config/nvim "$REPO/.config/nvim"
rm -f "$REPO/.config/nvim/LICENSE"
rm -f "$REPO/.config/nvim/README.md"
rm -f "$REPO/.config/nvim/lua/plugins/example.lua"
rm -f "$REPO/.config/nvim/.neoconf.json"

sync_dir ~/.config/nwg-look "$REPO/.config/nwg-look"
sync_dir ~/.config/qt5ct "$REPO/.config/qt5ct"

sync_dir ~/.config/rofi "$REPO/.config/rofi"
rm -f "$REPO/.config/rofi/generated-theme.rasi"
rm -f "$REPO/.config/rofi/generated-powermenu.rasi"

sync_dir ~/.config/swaync "$REPO/.config/swaync"
rm -f "$REPO/.config/swaync/generated-theme.css"

sync_dir ~/.config/waybar "$REPO/.config/waybar"
rm -f "$REPO/.config/waybar/generated-theme.css"

chmod -R u+rwX "$REPO/.config/yazi" 2>/dev/null || true
rm -rf "$REPO/.config/yazi"
mkdir -p "$REPO/.config/yazi"
cp -f ~/.config/yazi/*.toml "$REPO/.config/yazi/"

# -----------------------
# Theme system
# -----------------------

if [[ ! -L ~/.config/theme ]]; then
  rm -rf "$REPO/.config/theme"
  mkdir -p "$REPO/.config/theme"

  cp ~/.config/theme/*.sh "$REPO/.config/theme/"
  cp -r ~/.config/theme/themes "$REPO/.config/theme/"
fi

# -----------------------
# Scripts
# -----------------------

rm -rf "$REPO/scripts"
mkdir -p "$REPO/scripts"

find ~/.config/scripts -maxdepth 1 -type f -name "*.sh" ! -name "sync.sh" \
  -exec cp {} "$REPO/scripts/" \;

# -----------------------
# Root .config files
# -----------------------

cp ~/.config/mimeapps.list "$REPO/.config/" 2>/dev/null || true
cp ~/.config/starship.toml "$REPO/.config/" 2>/dev/null || true

# -----------------------
# Package lists
# -----------------------

echo "Updating package lists..."

pacman -Qqe >"$REPO/pkglist.txt"
pacman -Qqem >"$REPO/aurlist.txt"

if command -v flatpak >/dev/null 2>&1; then
  flatpak list --app --columns=application | sort >"$REPO/flatpaklist.txt"
fi

if command -v npm >/dev/null 2>&1; then
  npm list -g --depth=0 --parseable 2>/dev/null |
    tail -n +2 |
    sed 's|.*/node_modules/||' |
    sort >"$REPO/npmlist.txt"
fi

echo "Package lists updated."
echo "Synchronization completed."
