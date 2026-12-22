#!/bin/bash
# =============================================================================
# draw-string-strokes.sh — QA test: a DRAW STRING layer's strokes <-> its commands
# (PLANS/DRAW-STRING.md phase 3; GUI/DRAW-STR-PANEL DSP_canvas_press / DSP_outline_*,
# TOOLS/DRAW-STR DSTR_STEP_K / X0 / Y0 / X1 / Y1 - the pen worked out as sub_draw does).
#   1. "C15 R40 D30 BL20 NU10 L20" typed into the panel; the brush (it cannot paint the layer)
#   2. a click on D30's stroke on the canvas selects D30 in the editor (chars 9-11), the
#      stroke is outlined (the canvas there changed), no undo step
#   3. a click on NU10's stroke (an N line: the pen came back) selects NU10
#   4. a click on BL20's path (a B move: nothing drawn) picks nothing - B draws no stroke
#   5. a click far from any stroke picks nothing (the selection stays)
#   6. pointing at L20 in the editor outlines its stroke (DSPO = its chars)
# Dump: DSPO olA olB pick drag, DSPS, CANVR, VIEW, CLAY, HIST.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING strokes <-> commands ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
# canvas pixel (cx, cy) -> viewport px (its centre)
cv() { awk -v cx="$1" -v cy="$2" -v X="$CX" -v Y="$CY" -v z="$ZM" 'BEGIN { printf "%d %d", X + (cx + 0.5) * z / 100, Y + (cy + 0.5) * z / 100 }'; }

# -- 1. the string --
ds_cmd "new draw string layer"; st
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
SRC='C15 R40 D30 BL20 NU10 L20'
type_text "$SRC"; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == "$SRC" && "$(dl DSPR)" == "0 0 -" ]] && pass "typed '$SRC'" || fail "DSPT '$(dl DSPT)' DSPR '$(dl DSPR)'"
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"
info "start $X0,$Y0 canvas at $CX,$CY zoom $ZM%"
key b; wait_for 0.3 "brush"; st
HIST0=$(dl HIST)

# -- 2. D30's stroke --
read -r SX SY <<< "$(cv $(( X0 + 40 )) $(( Y0 + 15 )))"
park_mouse; wait_for 0.3 "render"; snap_region $(( SX - 12 )) $(( SY - 12 )) 24 24 "plain"; SN_PLAIN=$SNAP_RESULT
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
read -r OA OB PK _ <<< "$(dl DSPO)"; read -r CA AN _ <<< "$(dl DSPS)"
[[ "$PK" == 3 && "$AN" == 8 && "$CA" == 11 ]] && pass "a click on D30's stroke: step 3, D30 selected (chars 9-11)" || fail "D30: DSPO '$(dl DSPO)' DSPS '$(dl DSPS)'"
[[ "$OA $OB" == "9 11" ]] && pass "... its stroke is outlined (range 9-11)" || fail "outline range: '$OA $OB'"
snap_region $(( SX - 12 )) $(( SY - 12 )) 24 24 "lit"; SN_LIT=$SNAP_RESULT
assert_regions_differ "$SN_PLAIN" "$SN_LIT" "the stroke is outlined on the canvas"
[[ "$(dl HIST)" == "$HIST0" ]] && pass "picking made no undo step" || fail "HIST '$HIST0' -> '$(dl HIST)'"
screenshot "draw-string-strokes-d30"

# -- 3. NU10's stroke (an N line) --
read -r SX SY <<< "$(cv $(( X0 + 20 )) $(( Y0 + 25 )))"
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
read -r OA OB PK _ <<< "$(dl DSPO)"; read -r CA AN _ <<< "$(dl DSPS)"
[[ "$PK" == 5 && "$AN" == 17 && "$CA" == 21 ]] && pass "a click on NU10's stroke: step 5, NU10 selected" || fail "NU10: DSPO '$(dl DSPO)' DSPS '$(dl DSPS)'"

# -- 4. BL20's path: a B move draws nothing --
read -r SX SY <<< "$(cv $(( X0 + 30 )) $(( Y0 + 30 )))"
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
read -r OA OB PK _ <<< "$(dl DSPO)"
[[ "$PK" == 0 ]] && pass "a click on BL20's path picks nothing (a B move is no stroke)" || fail "BL20: DSPO '$(dl DSPO)'"

# -- 5. far from every stroke --
read -r SX SY <<< "$(cv $(( X0 - 30 )) $(( Y0 - 30 )))"
click "$SX" "$SY"; wait_for 0.4 "pick"; park_mouse; wait_for 0.3 "render"; st
read -r OA OB PK _ <<< "$(dl DSPO)"; read -r CA AN _ <<< "$(dl DSPS)"
[[ "$PK" == 0 && "$AN" == 17 && "$CA" == 21 ]] && pass "a click on empty canvas picks nothing; NU10 stays selected" || fail "empty: DSPO '$(dl DSPO)' DSPS '$(dl DSPS)'"

# -- 6. pointing at L20 in the editor --
read -r GX GY GCW GLH <<< "$(dl DSPG)"
hover $(( GX + 23 * ${GCW%.*} + ${GCW%.*} / 2 )) $(( GY + ${GLH%.*} / 2 )); wait_for 0.3 "hover L20"; wait_for 0.2 "render"
read -r OA OB PK _ <<< "$(dl DSPO)"
[[ "$OA $OB" == "23 25" ]] && pass "pointing at L20 outlines its stroke (23-25)" || fail "hover L20: DSPO '$(dl DSPO)'"
assert_no_crash
