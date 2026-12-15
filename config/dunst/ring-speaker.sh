#!/usr/bin/env bash
SPEAKER="alsa_output.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__hw_sofhdadsp__sink"
exec 9>/tmp/ring-speaker.lock
flock -n 9 || exit 0
ID=$(pw-cli info "$SPEAKER" | awk '/^[[:space:]]*id:/ {print $2; exit}')
[ -n "$ID" ] || exit 0
OLD=$(wpctl get-volume "$ID" | awk '{print $2}')
trap 'wpctl set-volume "$ID" "$OLD"' EXIT
wpctl set-volume "$ID" 1.0
for _ in 1 2 3 4; do
    pw-play --target "$SPEAKER" /usr/share/sounds/freedesktop/stereo/phone-incoming-call.oga
done
