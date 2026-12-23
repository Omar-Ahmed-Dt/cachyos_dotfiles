#!/usr/bin/env bash
# Toggle between the last two focused windows on the current workspace.
#   lastwin.sh daemon   - track focus history (run once at startup)
#   lastwin.sh          - focus the previously focused window on this workspace

dir="${XDG_RUNTIME_DIR:-/tmp}/sway-lastwin"
mkdir -p "$dir"

# Workspace number/name containing the given con_id
ws_of() {
    swaymsg -t get_tree | jq -r --argjson id "$1" '
        .. | objects | select(.type? == "workspace")
        | select([.. | objects | .id?] | index($id)) | .name' | head -n1
}

if [ "$1" = "daemon" ]; then
    # Replace any previous instance (e.g. on sway reload)
    kill "$(cat "$dir/pid" 2>/dev/null)" 2>/dev/null
    exec {sub}< <(exec swaymsg -m -t subscribe '["window"]')
    echo $! > "$dir/pid"
    jq --unbuffered -r <&"$sub" 'select(.change == "focus") | .container.id' |
        while read -r id; do
            ws=$(ws_of "$id")
            [ -n "$ws" ] || continue
            f="$dir/$(printf '%s' "$ws" | tr '/' '_')"
            cur=$(sed -n 1p "$f" 2>/dev/null)
            [ "$id" = "$cur" ] && continue
            printf '%s\n%s\n' "$id" "$cur" > "$f"
        done
    exit
fi

ws=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .name')
prev=$(sed -n 2p "$dir/$(printf '%s' "$ws" | tr '/' '_')" 2>/dev/null)
[ -n "$prev" ] || exit 0
# Only jump if that window still exists on this workspace
[ "$(ws_of "$prev")" = "$ws" ] && swaymsg "[con_id=$prev] focus" >/dev/null
