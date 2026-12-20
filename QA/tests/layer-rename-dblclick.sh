#!/bin/bash
# =============================================================================
# layer-rename-dblclick.sh — QA test: a double-click on a layer row renames it;
# a quick click on one row and then ANOTHER does not.
#
# Guards the row handler's double-click (GUI/LAYERS.BM LAYER_PANEL_handle_click%:
# TIMER - MOUSE.B1_CLICK_TIME < 0.3), whose click time is shared - a quick click
# on a second row must select it, not rename it.
# =============================================================================

info "=== Layer rename by double-click ==="
canvas_focus b
wait_for 0.3 "Brush tool ready"
key grave
wait_for 0.1 "Pointer arrow hidden"

LP_HEADER_H=16
LAYER_ENTRY_H=20
LAYER_MID_X=$(( LP_X + LP_W / 2 ))
row_y() { echo $(( LP_Y + LP_HEADER_H + $1 * LAYER_ENTRY_H + LAYER_ENTRY_H / 2 )); }

# Three layers: row 0 = Layer 3, row 1 = Layer 2, row 2 = Background
key ctrl+shift+n
wait_for 0.3 "Layer 2 created"
key ctrl+shift+n
wait_for 0.3 "Layer 3 created"
assert_no_crash

# Where the rename box appears: the middle of the window, over the canvas
DLG_X=$(( CANVAS_CX - 150 )); DLG_Y=$(( CANVAS_CY - 60 ))

park_mouse
snap_region $DLG_X $DLG_Y 300 120 "rn-none"
NONE="$SNAP_RESULT"

# -- 1: two quick clicks on DIFFERENT rows: selects, no rename box --
click $LAYER_MID_X "$(row_y 0)"
qa_frames 3 20   # a few frames: well inside the 0.3 s double-click window
click $LAYER_MID_X "$(row_y 1)"
wait_for 0.5 "Clicked Layer 3 then Layer 2"
assert_no_crash
park_mouse
snap_region $DLG_X $DLG_Y 300 120 "rn-two-rows"
assert_regions_same "$NONE" "$SNAP_RESULT" "a click on one row then another does not open RENAME"
snap_region $LP_X $LP_Y $LP_W 80 "rn-panel-two-rows"
TWO_ROWS="$SNAP_RESULT"

# The keys still reach DRAW: Ctrl+Shift+N makes a 4th layer (no box ate it)
key ctrl+shift+n
wait_for 0.3 "Layer 4 created"
park_mouse
snap_region $LP_X $LP_Y $LP_W 80 "rn-panel-new"
assert_regions_differ "$TWO_ROWS" "$SNAP_RESULT" "a key after the two clicks still works (new layer)"

# -- 2: a double-click on ONE row opens RENAME --
wake_draw
double_click $LAYER_MID_X "$(row_y 1)"
wait_for 0.5 "Double-clicked a layer row"
assert_no_crash
park_mouse
snap_region $DLG_X $DLG_Y 300 120 "rn-dbl"
assert_regions_differ "$NONE" "$SNAP_RESULT" "a double-click on a layer row opens RENAME"

key Escape
wait_for 0.3 "Rename cancelled"
park_mouse
snap_region $DLG_X $DLG_Y 300 120 "rn-closed"
assert_regions_same "$NONE" "$SNAP_RESULT" "Escape closes RENAME"
assert_no_crash
