#!/usr/bin/env bash
# Waybar module: red dot + elapsed time while a recorder is running.
#   rec-status.sh        - print status JSON (used by waybar)
#   rec-status.sh stop   - stop any running recording cleanly

recorders="wf-recorder|wl-screenrec|pw-record"

if [ "$1" = "stop" ]; then
    # SIGINT lets the recorder finalize the file (same as Ctrl+C)
    pkill -INT -x "$recorders"
    exit
fi

pid=$(pgrep -x "$recorders" | head -n1)
if [ -z "$pid" ]; then
    echo '{"text": ""}'
    exit
fi

name=$(ps -o comm= -p "$pid")
secs=$(ps -o etimes= -p "$pid" | tr -d ' ')
printf -v elapsed '%02d:%02d' $((secs / 60)) $((secs % 60))
[ "$name" = "pw-record" ] && kind="audio" || kind="screen"

printf '{"text": "<span color=\\"#e67e80\\">●</span> REC %s", "tooltip": "Recording %s (%s)\\nClick to stop", "class": "recording"}\n' \
    "$elapsed" "$kind" "$name"
