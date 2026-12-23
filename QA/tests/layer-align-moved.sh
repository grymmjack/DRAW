#!/bin/bash
# =============================================================================
# layer-align-moved.sh - QA test: ALIGN LEFT / RIGHT on two selected layers, one of which was moved
# with the Move tool before: it has an apron round it, so its own image is bigger than the canvas
# (gotcha #14) and the two could not be compared - the other layer jumped by the apron's width
# (Rick, 2026-12-23). LAYER_canvas_bounds, GUI/COMMAND.BM 1901-1908.
# QA-OPTIONS: WORKSPACE=default PREVIEW_VISIBLE=0 DOCK_DUMP=QA/.dock-dump.txt GRID_SNAP=FALSE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE VIEWPORT_ZOOM=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== align layers, one of them moved before ==="
LP_HEADER_H=16; LAYER_ENTRY_H=20
row_y() { echo $(( LP_Y + LP_HEADER_H + LAYER_ENTRY_H * ($1 - 1) + LAYER_ENTRY_H / 2 )); }
dash() { drag $(( CANVAS_CX + $1 )) $(( CANVAS_CY + $2 )) $(( CANVAS_CX + $1 + 20 )) $(( CANVAS_CY + $2 )); wait_for 0.3 "a line at $1,$2"; }
look() { park_mouse; snap_region $(( CANVAS_CX + $1 - 5 )) $(( CANVAS_CY + $2 - 4 )) 30 8 "$3"; printf -v "$3" '%s' "$SNAP_RESULT"; }      # the line's place, 5 px round it
beside() { snap_region $(( CANVAS_CX + $1 - 9 )) $(( CANVAS_CY + $2 - 4 )) 7 8 "$3a"; printf -v "${3}a" '%s' "$SNAP_RESULT"; snap_region $(( CANVAS_CX + $1 + 23 )) $(( CANVAS_CY + $2 - 4 )) 7 8 "$3b"; printf -v "${3}b" '%s' "$SNAP_RESULT"; }
cmd() { key question; wait_for 0.5 "Command palette"; type_text "$1"; wait_for 0.3 "Filter"; key Return; wait_for 0.6 "$1"; }
canvas_focus b; key grave; wait_for 0.2 "Pointer hidden"
look -60 30 L0; beside -60 30 LB0; look 40 30 R0; look 40 -30 U0; beside 40 -30 UB0
dash -90 -30
key ctrl+a; wait_for 0.3 "Select all"; key v; wait_for 0.3 "Move tool"
drag $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 30 )); wait_for 0.5 "moved 30 px right"
key b; wait_for 0.3 "Brush (commits)"; key ctrl+d; wait_for 0.2 "Deselect"
key ctrl+shift+n; wait_for 0.5 "layer 2"; dash 40 30
look -60 -30 A0; look 40 30 R1
click $(( LP_X + LP_W / 2 )) $(row_y 1); wait_for 0.3 "layer 2"
raw_key down ctrl; sleep 0.1; click $(( LP_X + LP_W / 2 )) $(row_y 2); sleep 0.1; raw_key up ctrl; wait_for 0.4 "both selected"
cmd "Align Left"; key b; wait_for 0.2 "Brush"
look -60 -30 A1; look -60 30 L1; beside -60 30 LB1; look 40 30 R2
screenshot "layer-align-moved-left"
assert_regions_same "$A0" "$A1" "the leftmost layer stays"
assert_regions_differ "$L0" "$L1" "the other one is under it"
assert_regions_same "$LB0a" "$LB1a" "not a pixel further left"; assert_regions_same "$LB0b" "$LB1b" "nor right"
assert_regions_same "$R0" "$R2" "and gone from where it was"
key ctrl+z; wait_for 0.5 "undo"; look 40 30 R3; assert_regions_same "$R1" "$R3" "Ctrl+Z: back"
cmd "Align Right"; key b; wait_for 0.2 "Brush"
look 40 30 R4; look 40 -30 U1; beside 40 -30 UB1; look -60 -30 A2
screenshot "layer-align-moved-right"
assert_regions_same "$R1" "$R4" "ALIGN RIGHT: the rightmost layer stays"
assert_regions_differ "$U0" "$U1" "the moved one is over it"
assert_regions_same "$UB0a" "$UB1a" "not a pixel further left"; assert_regions_same "$UB0b" "$UB1b" "nor right"
assert_no_crash
