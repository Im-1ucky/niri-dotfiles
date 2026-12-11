#!/bin/bash

source "$HOME/.config/theme/colors.sh"
source "$HOME/.config/theme/app.sh"

PRIMARY_HEX="${PRIMARY#\#}"
INACTIVE_HEX="${INACTIVE#\#}"

# -----------------------
# SwayNC
# -----------------------

CURRENT_THEME_NAME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)
if [[ "$CURRENT_THEME_NAME" == "black" ]]; then
  SWAYNC_TOGGLE_FG="#d6dadb"
else
  SWAYNC_TOGGLE_FG="@background"
fi

cat >"$HOME/.config/swaync/generated-theme.css" <<INNER_EOF
@define-color primary $PRIMARY;
@define-color foreground $FOREGROUND;
@define-color red $RED;
@define-color toggle_fg $SWAYNC_TOGGLE_FG;
INNER_EOF

# -----------------------
# Waybar
# -----------------------

CURRENT_THEME_NAME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)
if [[ "$CURRENT_THEME_NAME" == "black" ]]; then
  ACCENT="${ACCENT:-#d6dadb}"
  ACCENT_FG="${ACCENT_FG:-#09090b}"
else
  ACCENT="${ACCENT:-$PRIMARY}"
  ACCENT_FG="${ACCENT_FG:-#f4f4f5}"
fi

cat >"$HOME/.config/waybar/generated-theme.css" <<INNER_EOF
@define-color primary $PRIMARY;
@define-color accent $ACCENT;
@define-color accent_fg $ACCENT_FG;
INNER_EOF

# -----------------------
# Kitty
# -----------------------

cat >"$HOME/.config/kitty/generated-theme.conf" <<INNER_EOF
# Generated from ~/.config/theme/colors.sh

cursor $PRIMARY
cursor_trail_color $PRIMARY
active_border_color $PRIMARY
INNER_EOF

# -----------------------
# Rofi
# -----------------------

cat >"$HOME/.config/rofi/generated-theme.rasi" <<INNER_EOF
* {
    primary: $PRIMARY;
    foreground: $FOREGROUND;
    urgent: $RED;
}
INNER_EOF

# -----------------------
# Rofi Power Menu
# -----------------------

cat >"$HOME/.config/rofi/generated-powermenu.rasi" <<INNER_EOF
* {
    primary: $PRIMARY;
}
INNER_EOF

# -----------------------
# Hyprland
# -----------------------

cat >"$HOME/.config/hypr/generated-theme.conf" <<INNER_EOF
\$primary = rgb(${PRIMARY#\#})
\$inactive = rgb(${INACTIVE#\#})

\$terminal = $TERMINAL
\$fileManager = $FILE_MANAGER
\$menu = $MENU -show drun
INNER_EOF

# -----------------------
# Niri
# -----------------------

cat >"$HOME/.config/niri/generated-theme.kdl" <<INNER_EOF
// Generated from ~/.config/theme/colors.sh

layout {
    focus-ring {
        active-color "$PRIMARY"
    }
}
INNER_EOF


# -----------------------
# Starship
# -----------------------

STARSHIP_FILE="$HOME/.config/starship.toml"
CURRENT_THEME_NAME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)

if [[ -f "$STARSHIP_FILE" ]]; then
  if [[ "$CURRENT_THEME_NAME" == "black" ]]; then
    sed -i "s/^palette = .*/palette = 'custom'/" "$STARSHIP_FILE"
  else
    sed -i "s/^palette = .*/palette = 'catppuccin_mocha'/" "$STARSHIP_FILE"
  fi
fi



# -----------------------
# Yazi
# -----------------------

YAZI_THEME="$HOME/.config/yazi/theme.toml"
CURRENT_THEME_NAME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)

if [[ "$CURRENT_THEME_NAME" == "black" ]]; then
  printf '[flavor]\ndark = "flexoki-dark"\n' > "$YAZI_THEME"
else
  printf '[flavor]\ndark = "catppuccin-mocha"\n' > "$YAZI_THEME"
fi


# -----------------------
# Neovim
# -----------------------

CURRENT_THEME_NAME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)
if [[ "$CURRENT_THEME_NAME" == "black" ]]; then
  printf 'flexoki-dark\n' > "$HOME/.config/theme/current-nvim-theme"
elif [[ -n "${NVIM_THEME:-}" && "$NVIM_THEME" != "monochrome" ]]; then
  printf '%s\n' "$NVIM_THEME" > "$HOME/.config/theme/current-nvim-theme"
fi
