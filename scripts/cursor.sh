#!/usr/bin/env bash
# Change the cursor theme/size everywhere: sway, GTK 3/4, gsettings and the
# ~/.icons/default fallback (the file nwg-look writes).
#   cursor.sh                    show the current cursor and the installed themes
#   cursor.sh Qogir-Light        switch theme, keep the current size
#   cursor.sh Qogir-Light 24     switch theme and size
set -euo pipefail

SWAY="$HOME/.config/sway/config"
GTK=("$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini")
FALLBACK="$HOME/.icons/default/index.theme"

themes() {
    for d in "$HOME/.icons" "$HOME/.local/share/icons" /usr/share/icons; do
        for t in "$d"/*/cursors; do [ -d "$t" ] && basename "$(dirname "$t")"; done
    done | sort -u
}

read -r _ _ _ cur_theme cur_size < <(grep -m1 '^seat \* xcursor_theme' "$SWAY")

if [ $# -eq 0 ]; then
    echo "current: $cur_theme $cur_size"
    echo "available:"
    themes | sed 's/^/  /'
    exit 0
fi

theme=$1
size=${2:-$cur_size}
themes | grep -qxF "$theme" || { echo "no cursor theme '$theme' (run without arguments to list them)" >&2; exit 1; }
[[ $size =~ ^[0-9]+$ ]] || { echo "size must be a number" >&2; exit 1; }

sed -i "s/^seat \* xcursor_theme .*/seat * xcursor_theme $theme $size/" "$SWAY"
for f in "${GTK[@]}"; do
    [ -f "$f" ] && sed -i "s/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=$theme/; s/^gtk-cursor-theme-size=.*/gtk-cursor-theme-size=$size/" "$f"
done
[ -f "$FALLBACK" ] && sed -i "s/^Inherits=.*/Inherits=$theme/" "$FALLBACK"
gsettings set org.gnome.desktop.interface cursor-theme "$theme"
gsettings set org.gnome.desktop.interface cursor-size "$size"

# Apply to the running session without reloading all of sway
swaymsg "seat * xcursor_theme $theme $size" >/dev/null || true
echo "cursor: $cur_theme $cur_size -> $theme $size (restart open apps to update them)"
