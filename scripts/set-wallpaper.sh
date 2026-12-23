#!/bin/bash

WALL="$1"

cp "$WALL" ~/.cache/wallpaper.jpg
pkill swaybg
# Launch via sway so swaybg isn't tied to the calling terminal
# (otherwise restarting foot-server.service kills it).
swaymsg exec "swaybg -i ~/.cache/wallpaper.jpg -m fill" >/dev/null
