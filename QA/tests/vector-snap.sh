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
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k v; at 40 50; A=$AX; B=$AY; at 118 53; mouse_down $A $B; sleep 0.1; hover $(( (A + AX) / 2 )) $B; sleep 0.1; hover $AX $AY; sleep 0.3
screenshot "vector-snap-object"; mouse_up; wait_for 0.5 "dropped"; vx_settle
w "$(box 1)" "100 43 140 63" "3 px from the other one's left edge: lined up with it"; undo
k a; c 40 50; c 60 40; m 60 40 97 63; w "$(nodes 1)" "20,40 100,60 60,60 20,60" "a node: under the edge of the other, level with its neighbours"; undo
key semicolon; wait_for 0.5 "grid snap"; m 60 40 73 119; w "$(nodes 1)" "20,40 72,120 60,60 20,60" "the grid (8 x 8): a node"; undo
k v; c 10 150; m 40 50 118 131; w "$(box 1)" "96 120 136 140" "the grid: an object's corner"
info "--- SNAP SELECTION TO PIXELS: what lies beside the grid already"
cat > "$VX/b.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<path id="p1" d="M20.3 40.8L60.2 41.1L60.7 80.4L19.6 79.7Z" fill="#ff0000"/>
<rect id="r2" x="100.3" y="90.6" width="50.4" height="20.2" fill="none" stroke="#00ff00"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/b.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k a; c 40 60; for i in 1 2 3; do c 60.2 41.1; [[ "$(nsel)" == 1.2 ]] && break; [[ $i == 3 ]] || warn "the node was not chosen, clicked again"; done
w "$(nsel)" "1.2" "a node chosen"; W0="$(nodes 1)"; vx_cmd "snap selection"; vx_settle
W1="$(nodes 1)"; w "$W1" "20.3,40.8 60,41 60.7,80.4 19.6,79.7" "one node: only it, to the pixel's corner (no stroke)"
undo; w "$(nodes 1)" "$W0" "one undo step"
k v; c 40 60; vx_cmd "snap selection"; vx_settle; k a; w "$(nodes 1)" "20,41 60,41 61,80 20,80" "Move tool: every node of the object"
k v; c 125 90.6; vx_cmd "snap selection"; vx_settle; w "$(box 2)" "100.5 90.5 150.5 110.5" "a rectangle with a stroke: pixel middles, still a rectangle"
vx_cmd "snap selection"; vx_settle; undo; w "$(box 2)" "100.3 90.6 150.7 110.8" "again changes nothing: one undo is back at the start"
assert_no_crash
vx_done
