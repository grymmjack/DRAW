#!/bin/bash
# =============================================================================
# draw-string-drag.sh — QA test: dragging a DRAW STRING stroke's end point rewrites its
# command's number (PLANS/DRAW-STRING.md phase 4; GUI/DRAW-STR-PANEL DSP_end_at& /
# DSP_drag_hold / DSP_drag_end).
#   1. "C15 R40 D30 M+10,5 Mx,y S8 TA90 U8" typed into the panel (x,y = start + 60,40)
#   2. D30's end dragged 10 px down -> D40; one undo step; mid-drag DSPO names the step and
#      the history has not moved; Ctrl+Z gives D30 back
#   3. M+10,5's end dragged +6,+4 -> M+16,9 (a relative M: offsets)
#   4. the absolute M's end dragged -> its new x,y
#   5. TA90 S8 U8 (U turned left, 2 px a unit): its end dragged 8 px further left -> U12
#   6. a press on an end point picks its command too (selected in the editor)
# Dump: DSPT, DSPO olA olB pick drag, DSPS, CANVR, VIEW, CLAY, HIST.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING drag end points ==="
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
cv() { awk -v cx="$1" -v cy="$2" -v X="$CX" -v Y="$CY" -v z="$ZM" 'BEGIN { printf "%d %d", X + (cx + 0.5) * z / 100, Y + (cy + 0.5) * z / 100 }'; }
# drag canvas point (x1,y1) to (x2,y2), the button held over a frame at the far end
cdrag() {
    local ax ay bx by
    read -r ax ay <<< "$(cv "$1" "$2")"; read -r bx by <<< "$(cv "$3" "$4")"
    mouse_down "$ax" "$ay"; wait_for 0.2 "press"
    hover $(( (ax + bx) / 2 )) $(( (ay + by) / 2 )); qa_frames 3 0.4
    hover "$bx" "$by"; qa_frames 3 0.4; wait_for 0.2 "held"
    MID_O=$(dl DSPO); MID_H=$(dl HIST)
    mouse_up; wait_for 0.3 "release"; park_mouse; wait_for 0.3 "render"; st
}

# -- 1. the string --
ds_cmd "new draw string layer"; st
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"
info "start $X0,$Y0 canvas at $CX,$CY zoom $ZM%"
MX=$(( X0 + 60 )); MY=$(( Y0 + 40 ))
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
SRC="C15 R40 D30 M+10,5 M$MX,$MY S8 TA90 U8"
type_text "$SRC"; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == "$SRC" && "$(dl DSPR)" == "0 0 -" ]] && pass "typed '$SRC'" || fail "DSPT '$(dl DSPT)' DSPR '$(dl DSPR)'"
key b; wait_for 0.3 "brush"; st
HIST0=$(dl HIST); read -r HC0 _ <<< "$HIST0"

# -- 2. D30's end: (X0+40, Y0+30) 10 px down --
snap_region $(( CX + (X0 + 30) * ZM / 100 )) $(( CY + (Y0 + 25) * ZM / 100 )) 30 30 "before"; SN_A=$SNAP_RESULT
cdrag $(( X0 + 40 )) $(( Y0 + 30 )) $(( X0 + 40 )) $(( Y0 + 40 ))
read -r _ _ _ MD <<< "$MID_O"
[[ "$MD" == 3 ]] && pass "mid-drag: step 3 (D30) is dragged" || fail "mid-drag DSPO '$MID_O'"
[[ "$MID_H" == "$HIST0" ]] && pass "mid-drag: no undo step yet" || fail "mid-drag HIST '$HIST0' -> '$MID_H'"
EXP="C15 R40 D40 M+10,5 M$MX,$MY S8 TA90 U8"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "D30's end dragged 10 down -> D40" || fail "after the drag DSPT '$(dl DSPT)' (want '$EXP')"
read -r _ _ PK DR <<< "$(dl DSPO)"; read -r CA AN _ <<< "$(dl DSPS)"
[[ "$DR" == 0 && "$PK" == 3 && "$AN" == 8 && "$CA" == 11 ]] && pass "the drag ended; D40 is selected (chars 9-11)" || fail "DSPO '$(dl DSPO)' DSPS '$(dl DSPS)'"
read -r HC1 _ <<< "$(dl HIST)"
(( HC1 == HC0 + 1 )) && pass "the drag is one undo step" || fail "HIST '$HIST0' -> '$(dl HIST)'"
snap_region $(( CX + (X0 + 30) * ZM / 100 )) $(( CY + (Y0 + 25) * ZM / 100 )) 30 30 "after"; SN_B=$SNAP_RESULT
assert_regions_differ "$SN_A" "$SN_B" "the layer drew the longer stroke"
screenshot "draw-string-drag-d40"
key ctrl+z; wait_for 0.6 "undo"; st
[[ "$(dl DSPT)" == "$SRC" ]] && pass "Ctrl+Z gives D30 back" || fail "after undo DSPT '$(dl DSPT)'"
key ctrl+y; wait_for 0.6 "redo"; st
[[ "$(dl DSPT)" == "$EXP" ]] && pass "Ctrl+Y gives D40 again" || fail "after redo DSPT '$(dl DSPT)'"
key ctrl+z; wait_for 0.6 "undo"; st

# -- 3. M+10,5's end (X0+50, Y0+35) by +6,+4 --
cdrag $(( X0 + 50 )) $(( Y0 + 35 )) $(( X0 + 56 )) $(( Y0 + 39 ))
EXP="C15 R40 D30 M+16,9 M$MX,$MY S8 TA90 U8"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "a relative M's end dragged +6,+4 -> M+16,9" || fail "relative M: DSPT '$(dl DSPT)' (want '$EXP')"

# -- 4. the absolute M's end by -5,+7 --
cdrag "$MX" "$MY" $(( MX - 5 )) $(( MY + 7 ))
EXP="C15 R40 D30 M+16,9 M$(( MX - 5 )),$(( MY + 7 )) S8 TA90 U8"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "an absolute M's end dragged -> its new x,y" || fail "absolute M: DSPT '$(dl DSPT)' (want '$EXP')"
MX=$(( MX - 5 )); MY=$(( MY + 7 ))

# -- 5. TA90 S8 U8: U goes left 16 px; its end 8 px further left -> U12 --
cdrag $(( MX - 16 )) "$MY" $(( MX - 24 )) "$MY"
EXP="C15 R40 D30 M+16,9 M$MX,$MY S8 TA90 U12"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "U turned by TA90 at S8: 8 px further -> U12" || fail "TA90 U: DSPT '$(dl DSPT)' (want '$EXP')"
read -r _ _ PK _ <<< "$(dl DSPO)"
[[ "$PK" == 8 ]] && pass "the dragged U is the picked step (8)" || fail "DSPO '$(dl DSPO)'"
# a drag to the far side of the start: a length is never below 0
cdrag $(( MX - 24 )) "$MY" $(( MX + 10 )) "$MY"
EXP="C15 R40 D30 M+16,9 M$MX,$MY S8 TA90 U0"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "dragged past its start: U0, not a negative length" || fail "U past start: DSPT '$(dl DSPT)' (want '$EXP')"
assert_no_crash
