#!/bin/bash
# =============================================================================
# vector-stroke.sh - QA test: stroke styles (TOOLS/VECTOR-STYLE, VECT > STROKE)
#   1. width, thinner / wider, ends, joins, miter limit, dashes, dash offset; undo
#   2. a shape without a stroke gets one; width 0 takes it away
#   3. the exported SVG's pixels: dashes leave gaps, square ends reach further
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: stroke styles ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="40" fill="#ff0000"/>
<path id="p1" d="M100 80L120 40L140 80" fill="none" stroke="#00ff00" stroke-width="4"/>
</svg>
S
wid() { vx_obj $1 | awk '{print $NF}'; }
stroke() { vx_obj $1 | awk '{print $(NF-1)}'; }
vk() { grep -m1 '^VECK ' "$VX_DUMP" | cut -d' ' -f$1-; }   # cap join miter offset rx dashes
ask() { vx_cmd "$1"; wait_real 0.8 "its box"; key ctrl+a; type_text "$2"; key Return; wait_for 0.6 "$1"; vx_settle; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 2 ]] || { fail "the SVG's 2 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k v; c 110 60; w "$(wid 2) $(vk 3)" "4 0 0 4 0 0 " "the line, selected"
ask "Stroke Width..." 6; w "$(wid 2)" 6 "STROKE WIDTH... 6"
vx_cmd "Stroke Wider"; vx_settle; w "$(wid 2)" 7 "WIDER"; vx_cmd "Stroke Thinner"; vx_settle; w "$(wid 2)" 6 "THINNER"
vx_cmd "Stroke Ends Round"; vx_cmd "Stroke Joins Bevel"; vx_settle; w "$(grep -m1 '^FLASH ' "$VX_DUMP")" "FLASH STROKE JOINS: BEVEL" "the status names it"; w "$(vk 3)" "1 2 4 0 0 " "round ends, bevel joins"; screenshot "vector-stroke-round"
ask "Miter Limit..." 8; w "$(vk 5)" "8 0 0 " "MITER LIMIT... 8"
vx_cmd "Stroke Dashes"; vx_settle; w "$(vk 8)" "24 12" "DASHES: 4 and 2 widths"; screenshot "vector-stroke-dashes"
ask "Vector: Dashes..." "5 3"; w "$(vk 8)" "5 3" "DASHES... 5 3"
ask "Dash Offset..." 2; w "$(vk 6)" "2 0 5 3" "DASH OFFSET... 2"
vx_cmd "Stroke Solid"; vx_settle; w "$(vk 6)" "0 0 " "SOLID"
for i in 1 2 3 4 5 6 7 8 9 10; do undo; done; w "$(wid 2) $(vk 3)" "4 0 0 4 0 0 " "ten undos: as it was"

c 40 60; w "$(stroke 1)" - "the rect has no stroke"
ask "Stroke Width..." 3; [[ "$(wid 1)" == 3 && "$(stroke 1)" != - ]] && pass "a width gives it one ($(stroke 1))" || fail "stroke: $(vx_obj 1)"
ask "Stroke Width..." 0; w "$(stroke 1)" - "width 0 takes it away"
assert_no_crash

line() { echo '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><path d="M10 20L50 20" fill="none" stroke="#00ff00" stroke-width="4" '"$2"'/></svg>' > "$VX/$1.svg"; vx_run $1 "${VX_NEW[@]}" --vector-svg "$VX/$1.svg" --export "$VX/$1.png"; }
line plain "" & P1=$!; line dash 'stroke-dasharray="8 8"' & P2=$!; line sq 'stroke-linecap="square"' & P3=$!
wait $P1 $P2 $P3 # (not a bare wait: DRAW is a child of this shell too)
w "$(vx_box "$VX/plain.png" 00FF00FF)" "10 18 49 21" "a plain line's pixels"
w "$(vx_count "$VX/dash.png" 00FF00FF)" 96 "dashes: three of 8 pixels"
w "$(vx_box "$VX/sq.png" 00FF00FF)" "8 18 51 21" "square ends reach half the width further"
vx_done
