#!/usr/bin/env bash
# hyprlock helpers.
#   lockinfo.sh        info row: battery (if present), then the current song
#   lockinfo.sh hint   unlock hint, depending on whether PAM uses the fingerprint

if [ "$1" = "hint" ]; then
    if grep -qE '^\s*auth\s.*pam_fprintd' /etc/pam.d/hyprlock 2>/dev/null; then
        echo "󰈷  Fingerprint first, password if it fails"
    else
        echo "󰌾  Type your password to unlock"
    fi
    exit 0
fi

out=""

bat=/sys/class/power_supply/BAT0
if [ -r "$bat/capacity" ]; then
    cap=$(cat $bat/capacity)
    status=$(cat $bat/status 2>/dev/null)
    icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
    if [ "$status" = "Charging" ]; then
        icon=󰂄
    else
        icon=${icons[$((cap / 10))]}
    fi
    out="$icon  $cap%"
fi

song=$(playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null)
if [ -n "$song" ]; then
    [ ${#song} -gt 48 ] && song="${song:0:47}…"
    song=${song//&/&amp;}
    out="${out:+$out   ·   }󰎈  $song"
fi

echo "$out"
