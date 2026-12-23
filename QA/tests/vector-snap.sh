#!/bin/bash
# =============================================================================
# vector-snap.sh - QA test: what a drag on a vector layer snaps to (TOOLS/VECTOR-ARROW VECA_guides)
#   1. Smart Guides: an object lines up with another one, a node with an object's edge
#   2. the grid: a node, an object's corner
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SMART_GUIDES_ENABLED=TRUE SMART_GUIDES_SNAP=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: guides and grid ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="20" fill="#ff0000"/>
<rect id="r2" x="100" y="90" width="50" height="20" fill="#00ff00"/>
</svg>
S
box() { vx_obj $1 | awk '{print $5, $6, $7, $8}'; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k v; at 40 50; A=$AX; B=$AY; at 118 53; mouse_down $A $B; sleep 0.1; hover $(( (A + AX) / 2 )) $B; sleep 0.1; hover $AX $AY; sleep 0.3
screenshot "vector-snap-object"; mouse_up; wait_for 0.5 "dropped"; vx_settle
w "$(box 1)" "100 43 140 63" "3 px from the other one's left edge: lined up with it"; undo
k a; c 40 50; c 60 40; m 60 40 97 63; w "$(nodes 1)" "20,40 100,60 60,60 20,60" "a node: under the edge of the other, level with its neighbours"; undo
key semicolon; wait_for 0.5 "grid snap"; m 60 40 73 119; w "$(nodes 1)" "20,40 72,120 60,60 20,60" "the grid (8 x 8): a node"; undo
k v; c 10 150; m 40 50 118 131; w "$(box 1)" "96 120 136 140" "the grid: an object's corner"
assert_no_crash
vx_done
