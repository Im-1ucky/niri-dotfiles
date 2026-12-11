#!/usr/bin/env bash

set -e

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"

INSTALL_PACKAGES=false
INSTALL_BOOT=false

for arg in "$@"; do
  case "$arg" in
  --packages) INSTALL_PACKAGES=true ;;
  --boot) INSTALL_BOOT=true ;;
  *)
    echo "Unknown option: $arg"
    echo "Usage: ./install.sh [--packages] [--boot]"
    exit 1
    ;;
  esac
done

echo "Installing niri-dotfiles..."
echo "Repository: $REPO"
echo "Home:       $HOME"
echo

# -----------------------
# Backup
# -----------------------

BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

echo "Creating backup at:"
echo "$BACKUP"
echo

mkdir -p "$BACKUP"

# -----------------------
# .config (includes starship.toml & mimeapps.list)
# -----------------------

echo "Installing .config..."

mkdir -p "$CONFIG_DIR"

for item in "$REPO/.config"/*; do
  name="$(basename "$item")"

  if [[ -e "$CONFIG_DIR/$name" ]]; then
    mv "$CONFIG_DIR/$name" "$BACKUP/"
  fi

  cp -r "$item" "$CONFIG_DIR/"
done

# -----------------------
# Scripts & Permissions
# -----------------------

echo "Installing scripts..."

mkdir -p "$CONFIG_DIR/scripts"

cp -r "$REPO/scripts/." "$CONFIG_DIR/scripts/"

chmod +x "$CONFIG_DIR/scripts/"*.sh 2>/dev/null || true
chmod +x "$CONFIG_DIR/waybar/scripts/"*.sh 2>/dev/null || true
chmod +x "$CONFIG_DIR/theme/"*.sh 2>/dev/null || true

# -----------------------
# Theme system
# -----------------------

echo "Setting up theme system..."

mkdir -p "$CONFIG_DIR/theme"

# Use black as the initial theme on a fresh install.
if [[ ! -f "$CONFIG_DIR/theme/current-theme" ]]; then
  "$CONFIG_DIR/theme/apply-theme.sh" black
fi

# Generate runtime theme files.
"$CONFIG_DIR/theme/generate.sh"

# -----------------------
# Optional boot themes (GRUB & Plymouth)
# -----------------------

if [[ "$INSTALL_BOOT" == true ]]; then
  echo
  echo "Installing boot themes..."

  if [[ -f "$REPO/grub/minegrub-theme/install_theme.sh" ]]; then
    echo "Installing Minegrub GRUB theme..."
    (cd "$REPO/grub/minegrub-theme" && sudo bash ./install_theme.sh)
  fi

  if [[ -f "$REPO/plymouth/Ben10-plymouth-theme/install.sh" ]]; then
    echo "Installing Ben10 Plymouth theme..."
    (cd "$REPO/plymouth/Ben10-plymouth-theme" && sudo bash ./install.sh)
  fi
fi

# -----------------------
# Optional packages
# -----------------------

if [[ "$INSTALL_PACKAGES" == true ]]; then

  echo
  echo "Installing packages..."

  if [[ -f "$REPO/pkglist.txt" ]]; then
    echo
    echo "Installing official Arch packages..."
    sudo pacman -S --needed - <"$REPO/pkglist.txt"
  fi

  if [[ -f "$REPO/aurlist.txt" ]]; then
    if command -v yay >/dev/null 2>&1; then
      echo
      echo "Installing AUR packages using yay..."
      yay -S --needed - <"$REPO/aurlist.txt"
    elif command -v paru >/dev/null 2>&1; then
      echo
      echo "Installing AUR packages using paru..."
      paru -S --needed - <"$REPO/aurlist.txt"
    else
      echo
      echo "No AUR helper found (yay or paru). Skipping AUR packages."
    fi
  fi

  if [[ -f "$REPO/flatpaklist.txt" ]]; then
    if command -v flatpak >/dev/null 2>&1; then
      echo
      echo "Installing Flatpak applications..."
      while IFS= read -r app; do
        [[ -z "$app" ]] && continue
        flatpak install -y flathub "$app"
      done <"$REPO/flatpaklist.txt"
    else
      echo
      echo "Flatpak is not installed. Skipping Flatpak applications."
    fi
  fi

  if [[ -f "$REPO/npmlist.txt" ]]; then
    if command -v npm >/dev/null 2>&1; then
      echo
      echo "Installing global npm packages..."
      while IFS= read -r package; do
        [[ -z "$package" ]] && continue
        npm install -g "$package"
      done <"$REPO/npmlist.txt"
    else
      echo
      echo "npm is not installed. Skipping global npm packages."
    fi
  fi
fi

# -----------------------
# Done
# -----------------------

echo
echo "Installation complete."
echo
echo "Backup:"
echo "$BACKUP"

if [[ "$INSTALL_PACKAGES" == false || "$INSTALL_BOOT" == false ]]; then
  echo
  echo "Optional steps skipped. Run with:"
  echo "  ./install.sh --packages   # install pacman, AUR, flatpak, npm packages"
  echo "  ./install.sh --boot       # install GRUB and Plymouth themes"
fi
