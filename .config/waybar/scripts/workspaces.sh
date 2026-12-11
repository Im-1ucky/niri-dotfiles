#!/bin/bash

roman() {
  case "$1" in
  1) echo "I" ;; 2) echo "II" ;; 3) echo "III" ;; 4) echo "IV" ;; 5) echo "V" ;;
  6) echo "VI" ;; 7) echo "VII" ;; 8) echo "VIII" ;; 9) echo "IX" ;; 10) echo "X" ;;
  *) echo "$1" ;;
  esac
}

render() {
  unset ACCENT ACCENT_FG
  [[ -f "$HOME/.config/theme/colors.sh" ]] && source "$HOME/.config/theme/colors.sh"

  CURRENT_THEME=$(cat "$HOME/.config/theme/current-theme" 2>/dev/null)
  if [[ "$CURRENT_THEME" == "black" ]]; then
    BG="${ACCENT:-#d6dadb}"
    FG="${ACCENT_FG:-#09090b}"
  else
    BG="${ACCENT:-$PRIMARY}"
    FG="${ACCENT_FG:-#f4f4f5}"
  fi

  niri msg -j workspaces 2>/dev/null | jq -r '
    sort_by(.idx) as $ws |
    ($ws | map(.idx) | max // 1) as $last |
    ($ws | map(select(.is_focused)) | .[0].idx // 1) as $cur |
    (if $last < 3 then [1, 2, 3] else [] end) + [1, ($cur - 1), $cur, ($cur + 1), $last]
    | map(select(. >= 1 and . <= (if $last < 3 then 3 else $last end)))
    | unique
    | .[] as $idx
    | ($ws | map(select(.idx == $idx)) | .[0]) as $w
    | "\($idx)|\($w.is_focused // false)|\((($w.active_window_id // null) != null))"
  ' | {
    out=""
    while IFS='|' read -r idx focused occupied; do
      label=$(roman "$idx")
      if [ "$focused" = "true" ]; then
        out+="<span background='${BG}' color='${FG}'><b> $label </b></span>"
      elif [ "$occupied" = "true" ]; then
        out+="<span color='#f4f4f5'> $label </span>"
      else
        out+="<span color='#71717a'> $label </span>"
      fi
    done
    printf '{"text":"%s"}\n' "$out"
  }
}

render
niri msg -j event-stream 2>/dev/null | grep --line-buffered -E "WorkspaceActivated|WorkspacesChanged|WindowOpenedOrChanged|WindowClosed" | while read -r _; do
  render
done
