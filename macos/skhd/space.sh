#!/bin/sh
# Desktop switching for yabai on macOS 27 with SIP on.
# `yabai -m space --focus` does nothing there, so InstantSpaceSwitcher's CLI does the switch
# (it fakes a very fast trackpad swipe). yabai still moves windows between desktops.
#
#   space.sh focus <space>   switch to a desktop (1..9, recent, prev, next: any yabai SPACE_SEL)
#   space.sh throw <space>   send the focused window to that desktop and follow it
#
# yabai numbers desktops across all displays; ISS numbers them per display (the one under the
# mouse). This converts between the two and moves the mouse to the right display first.

YABAI=/opt/homebrew/bin/yabai
JQ=/opt/homebrew/bin/jq
ISS=${ISS:-/Applications/InstantSpaceSwitcher.app/Contents/MacOS/ISSCli}

focus() {
    target=$($YABAI -m query --spaces --space "$1" 2>/dev/null | $JQ '.index')
    [ -n "$target" ] || return 1

    # "<display> <position of the target among that display's desktops>"
    set -- $($YABAI -m query --spaces | $JQ -r --argjson i "$target" '
        (.[] | select(.index == $i).display) as $d
        | "\($d) \([.[] | select(.display == $d) | .index] | sort | index($i) + 1)"')
    display=$1 position=$2

    if [ "$($YABAI -m query --displays --display mouse | $JQ '.index')" != "$display" ]; then
        mff=$($YABAI -m config mouse_follows_focus)
        $YABAI -m config mouse_follows_focus on
        $YABAI -m display --focus "$display"
        $YABAI -m config mouse_follows_focus "$mff"
    fi

    "$ISS" index "$position"
}

case "$1" in
    focus)
        focus "$2"
        ;;
    throw)
        window=$($YABAI -m query --windows --window | $JQ '.id')
        [ -n "$window" ] || exit 1
        $YABAI -m window --space "$2" || exit 1
        focus "$2" && $YABAI -m window --focus "$window"
        ;;
    *)
        echo "usage: $0 focus|throw <space>" >&2
        exit 2
        ;;
esac
