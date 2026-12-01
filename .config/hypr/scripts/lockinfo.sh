#!/usr/bin/env bash
# Info row for hyprlock: battery, then the current song if one is playing.

bat=/sys/class/power_supply/BAT0
cap=$(cat $bat/capacity 2>/dev/null)
status=$(cat $bat/status 2>/dev/null)

icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
if [ "$status" = "Charging" ]; then
    icon=󰂄
else
    icon=${icons[$((cap / 10))]}
fi
out="$icon  $cap%"

song=$(playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null)
if [ -n "$song" ]; then
    [ ${#song} -gt 48 ] && song="${song:0:47}…"
    song=${song//&/&amp;}
    out="$out   ·   󰎈  $song"
fi

echo "$out"
