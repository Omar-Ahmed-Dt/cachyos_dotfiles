#!/usr/bin/env python3
"""Listen to Wacom pad buttons and trigger keybindings via wtype."""
import subprocess
import sys
import time
from evdev import InputDevice, ecodes, list_devices

BINDINGS = {
    ecodes.BTN_0: ["wtype", "-M", "ctrl", "z", "-m", "ctrl"],      # Undo
    ecodes.BTN_1: ["wtype", "-M", "ctrl", "1", "-m", "ctrl"],      # Ctrl+1
    ecodes.BTN_2: ["wtype", "-M", "ctrl", "4", "-m", "ctrl"],      # Ctrl+4
    ecodes.BTN_3: ["wtype", "-M", "ctrl", "5", "-m", "ctrl"],      # Ctrl+5
}

def find_pad():
    for path in list_devices():
        try:
            dev = InputDevice(path)
            if "pad" in dev.name.lower() and "wacom" in dev.name.lower():
                return dev
        except Exception:
            pass
    return None

# Loop forever: wait for tablet, listen for events, re-wait on disconnect.
# This way the daemon never exits and systemd doesn't need to keep restarting it.
while True:
    pad = find_pad()
    if not pad:
        time.sleep(2)
        continue

    print(f"Listening on {pad.name} ({pad.path})", flush=True)
    try:
        for event in pad.read_loop():
            if event.type == ecodes.EV_KEY and event.value == 1:  # key press only
                cmd = BINDINGS.get(event.code)
                if cmd:
                    subprocess.run(cmd)
    except OSError:
        # Tablet unplugged — go back to polling
        print("Wacom pad disconnected, waiting for reconnect...", flush=True)
