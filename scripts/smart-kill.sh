#!/usr/bin/env bash
# Close the focused window; ask for confirmation first for some apps.

confirm_apps="waterfox md.obsidian.Obsidian"

app=$(swaymsg -t get_tree | jq -r '.. | objects | select(.focused?) | .app_id // .window_properties.class // empty')

if printf '%s\n' $confirm_apps | grep -qxF "$app"; then
    answer=$(printf 'No\nYes\n' | fuzzel --dmenu --lines 2 --width 20 --placeholder "Close ${app##*.}?")
    [ "$answer" = "Yes" ] || exit 0
fi

swaymsg kill >/dev/null
