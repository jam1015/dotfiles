#!/bin/sh
# Read terminal buffer (visible or scrollback) from stdin and open in nvim.
# Foot pipes terminal contents to stdin via pipe-visible / pipe-scrollback actions.
f=$(mktemp --suffix=.txt /tmp/foot-dump.XXXXXX)
cat > "$f"
exec foot -- nvim -u ~/.config/foot/scrollback-pager/nvim/init.vim "$f" -c 'normal! G$'

# --- Disabled: open nvim floating exactly overtop the source window (Hyprland-only).
# Foot has no overlay, so this asks Hyprland for the focused window's geometry
# and launches the new foot window floating at the same position/size.
#
# cmd="foot --app-id=foot-scrollback -- nvim -u $HOME/.config/foot/scrollback-pager/nvim/init.vim $f -c 'normal! G\$'"
#
# # Geometry of the focused (source) window; fall back to a plain tiled window.
# geom=$(hyprctl activewindow -j 2>/dev/null | jq -r 'select(.at) | "\(.at[0]) \(.at[1]) \(.size[0]) \(.size[1])"')
# if [ -z "$geom" ]; then
#     exec sh -c "$cmd"
# fi
# set -- $geom
#
# hyprctl eval "hl.dispatch(hl.dsp.exec_cmd([[$cmd]], { float = true, move = '$1 $2', size = '$3 $4' }))" >/dev/null
