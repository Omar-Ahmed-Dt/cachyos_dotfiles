#!/usr/bin/env bash

options="Sound
Video"
[ "$1" = "--list" ] && { echo "$options"; exit; }

# OPT=$(echo "$options" | rofi -dmenu -i -p "Choose action:")
OPT=${1:-$(echo "$options" | fuzzel -d -i -p "Choose action: ")}

SCRIPTS="$HOME/scripts"

case "$OPT" in
    Sound) "$SCRIPTS/mp3.sh" ;;
    Video) "$SCRIPTS/mp4.sh" ;;
    *) ;;
esac
