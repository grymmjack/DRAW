#!/bin/bash
# =============================================================================
# display-scale-keeps-window.sh - a display scale change fills the window it finds (Rick 2026-12-27:
# "black bars are appearing when i change my display scaling ... while the window is maximized the
# bars remain")
#   the window made big (as MAXIMIZE does), then DISPLAY SCALE UP, DOWN, DOWN, UP: the window keeps its
#   size, and the viewport times the scale is that size, to within a scale's rounding: no bars
# Dump: SCR w h (the viewport)
# QA-LAUNCH: self
# QA-OS: linux   # (driver_window_resize)
# QA-DISPLAY-SCALE: 2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/display-scale-lib.sh"
info "=== display scale: the window keeps its size, no black bars ==="
draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
xwin() { read -r _ _ XW XH _ <<< "$(driver_window_bounds "$DRAW_WID")"; XW=${XW:-0}; XH=${XH:-0}; }
fills() { # SCALE WHAT
    local w h i ok=0
    for i in $(seq 1 24); do
        ds_settle; xwin; read -r w h <<< "$(awk '/^SCR /{print $2" "$3; exit}' "$DS_DUMP")"
        (( XW - w * $1 >= 0 && XW - w * $1 < 4 * $1 && XH - h * $1 >= 0 && XH - h * $1 < 4 * $1 )) && { ok=1; break; }
    done
    (( ok )) && pass "$2: ${w}x$h at $1 fills the window (${XW}x$XH)" || { fail "$2: ${w}x$h at $1 in a window of ${XW}x$XH"; screenshot "scale-bars"; }
}
same() { xwin; (( BW - XW >= 0 && BW - XW < 8 && BH - XH >= 0 && BH - XH < 8 )) # (whole pixels of the scale)
   (( $? == 0 )) && pass "$1: the window keeps its size" || fail "$1: the window went from ${BW}x$BH to ${XW}x$XH"; }
fills 2 "as it starts"
driver_window_resize "$DRAW_WID" 3400 1900; fills 2 "the window made big"; BW=$XW; BH=$XH
(( BW > 3000 )) || fail "the window did not grow: ${BW}x$BH"
ds_palette "display scale up"; fills 3 "scale up"; same "scale up"; screenshot "scale-3"
ds_palette "display scale down"; fills 2 "scale down"; same "scale down"
ds_palette "display scale down"; fills 1 "down again"; same "down again"; screenshot "scale-1"
ds_palette "display scale up"; fills 2 "and up"; same "and up"
assert_no_crash; draw_quit; draw_settle
