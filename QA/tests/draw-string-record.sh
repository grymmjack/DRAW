#!/bin/bash
# =============================================================================
# draw-string-record.sh — QA test: RECORD on a DRAW STRING layer - a stroke on the canvas
# becomes DRAW commands (PLANS/DRAW-STRING.md phase 4; GUI/DRAW-STR-PANEL DSP_rec_*,
# TOOLS/DRAW-STR DSTR_rec_encode$ / DSTR_rec_lead$ - unit tested in QA/unit/draw-str-unit.bas).
#   1. "C15 R10" typed; the REC button (DSPB 11) turns RECORD on (DSPW 1)
#   2. a stroke right 20 px (start +20,+10) -> " BM+10,10 R20" added, live mid-stroke, one undo
#      step; Ctrl+Z / Ctrl+Y
#   3. an L stroke (down 20, right 20) -> " BM-20,0 D20 R20" (its middle points merged)
#   4. Shift: a stroke 10 right and 2 down snaps -> " BM+10,20 R10"
#   5. RECORD off through the command palette (action 2953): a stroke adds nothing
# Dump: DSPW rec on n, DSPT, DSPB, CANVR, VIEW, CLAY, HIST.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING record ==="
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
# a stroke through canvas points "x,y x,y ..." (the button held from the first to the last)
stroke() {
    local p ax ay first=1
    for p in "$@"; do
        read -r ax ay <<< "$(cv "${p%,*}" "${p#*,}")"
        if (( first )); then mouse_down "$ax" "$ay"; wait_for 0.2 "press"; first=0
        else hover "$ax" "$ay"; qa_frames 3 0.4; fi
    done
    wait_for 0.2 "held"; MID_W=$(dl DSPW); MID_T=$(dl DSPT); MID_H=$(dl HIST)
    mouse_up; wait_for 0.3 "release"; park_mouse; wait_for 0.3 "render"; st
}

# -- 1. the string, RECORD on --
ds_cmd "new draw string layer"; st
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"
info "start $X0,$Y0 canvas at $CX,$CY zoom $ZM%"
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
type_text "C15 R10"; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == "C15 R10" ]] && pass "typed 'C15 R10'" || fail "DSPT '$(dl DSPT)'"
read -r _ _ BX BY BW BH <<< "$(grep '^DSPB 11 ' "$D")"
[[ -n "$BW" ]] && pass "the REC button is there (DSPB 11)" || fail "no DSPB 11"
click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "REC"; st
[[ "$(dl DSPW)" == "1 0 0" ]] && pass "REC turns RECORD on" || fail "DSPW '$(dl DSPW)'"
key b; wait_for 0.3 "brush"; st
read -r HC0 _ <<< "$(dl HIST)"

# -- 2. a stroke right --
snap_region $(( CX + (X0 + 15) * ZM / 100 )) $(( CY + (Y0 + 5) * ZM / 100 )) 32 12 "before"; SN_A=$SNAP_RESULT
stroke "$(( X0 + 20 )),$(( Y0 + 10 ))" "$(( X0 + 30 )),$(( Y0 + 10 ))" "$(( X0 + 40 )),$(( Y0 + 10 ))"
read -r R1 O1 N1 <<< "$MID_W"
[[ "$R1 $O1" == "1 1" && "$N1" -ge 2 && "$MID_T" == "C15 R10 BM+10,10 R20" ]] && pass "mid-stroke: recording, the string already '$MID_T'" || fail "mid-stroke DSPW '$MID_W' DSPT '$MID_T'"
read -r HM _ <<< "$MID_H"
(( HM == HC0 )) && pass "mid-stroke: no undo step yet" || fail "mid-stroke HIST $HC0 -> $MID_H"
EXP="C15 R10 BM+10,10 R20"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "a stroke right 20 -> '$EXP'" || fail "DSPT '$(dl DSPT)' (want '$EXP')"
read -r HC1 _ <<< "$(dl HIST)"
(( HC1 == HC0 + 1 )) && pass "the stroke is one undo step" || fail "HIST $HC0 -> $(dl HIST)"
[[ "$(dl DSPW)" == "1 0 3" ]] && pass "the stroke ended (3 points)" || fail "DSPW '$(dl DSPW)'"
snap_region $(( CX + (X0 + 15) * ZM / 100 )) $(( CY + (Y0 + 5) * ZM / 100 )) 32 12 "after"; SN_B=$SNAP_RESULT
assert_regions_differ "$SN_A" "$SN_B" "the layer drew the recorded line"
key ctrl+z; wait_for 0.6 "undo"; st
[[ "$(dl DSPT)" == "C15 R10" ]] && pass "Ctrl+Z takes the stroke back" || fail "after undo DSPT '$(dl DSPT)'"
key ctrl+y; wait_for 0.6 "redo"; st
[[ "$(dl DSPT)" == "$EXP" ]] && pass "Ctrl+Y puts it back" || fail "after redo DSPT '$(dl DSPT)'"

# -- 3. an L: down then right, middle points on the way --
stroke "$(( X0 + 20 )),$(( Y0 + 10 ))" "$(( X0 + 20 )),$(( Y0 + 20 ))" "$(( X0 + 20 )),$(( Y0 + 30 ))" "$(( X0 + 30 )),$(( Y0 + 30 ))" "$(( X0 + 40 )),$(( Y0 + 30 ))"
EXP="$EXP BM-20,0 D20 R20"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "an L stroke -> 'BM-20,0 D20 R20' (runs merged)" || fail "L: DSPT '$(dl DSPT)' (want '$EXP')"
screenshot "draw-string-record-l"

# -- 4. Shift snaps --
read -r AX AY <<< "$(cv $(( X0 + 50 )) $(( Y0 + 50 )))"; read -r BX2 BY2 <<< "$(cv $(( X0 + 60 )) $(( Y0 + 52 )))"
shift_drag "$AX" "$AY" "$BX2" "$BY2"; wait_for 0.3 "release"; park_mouse; wait_for 0.3 "render"; st
EXP="$EXP BM+10,20 R10"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "Shift: 10 right 2 down snaps to R10" || fail "snap: DSPT '$(dl DSPT)' (want '$EXP')"

# -- 5. RECORD off (the action) --
ds_cmd "draw string: record"; st
[[ "$(dl DSPW)" == "0 0 2" ]] && pass "the command palette's RECORD turns it off" || fail "off: DSPW '$(dl DSPW)'"
stroke "$(( X0 + 70 )),$(( Y0 + 70 ))" "$(( X0 + 80 )),$(( Y0 + 70 ))"
[[ "$(dl DSPT)" == "$EXP" ]] && pass "RECORD off: a stroke adds nothing" || fail "off: DSPT '$(dl DSPT)'"
assert_no_crash
