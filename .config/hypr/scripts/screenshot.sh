#!/usr/bin/env bash
# Screenshot to ~/Pictures/Screenshots and the clipboard.
# Usage: screenshot.sh [area|full|window]

dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/SC-$(date +%Y%m%d-%H%M%S).png"

case "$1" in
full)
    grim "$file"
    ;;
window)
    geo=$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
    grim -g "$geo" "$file"
    ;;
*)
    geo=$(slurp) || exit 0
    grim -g "$geo" "$file"
    ;;
esac

wl-copy --type image/png < "$file"
notify-send -a "Screenshot" -i "$file" "Screenshot saved" "Copied to clipboard · $(basename "$file")"
