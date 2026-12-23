#!/usr/bin/env bash

ScriptPath="$HOME/scripts"
NotesFile="$HOME/Documents/notes/dmnote.txt"

# Scripts with sub-options; each prints them with --list
declare -A SubMenus=(
    ["WebSearch"]="websearch.sh"
    ["Browser"]="browser.sh"
    ["YoutubeDL"]="yt.sh"
)

# "Menu > Sub" entries make sub-options searchable from the top menu
menu() {
    printf '%s\n' "Notes > Copy" "Notes > Edit" "Kill" "PDF Files" "ScanUS"
    for name in "${!SubMenus[@]}"; do
        "$ScriptPath/${SubMenus[$name]}" --list | sed "s/^/$name > /"
    done
}

items=$(menu)
choice=$(echo "$items" | fuzzel -d -i -l "$(echo "$items" | wc -l)" -p "Run: ") || exit 0

sub=""
if [[ "$choice" == *" > "* ]]; then
    sub=${choice#* > }
    choice=${choice%% > *}
fi

case "$choice" in
    "Notes")
        action=${sub:-$(printf '%s\n' "Copy" "Edit" |
            fuzzel -d -i -p "Notes: ")} || exit 0

        case "$action" in
            "Copy")
                note=$(fuzzel --dmenu < "$NotesFile") || exit 0
                printf '%s' "$note" | wl-copy
                ;;
            "Edit")
                alacritty -e nvim "$NotesFile"
                ;;
        esac
        ;;
    "PDF Files")
        "$ScriptPath/pdf.sh"
        ;;
    "Kill")
        "$ScriptPath/kill.sh"
        ;;
    "WebSearch")
        "$ScriptPath/websearch.sh" "$sub"
        ;;
    "Browser")
        "$ScriptPath/browser.sh" "$sub"
        ;;
    "YoutubeDL")
        "$ScriptPath/yt.sh" "$sub"
        ;;
    "ScanUS")
        "$ScriptPath/ocr_us.sh"
        ;;
esac
