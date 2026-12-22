#!/bin/bash
# =============================================================================
# draw-string-panel.sh — QA test: the DRAW STRING panel (GUI/DRAW-STR-PANEL + GUI/STR-EDIT
# + TOOLS/STR-LANG, PLANS/DRAW-STRING.md phase 2): the current DRAW string layer's string
# in a code editor docked in a row under the canvas.
#   1. a new DRAW string layer shows it (DSP visible), in a bottom row (side 4), the
#      editor holding the layer's string (the upright star, DSTRX_STAR)
#   2. a click in the editor gives it the keyboard; Ctrl+A + typing replaces the string -
#      the keys went to the editor, not to DRAW's hotkeys (R, D, C are tools / commands)
#   3. the layer follows at once (live): its dump's string is the typed one, it drew
#   4. hovering a command: the help line says what it does, the card lights its row
#   5. a command QB64 refuses (Q5): underlined (DSPR range), the help line is the mistake;
#      BackSpace takes it away and the mistake goes
#   6. the byte count (DRAW golf)
#   7. Ctrl+Z ends the burst of typing and undoes it in one step (the string before it);
#      typing that ended where it began (Q5, BackSpace x3) is no step
#   8. Esc: the editor lets go of the keyboard
#   9. View > DRAW String off (the command palette): the panel goes
# Dump: DSP / DSPE / DSPG / DSPS / DSPT / DSPR / DSPH / DSPL / DSPC (DSP_dump$), CLAY.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING panel ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
STAR=$(sed -n 's/^CONST DSTRX_STAR = "\([^"]*\)".*/\1/p' "$DRAW_ROOT/TOOLS/DRAW-STR-RUN.BI")

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() { # never type unless the palette is open: the query would go in as hotkeys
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

# -- 1. a new DRAW string layer: the panel, under the canvas --
read -r V0 _ <<< "$(dl DSP)"
[[ "$V0" == 0 ]] && pass "no DRAW string layer: no panel" || fail "before: DSP '$(dl DSP)'"
ds_cmd "new draw string layer"; st
read -r VIS PX PY PW PH LID FOC <<< "$(dl DSP)"
[[ "$VIS" == 1 ]] && pass "NEW DRAW STRING LAYER: the panel shows ($PX $PY ${PW}x$PH)" || fail "DSP '$(dl DSP)'"
SIDE=$(dk_side_of drawstring)
[[ "$SIDE" == 4 ]] && pass "it is docked in a row under the canvas" || fail "drawstring's side: '$SIDE' ($(grep '^P drawstring ' "$D"))"
[[ "$(dl DSPT)" == "$STAR" ]] && pass "the editor holds the layer's string: $STAR" || fail "DSPT '$(dl DSPT)', wanted '$STAR'"
screenshot "draw-string-panel"

# -- 2. the editor takes the keyboard --
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"; st
read -r _ _ _ _ _ _ FOC <<< "$(dl DSP)"
[[ "$FOC" == 1 ]] && pass "a click in the editor gives it the keyboard" || fail "focus after the click: '$(dl DSP)'"
TOOL0=$(grep -m1 '^PAINT ' "$D")
key ctrl+a; wait_for 0.2 "select all"
type_text "C4 R10 D5"; wait_for 0.8 "typing"; st
[[ "$(dl DSPT)" == "C4 R10 D5" ]] && pass "Ctrl+A + typing replaced the string: C4 R10 D5" || fail "DSPT '$(dl DSPT)'"
[[ "$(grep -m1 '^PAINT ' "$D")" == "$TOOL0" ]] && pass "DRAW's hotkeys waited (the tool is the same)" || fail "PAINT (opacity, tool): '$TOOL0' -> '$(grep -m1 '^PAINT ' "$D")'"

# -- 3. live: the layer drew the new string --
CL=$(grep '^CLAY ' "$D" | grep '(DRAW@' | head -1)
read -r _ _ CST _ <<< "$CL"
[[ "$CST" == 1 && "$CL" == *"|" ]] && pass "the layer drew it at once, no error ($CL)" || fail "CLAY '$CL'"

# -- 4. hover a command: its help, its card row --
read -r GX GY GCW GLH <<< "$(dl DSPG)"
hover $(( GX + 3 * ${GCW%.*} + ${GCW%.*} / 2 )) $(( GY + ${GLH%.*} / 2 )); wait_for 0.3 "hover R"; wait_for 0.2 "render"
H=$(dl DSPH); L=$(dl DSPL)
[[ "$H" == "R10: RIGHT 10"* && "$L" == 1 ]] && pass "hovering R10: '$H', card row $L" || fail "hover: DSPH '$H' DSPL '$L' (DSPG $GX $GY $GCW $GLH)"
[[ -n "$(dl DSPC)" ]] && pass "the reference card shows (panel ${PW} wide)" || info "no card at ${PW}px (DSP_CARD_MIN)"
hover $(( GX + 8 * ${GCW%.*} + ${GCW%.*} / 2 )) $(( GY + ${GLH%.*} / 2 )); wait_for 0.3 "hover D"; wait_for 0.2 "render"
[[ "$(dl DSPH)" == "D5: DOWN 5"* ]] && pass "hovering D5: '$(dl DSPH)'" || fail "hover D5: '$(dl DSPH)'"

# -- 5. a mistake: underlined, the help line says it; BackSpace takes it away --
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key End; type_text " Q5"; wait_for 0.6 "typing"; st
read -r EA EB EM <<< "$(dl DSPR)"
[[ "$EA" == 11 && "$EB" -ge 11 && "$EM" != "-" ]] && pass "Q is underlined (chars $EA-$EB): $EM" || fail "DSPR '$(dl DSPR)' text '$(dl DSPT)'"
park_mouse; wait_for 0.3 "render"
[[ "$(dl DSPH)" == "X "* ]] && pass "the help line is the mistake: $(dl DSPH)" || fail "DSPH '$(dl DSPH)'"
key BackSpace BackSpace BackSpace; wait_for 0.5 "backspace"; st
[[ "$(dl DSPT)" == "C4 R10 D5" && "$(dl DSPR)" == "0 0 -" ]] && pass "BackSpace x3: the string draws again, nothing underlined" || fail "after BackSpace: '$(dl DSPT)' DSPR '$(dl DSPR)'"

# -- 6. bytes --
read -r _ _ _ _ _ _ BY _ <<< "$(dl DSPS)"
[[ "$BY" == 9 ]] && pass "9 BYTES (DRAW golf)" || fail "DSPS '$(dl DSPS)'"

# -- 7. Ctrl+Z: the burst of typing is one undo step --
key ctrl+z; wait_for 1.0 "undo"; st
[[ "$(dl DSPT)" == "$STAR" ]] && pass "Ctrl+Z: the string before the typing (one step)" || fail "after Ctrl+Z: '$(dl DSPT)'"
key ctrl+y; wait_for 1.0 "redo"; st
[[ "$(dl DSPT)" == "C4 R10 D5" ]] && pass "Ctrl+Y: the typed string again" || fail "after Ctrl+Y: '$(dl DSPT)'"

# -- 8. Esc lets go of the keyboard --
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key Escape; wait_for 0.3 "esc"; st
read -r _ _ _ _ _ _ FOC <<< "$(dl DSP)"
[[ "$FOC" == 0 ]] && pass "Esc: the editor let go of the keyboard" || fail "after Esc: '$(dl DSP)'"

# -- 9. View > DRAW String off --
ds_cmd "draw string panel"; st
read -r VIS _ <<< "$(dl DSP)"
[[ "$VIS" == 0 ]] && pass "View > DRAW String off: the panel is gone" || fail "after the toggle: '$(dl DSP)'"
ds_cmd "draw string panel"; st
assert_no_crash
