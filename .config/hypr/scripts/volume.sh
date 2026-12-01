#!/usr/bin/env bash
# Change volume/mute with wpctl and show an avizo OSD.
# Usage: volume.sh up|down|mute|mic-mute

case "$1" in
up)       wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
down)     wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
mute)     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
mic-mute) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
esac

if [ "$1" = "mic-mute" ]; then
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
        avizo-client --image-resource=mic_muted_dark --progress=0
    else
        avizo-client --image-resource=mic_unmuted_dark --progress=1
    fi
    exit 0
fi

read -r _ vol muted < <(wpctl get-volume @DEFAULT_AUDIO_SINK@)
if [ -n "$muted" ] || awk "BEGIN{exit !($vol == 0)}"; then
    icon=volume_muted_dark; vol=0
elif awk "BEGIN{exit !($vol < 0.34)}"; then
    icon=volume_low_dark
elif awk "BEGIN{exit !($vol < 0.67)}"; then
    icon=volume_medium_dark
else
    icon=volume_high_dark
fi

avizo-client --image-resource=$icon --progress="$vol"
