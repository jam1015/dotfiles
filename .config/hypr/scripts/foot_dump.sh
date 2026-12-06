#!/bin/sh
# Ctrl+Shift+H: dump foot's scrollback into nvim; inside full-screen apps
# (alternate screen, no scrollback) fall back to the visible screen.
# Foot binds: Ctrl+Shift+Alt+F11 = pipe-scrollback, F12 = pipe-visible.
# Non-foot windows get Ctrl+Shift+H passed through untouched.

win=$(hyprctl activewindow -j)
addr=$(printf '%s' "$win" | jq -r '.address')
class=$(printf '%s' "$win" | jq -r '.class')

send() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"$1\", key = \"$2\", window = \"address:$addr\" })" >/dev/null; }

if [ "$class" != foot ]; then
    send "CTRL SHIFT" H
    exit 0
fi

marker="${XDG_RUNTIME_DIR:-/tmp}/foot-dump.fired"
rm -f "$marker"
send "CTRL SHIFT ALT" F11
for _ in 1 2 3 4 5 6 7 8 9 10; do
    sleep 0.03
    [ -e "$marker" ] && exit 0
done
send "CTRL SHIFT ALT" F12
