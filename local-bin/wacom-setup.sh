#!/bin/bash
# At login: if the tablet is already connected, map the stylus to the laptop screen.
# Plugging it in later is handled by udev -> wacom.service (~/scripts/wacom_sway.sh),
# which also shows the "plugged" notification.

# Give sway a few seconds to list input devices
for i in $(seq 5); do
    swaymsg -t get_inputs 2>/dev/null | grep -qi wacom && break
    sleep 1
done

# No tablet connected: nothing to do, stay quiet
swaymsg -t get_inputs 2>/dev/null | grep -qi wacom || exit 0

swaymsg input "1386:884:Wacom_Intuos_S_Pen" map_to_output eDP-1 >/dev/null
