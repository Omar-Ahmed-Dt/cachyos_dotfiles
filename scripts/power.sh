#!/usr/bin/env bash

OPTIONS="lock\nsuspend\nexit\nreboot\nshutdown"

SESSION_DIR="$HOME/.config/tileroot"
SESSION_FILE="$SESSION_DIR/session.json"

save_session() {
    mkdir -p "$SESSION_DIR" || return 1

    if tileroot dump -o "$SESSION_FILE.tmp" &&
        mv "$SESSION_FILE.tmp" "$SESSION_FILE"; then
        return 0
    else
        notify-send "Tileroot" "Failed to save session"
        return 1
    fi
}

menu() {
    echo -e "$OPTIONS" | fuzzel -d -i -p "Choose action: "
}

confirm() {
    printf "Yes" | fuzzel -d -i -p "Really $1? "
}

OPT="$(menu)"

case "$OPT" in
    lock)
        [ "$(confirm lock)" = "Yes" ] && swaylock -f
        ;;
    exit)
        [ "$(confirm exit)" = "Yes" ] &&
            save_session && swaymsg exit
        ;;
    suspend)
        if [ "$(confirm suspend)" = "Yes" ]; then
            swaylock -f && systemctl suspend
        fi
        ;;
    reboot)
        [ "$(confirm reboot)" = "Yes" ] &&
            save_session && systemctl reboot
        ;;
    shutdown)
        [ "$(confirm shutdown)" = "Yes" ] &&
            save_session && systemctl poweroff
        ;;
    *)
        exit 0
        ;;
esac

