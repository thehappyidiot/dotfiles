#!/bin/bash
# Force the internal sound card onto whichever profile actually matches
# reality (Speaker unless real headphones are plugged in), instead of
# whatever profile alsa-card-profile happens to default to on card init.
#
# Fixes: laptop speaker output disappearing from the audio panel after
# reboot / login / connecting an external monitor over HDMI/DP.
set -uo pipefail

CARD_NAME="alsa_card.pci-0000_00_1f.3-platform-skl_hda_dsp_generic"
SPEAKER_PROFILE="HiFi (HDMI1, HDMI2, HDMI3, Mic1, Mic2, Speaker)"
HEADPHONE_PROFILE="HiFi (HDMI1, HDMI2, HDMI3, Headphones, Mic1, Mic2)"

# Wait for the card to show up in PipeWire (systemd may race pipewire startup)
for _ in $(seq 1 30); do
    pactl list cards short 2>/dev/null | grep -q "$CARD_NAME" && break
    sleep 0.5
done

# Find the ALSA hw index for this card (usually 0, but don't assume)
ALSA_IDX=$(awk '/sof-hda-dsp/{print $1; exit}' /proc/asound/cards)

profile="$SPEAKER_PROFILE"
if [[ -n "${ALSA_IDX:-}" ]]; then
    jack=$(amixer -c "$ALSA_IDX" cget "iface=CARD,name=Headphone Jack" 2>/dev/null | grep -o 'values=on')
    [[ "$jack" == "values=on" ]] && profile="$HEADPHONE_PROFILE"
fi

pactl set-card-profile "$CARD_NAME" "$profile"
