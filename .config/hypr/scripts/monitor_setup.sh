#!/bin/bash
#
# monitor_setup.sh
#
# One-shot startup helper. Delegates orientation handling to set_orientations.sh
# (kanshi also runs it after each hotplug). This script's remaining
# job is to wait for the first window to open before touching the layout
# (the master layout needs a window to receive layoutmsg dispatches).
# Monitor scale/position/rotation live in ~/.config/kanshi/config.

LOG="/tmp/monitor_setup.log"
echo "=== monitor_setup.sh ===" > "$LOG"

# Wait for socket, then for first window-open event.
SOCKET=""
while [ -z "$SOCKET" ]; do
    SOCKET=$(find "$XDG_RUNTIME_DIR/hypr" -name ".socket2.sock" | sort -t_ -k2 -n | tail -1)
    sleep 0.2
done
echo "Using socket: $SOCKET" >> "$LOG"

while read -r line; do
    if echo "$line" | grep -q "^openwindow"; then
        echo "Got openwindow → set_orientations.sh" >> "$LOG"
        ~/.config/hypr/scripts/set_orientations.sh >> "$LOG" 2>&1
        break
    fi
done < <(socat -u "UNIX-CONNECT:$SOCKET" -) &
