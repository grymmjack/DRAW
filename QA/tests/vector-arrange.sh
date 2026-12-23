#!/bin/bash
# =============================================================================
# vector-arrange.sh - QA test: arranging the objects of a vector layer (TOOLS/VECTOR-ARRANGE)
#   1. Ctrl+G / Ctrl+Shift+G, the layers' order keys mean the objects while some are selected
#   2. align (one object: on the canvas), distribute, duplicate; each one undo step
#   3. objects to paths, to a symbol layer (undo and redo)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: arrange ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="a" x="20" y="40" width="20" height="20" fill="#ff0000"/>
<rect id="b" x="50" y="60" width="20" height="30" fill="#00ff00"/>
<rect id="c" x="140" y="50" width="40" height="20" fill="#0000ff"/>
<ellipse id="d" cx="250" cy="100" rx="20" ry="10" fill="#ffff00"/>
</svg>
S
order() { grep '^VECO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $3 ($5 ? "/" $5 : "")}'; }   # ids (/group), bottom to top
boxes() { grep '^VECO ' "$VX_DUMP" | grep -v " group " | awk '{printf "%s%s,%s", (n++ ? " " : ""), $7, $8}'; }  # left, top of each
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 4 ]] || { fail "the SVG's 4 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k v; c 30 50; sc 160 60; w "$(order)" "1 2 3 4" "as drawn"
k ctrl+g
w "$(order)" "2 5 1/5 3/5 4" "Ctrl+G: a group where the top one was"
k ctrl+shift+bracketright; w "$(order)" "2 4 5 1/5 3/5" "Ctrl+Shift+]: to the front"
k ctrl+Next; w "$(order)" "2 5 1/5 3/5 4" "Ctrl+PgDn: one down"
k ctrl+shift+bracketleft; w "$(order)" "5 1/5 3/5 2 4" "Ctrl+Shift+[: to the back"; said "TO THE BACK"
k ctrl+Prior; w "$(order)" "2 5 1/5 3/5 4" "Ctrl+PgUp: one up"
k ctrl+shift+g; w "$(order)" "2 1 3 4" "Ctrl+Shift+G: apart again"
for i in 1 2 3 4 5 6; do undo; done; w "$(order)" "1 2 3 4" "six undos"

k Escape; k ctrl+a; vx_cmd "Align Objects Top"; vx_settle; w "$(boxes)" "20,40 50,40 140,40 230,40" "ALIGN TOP"; screenshot "vector-align-top"
vx_cmd "Distribute Objects Across"; vx_settle; w "$(boxes)" "20,40 83,40 147,40 230,40" "DISTRIBUTE ACROSS: gaps of 43 1/3"
undo; undo; w "$(boxes)" "20,40 50,60 140,50 230,90" "undone"
k Escape; c 30 50; vx_cmd "Align Objects Center"; vx_settle; w "$(boxes)" "150,40 50,60 140,50 230,90" "one alone: the middle of the canvas"; said "ON THE CANVAS"; undo
c 30 50; k ctrl+shift+d; w "$(boxes)" "20,40 28,48 50,60 140,50 230,90" "Ctrl+Shift+D: a copy"; undo

c 250 100; vx_cmd "Objects to Paths"; vx_settle; w "$(vx_obj 4 | awk '{print $2}')" path "OBJECTS TO PATHS"
vx_cmd "Objects to Symbol Layer"; vx_settle; w "$(vx_objs)" 0 "a symbol layer is current (no objects)" ; screenshot "vector-symbol"
said "SYMBOL LAYER"
at 250 100; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "yellow"; w "$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)" FFFF00 "it looks the same"
undo; w "$(vx_objs)" 4 "one undo: the object is back"
k ctrl+y; w "$(vx_objs)" 0 "redo"; undo; w "$(vx_objs)" 4 "and undo"
assert_no_crash
vx_done
