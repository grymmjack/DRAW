#!/bin/bash
# =============================================================================
# snap-objects.sh - QA test: SNAP TO OBJECTS (TOOLS/SNAP)
#   1. the pointer finds a corner, a node, an edge, a middle; not out of reach, not with Ctrl+Shift,
#      not with ALL SNAPPING off
#   2. a selecting box starts and ends on them; let go beside the mark it does not
#   3. a vector object let go on another's corner lands there, moved on it does not; Ctrl+Shift; one undo;
#      a node; a corner of the box round an object
#   4. the box round what is drawn on a pixel layer; that layer moved onto an object, transformed
# Dump: SNAP all grid guides smart slices chars objects angles pixels reach, SNAPN n, SNAPHIT x y what
# QA-TIMEOUT: 240
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SNAP_OBJECTS=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== snap to objects ==="
hit() { sed -n 's/^SNAPHIT //p' "$VX_DUMP"; }
at() { { vn_at $1 $2; hover $AX $AY; wait_for 0.2 "over it"; hover $((AX + 1)) $AY; wait_for 0.2 "over it"; } >&2; hit; } # X Y: what is in reach there
sl() { grep '^SLICEB 1 ' "$VX_DUMP" | cut -d' ' -f3-6; }
do_() { vx_cmd "$1"; vx_settle; }
slice() { k m; m $1 $2 $3 $4; do_ "Slice from Selection"; w "$(sl)" "$5" "$6"; do_ "Delete All Slices"; k ctrl+d; } # a selecting box as x y w h
box() { vx_obj $1 | cut -d' ' -f5-8; }
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="40" fill="#ff0000"/>
<rect id="r2" x="200" y="120" width="40" height="30" fill="#00ff00"/>
<path id="p1" d="M120 20L180 20L180 60" fill="none" stroke="#0000ff"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle

info "--- 1: what is in reach ---"
k m
w "$(at 61 41)" "60 40 NODE" "a rect's corner"; screenshot "snap-objects-mark"
w "$(at 119 21)" "120 20 NODE" "a path's node"
w "$(at 41 61)" "40 60 CENTER" "a middle"
w "$(at 61 52 | cut -d' ' -f1,3)" "60 EDGE" "an edge"
w "$(at 100 100)" "" "nothing there"
vn_at 61 41; raw_key down ctrl; raw_key down shift; hover $AX $AY; wait_for 0.3 "ctrl+shift"; hover $((AX + 1)) $AY; wait_for 0.3 "ctrl+shift"; w "$(hit)" "" "Ctrl+Shift: nothing"; raw_key up shift; raw_key up ctrl; vx_settle
do_ "All Snapping"; w "$(at 61 41)" "" "ALL SNAPPING off: nothing"; do_ "All Snapping"
do_ "Snap to Objects"; w "$(at 61 41)" "" "SNAP TO OBJECTS off: nothing"; do_ "Snap to Objects"

info "--- 2: drawing ---"
slice 61.5 81.5 118.5 118.5 "60 80 59 39" "a selecting box starts on a corner"
slice 100.5 100.5 198.5 118.5 "100 100 100 20" "it ends on one"
slice 100.5 100.5 170.5 110.5 "100 100 71 11" "let go where nothing is: as drawn"

info "--- 3: objects ---"
A=$(box 2); k v; c 226 141; m 226 141 87 42; info "r2: $A -> $(box 2)"; w "$(box 2)" "60 21 100 51" "let go beside r1: its left side on r1's corner"; screenshot "snap-objects-moved"
undo; w "$(box 2)" "$A" "one Ctrl+Z"
m 226 141 156 166; w "$(box 2)" "130 145 170 175" "let go where nothing is: as dragged"; undo
c 226 141; mouse_down $AX $AY; vn_at 87 98; hover $AX $AY; wait_for 0.3 "on it"; w "$(hit | cut -d' ' -f3 | grep -c .)" 1 "the mark in the drag"; vn_at 156 166; hover $AX $AY; wait_for 0.3 "past it"; w "$(hit)" "" "moved on: no mark"; mouse_up; wait_for 0.5 "let go"; vx_settle; w "$(box 2)" "130 145 170 175" "and it did not hold"; undo
k a; c 180 60; m 180 60 198 118; w "$(vx_obj 3 | grep -c '200')" 1 "a node on another's corner"; info "p1: $(vx_obj 3)"; undo
k v; c 30 50; hd() { grep -m1 '^VECB ' "$VX_DUMP"; }; vn_at 64 84; A=$AX; B=$AY; vn_at 202 122; drag $A $B $AX $AY; wait_for 0.6 "scaled"; vx_settle; w "$(box 1)" "20 40 200 120" "a corner of its box dragged onto r2's corner"; undo

info "--- 4: pixel layers ---"
magick -size 320x200 xc:none -fill '#C86432' -draw 'rectangle 100,100 129,119' "$VX/p.png"
k m; w "$(at 45 25)" "" "15 pixels off: out of reach"
vx_relaunch "$VX/p.png" --option SNAP_REACH=20; k m; w "$(at 86 99)" "100 100 CORNER" "SNAP_REACH 20: 15 pixels off"
w "$(at 99 99)" "100 100 CORNER" "what is drawn: its corner"; w "$(at 131 121)" "130 120 CORNER" "the last one"; w "$(at 116 111)" "115 110 CENTER" "its middle"
w "$(at 110 98 | cut -d' ' -f2,3)" "100 SIDE" "a side of it"
vx_cmd "Duplicate Layer"; vx_settle; k v; m 105 105 138 127; k m; w "$(at 161 141)" "160 140 CORNER" "a layer moved: its corner on the other's"; screenshot "snap-objects-layer"
vt_helpers; k v; start scale; m 130 120 102 101; w "$(q | cut -d' ' -f1,2,5,6)" "100 100 159 139" "Transform: the corner on the other's"; esc
assert_no_crash
vx_done
