#!/bin/bash
# =============================================================================
# window-fits-screen.sh - the smallest size DRAW allows its window is never larger than the screen
#   (2026-12-29: on 2560 x 1440 at scale 3 it was 1548 high: the first resize put the palette strip and
#   the status bar below the screen). Here scale 5 on the tests' 3840 x 2160: 2064 high before, now nine tenths of the screen at most.
# QA-LAUNCH: self
# QA-OS: linux   # (driver_window_resize)
# QA-DISPLAY-SCALE: 2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/display-scale-lib.sh"
info "=== the window fits the screen ==="
draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
read -r SW SH <<< "$(xdotool getdisplaygeometry)"; info "the screen: ${SW}x$SH"
for i in 3 4 5; do ds_palette "display scale up"; ds_settle; done; info "scale 5"
driver_window_resize "$DRAW_WID" $(( SW / 2 )) $(( SH / 2 )); wait_real 1.5 "resized"
read -r _ _ W H _ <<< "$(driver_window_bounds "$DRAW_WID")"
(( W > 0 && W <= SW * 9 / 10 + 5 && H > 0 && H <= SH * 9 / 10 + 5 )) && pass "resized: ${W}x$H, nine tenths of the screen at most" || fail "the window became ${W}x$H on a screen of ${SW}x$SH"
screenshot "window-fits"; assert_no_crash; draw_quit; draw_settle
