#!/bin/bash
options="Google
Brave
Waterfox
Chromium"
[ "$1" = "--list" ] && { echo "$options"; exit; }

# choice=$(echo "$options" | rofi -dmenu -i -p 'launch browser: ' )
choice=${1:-$(echo "$options" | fuzzel -d -i -p 'launch browser: ' )}

case "$choice" in 
   Waterfox)
       choice="waterfox"
   ;;
   Google)
       choice="google-chrome-stable"
   ;;
   Chromium)
       choice="chromium"
   ;;
    Brave) 
        exec brave --password-store=basic
    ;;
esac
"$choice"
