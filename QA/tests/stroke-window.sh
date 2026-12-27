#!/bin/bash
# =============================================================================
# stroke-window.sh - QA test: STROKE SELECTION (GUI/CANVAS-WINDOW, CVW_): the stroke shows on the
#   canvas while the window is open and follows COLOR / WHERE / WIDTH; a fourth color box beside
#   FG, BG and ERASE is any color; CANCEL and Esc leave the picture as it was with no undo step;
#   OK is one undo step; RESET.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/canvas-window-lib.sh"
info "=== STROKE SELECTION ==="
key m; wait_for 0.3 "Marquee"
SX=$(( CANVAS_CX - 90 )); SY=$(( CANVAS_CY - 20 ))
drag "$SX" "$SY" $(( SX + 50 )) $(( SY + 40 )); wait_for 0.4 "selected"
sw() { snap_region $(( SX - 20 )) $(( SY - 20 )) 90 80 "$1"; } # (left of the window)
# the selection's marching ants run along its edge: only the band outside them is compared
out() { snap_region $(( SX - 7 )) $(( SY - 4 )) 5 48 "$1"; }
park_mouse; out stroke-0; NONE="$SNAP_RESULT"; fx_doc; H0="$H_CUR $H_CNT"

cw_open "Stroke Selection" STROKE; sleep 0.3
fx_is "$(cw_v COL) $(cw_v WHERE)" "0 0" "opens with FG and OUTSIDE"
W0="$(cw_v WIDTH)"
cw_type N_WIDTH 6; fx_is "$(cw_v WIDTH)" 6 "a width typed"
out stroke-fg; FG="$SNAP_RESULT"; assert_regions_differ "$NONE" "$FG" "the stroke shows on the canvas while the window is open"
sw stroke-window-fg; screenshot "stroke-window"
cw_click WHERE_2; fx_is "$(cw_v WHERE)" 2 "INSIDE"; out stroke-inside; assert_regions_same "$NONE" "$SNAP_RESULT" "INSIDE: nothing outside, the wider stroke before it is gone"
cw_click WHERE_0; cw_click COL_3; fx_is "$(cw_v COL)" 3 "the fourth color box"
cw_box ANY && AX="$BX $BY $BW $BH" || AX=""; [[ -n "$AX" ]] && pass "its color box comes up beside it" || fail "no box for any color"
for i in 1 2 3 4 5 6; do out stroke-any; qa_px_diff_v "$FG" "$SNAP_RESULT" 2; (( _QPD > 0 )) && break; wait_real 0.3; done # (the canvas follows a frame or two later)
assert_regions_differ "$FG" "$SNAP_RESULT" "any color: the stroke has that color"
screenshot "stroke-window-any"
cw_click COL_2; out stroke-erase; assert_regions_same "$NONE" "$SNAP_RESULT" "ERASE: nothing to take away there"
cw_click RESET; fx_is "$(cw_v COL) $(cw_v WHERE) $(cw_v WIDTH)" "0 0 $W0" "RESET: FG, OUTSIDE, the brush's width"
cw_type N_WIDTH 6; cw_close CANCEL
park_mouse; out stroke-cancel; assert_regions_same "$NONE" "$SNAP_RESULT" "CANCEL: the picture as it was"
fx_doc; fx_is "$H_CUR $H_CNT" "$H0" "... no undo step"
cw_open "Stroke Selection" STROKE; cw_type N_WIDTH 6; key Escape; cw_wait 0 && pass "Esc closes it" || fail "Esc: still open"
park_mouse; out stroke-esc; assert_regions_same "$NONE" "$SNAP_RESULT" "Esc is CANCEL"

cw_open "Stroke Selection" STROKE; cw_type N_WIDTH 6; cw_close OK
park_mouse; out stroke-ok; assert_regions_same "$FG" "$SNAP_RESULT" "OK: what it showed"
fx_doc; fx_is "$H_CUR" $(( ${H0% *} + 1 )) "... one undo step"
key ctrl+z; wait_for 0.6 "undo"; park_mouse; out stroke-undo; assert_regions_same "$NONE" "$SNAP_RESULT" "Ctrl+Z takes it back"
assert_no_crash
