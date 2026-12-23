#!/bin/bash
# =============================================================================
# vector-wand.sh - QA test: the Magic Wand and SELECT SAME on a vector layer (TOOLS/VECTOR-WAND)
#   1. a click takes every object with that fill, one in a group too; Shift adds, empty = none
#   2. the bar's STROKE and WIDTH toggles, TOLERANCE, FILL = FG
#   3. VECT > SELECT SAME from the selected object
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE WAND_TOLERANCE=0 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: magic wand ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="a" x="20" y="40" width="20" height="20" fill="#ff0000"/>
<rect id="b" x="60" y="40" width="20" height="20" fill="#ff0000" stroke="#0000ff" stroke-width="2"/>
<rect id="c" x="100" y="40" width="20" height="20" fill="#f50000"/>
<g id="g"><rect id="d" x="140" y="40" width="20" height="20" fill="#ff0000"/><rect id="e" x="180" y="40" width="20" height="20" fill="#00ff00" stroke="#0000ff" stroke-width="4"/></g>
<rect id="f" x="220" y="40" width="20" height="20" fill="#00ff00" stroke="#ff00ff" stroke-width="2"/>
</svg>
S
sel() { grep '^VECO ' "$VX_DUMP" | awk '$6 == 1 {printf "%s%s", (n++ ? " " : ""), $2}'; }
chip() { # ID: click that control of the tool options bar
    local x y w; read -r _ _ x y w _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$x" ]] || { fail "no control $1 in the bar"; return; }
    click $(( x + w / 2 )) $(( y + 5 )); wait_for 0.6 "chip $1"; vx_settle; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 7 ]] || { fail "the SVG's 7 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k w; c 30 50; w "$(sel)" "1 2 5" "red: the two and the one in the group"; screenshot "vector-wand-red"
at 110 50; shift_click $AX $AY; wait_for 0.6 "shift"; vx_settle; w "$(sel)" "1 2 3 5" "Shift adds the darker red"
c 230 50; w "$(sel)" "6 7" "green"
c 150 120; w "$(sel)" "" "an empty place: nothing"
chip 217; c 70 50; w "$(sel)" "2" "+ STROKE: red with a blue stroke"
chip 216; c 70 50; w "$(sel)" "2 6" "STROKE alone: the blue strokes"
chip 218; c 70 50; w "$(sel)" "2" "+ WIDTH: blue and 2 wide"
chip 217; c 70 50; w "$(sel)" "2 7" "WIDTH alone"; screenshot "vector-wand-bar"
chip 218; w "$(sel)" "2 7" "the last toggle stays on (no change)"; c 70 50; w "$(sel)" "2 7" "still by WIDTH"
k v; c 30 50; w "$(sel)" 1 "one object with the arrow"
vx_cmd "Select Same Fill"; vx_settle; w "$(sel)" "1 2 5" "SELECT SAME > FILL"
c 190 50; vx_cmd "Select Same Stroke Color"; vx_settle; w "$(sel)" "1 2 3 4" "a group selected: no stroke or a blue one, the group stays one"
c 150 120; vx_cmd "Select Objects Filled with FG"; vx_settle; w "$(sel)" "" "FILL = FG: none has it"
vx_cmd "Select Same Fill"; vx_settle; w "$(sel)" "" "SELECT SAME with nothing selected"
assert_no_crash
vx_done
