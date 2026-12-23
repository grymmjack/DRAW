#!/bin/bash
# =============================================================================
# vector-bool.sh - QA test: VECT > PATH, booleans of objects (TOOLS/VECTOR-BOOL)
#   1. union, subtract, intersect, exclude, divide of a circle and a box: objects, box, pixels,
#      the lowest one's style; each one undo step
#   2. three objects, a group on top, a group at the bottom, a line at the bottom
#   3. refused with one object; nothing left
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: booleans ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<ellipse id="disc" cx="60" cy="60" rx="30" ry="30" fill="#ff0000"/>
<rect id="box" x="60" y="20" width="60" height="40" fill="#00ff00"/>
<rect id="third" x="20" y="50" width="100" height="20" fill="#0000ff"/>
<path id="line" d="M160 60 L300 60" fill="none" stroke="#ffffff" stroke-width="2"/>
<rect id="gate" x="200" y="40" width="40" height="40" fill="#ffff00"/>
</svg>
S
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
px() { at $1 $2; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "px"; w "$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)" $3 "pixel $1,$2"; }
bo() { vx_cmd "Vector: $1"; vx_settle; }
two() { k Escape; c 45 40; sc 100 30; }
box() { vx_obj $1 | cut -d' ' -f5-8; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 5 ]] || { fail "the SVG's 5 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k v; c 45 40; bo "Union"; said "SELECT TWO OR MORE"; w "$(vx_objs)" 5 "one object: refused"
sc 100 30
bo "Union"; said "UNION: 2 OBJECTS, NOW 1"; w "$(vx_objs)" 4 "UNION: one less"; w "$(box 1)" "30 20 120 90" "its box"; px 100 30 FF0000; undo
w "$(vx_objs)" 5 "undone"; two; bo "Subtract"; w "$(vx_objs)" 4 "SUBTRACT"; w "$(box 1)" "30 30 90 90" "its box"; px 45 45 FF0000; px 70 85 FF0000; undo
two; bo "Intersect"; w "$(box 1)" "60 30 90 60" "INTERSECT: a quarter"; px 70 45 FF0000; undo
two; bo "Exclude"; w "$(box 1)" "30 20 120 90" "EXCLUDE"; px 100 30 FF0000; px 45 45 FF0000; undo
two; bo "Divide"; said "DIVIDE: 2 PIECES"; w "$(vx_objs)" 5 "DIVIDE: two pieces for two"; w "$(box 1) | $(box 2)" "30 30 90 90 | 60 30 90 60" "their boxes"; screenshot "vector-divide"; undo
k ctrl+y; w "$(box 2)" "60 30 90 60" "redo"; undo

two; sc 25 60; bo "Union"; w "$(vx_objs)" 3 "three become one"; w "$(box 1)" "20 20 120 90" "its box"; undo
two; sc 25 60; bo "Divide"; w "$(vx_objs)" 7 "DIVIDE by two: 5, and the line and the gate"; undo
k Escape; c 100 30; sc 25 60; k ctrl+g; sc 45 40; bo "Subtract"; w "$(vx_objs)" 3 "a group on top cuts as a whole"; w "$(box 1)" "31.7071 30 88.2929 90" "what is left of the disc"; undo; undo
k Escape; c 45 40; sc 100 30; k ctrl+g; sc 25 65; bo "Subtract"; w "$(vx_obj 1 | awk '{print $2}')" group "a group at the bottom stays a group"; w "$(vx_objs)" 5 "with both in it"; px 100 30 00FF00; undo; undo
k Escape; c 180 60; sc 230 50; bo "Subtract"; w "$(vx_objs)" 4 "a line cut by a box"; w "$(box 4)" "160 60 300 60" "both ends of it"; k Escape; px 180 60 FFFFFF; undo
k Escape; c 180 60; sc 230 50; bo "Divide"; w "$(vx_objs)" 6 "a line divided: three pieces"; undo
k Escape; c 45 40; sc 230 50; bo "Intersect"; said "NOTHING IS LEFT"; w "$(vx_objs)" 3 "both gone"; undo; w "$(vx_objs)" 5 "undone"
assert_no_crash
vx_done
