#!/bin/sh
# Read terminal buffer (visible or scrollback) from stdin and open it in nvim.
# Foot pipes terminal contents to stdin via pipe-visible / pipe-scrollback actions.
#
# Foot has no overlay of its own, so placement is delegated to the compositor:
# each compositor gets a branch in the `case` below. Anything without a branch
# falls through to a plain new foot window, placed however the compositor likes.

f=$(mktemp --suffix=.txt /tmp/foot-dump.XXXXXX)
cat > "$f"

pager="nvim -u $HOME/.config/foot/scrollback-pager/nvim/init.vim $f -c 'normal! G\$'"

compositor() {
    if   [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then echo hyprland
    elif [ -n "$SWAYSOCK" ];                    then echo sway
    elif [ -n "$NIRI_SOCKET" ];                 then echo niri
    else                                             echo unknown
    fi
}

case "$(compositor)" in
    hyprland)
        # Float the pager exactly over the source (focused) foot window.
        cmd="foot --app-id=foot-scrollback -- $pager"
        geom=$(hyprctl activewindow -j 2>/dev/null |
               jq -r 'select(.at) | "\(.at[0]) \(.at[1]) \(.size[0]) \(.size[1])"')
        if [ -n "$geom" ]; then
            set -- $geom
            hyprctl eval "hl.dispatch(hl.dsp.exec_cmd([[$cmd]], { float = true, move = '$1 $2', size = '$3 $4' }))" >/dev/null
            exit 0
        fi
        ;;
    # sway) ... ;;   # e.g. swaymsg rules for app_id=foot-scrollback
    # niri) ... ;;
esac

# Default: plain new foot window.
exec sh -c "exec foot -- $pager"
