#!/bin/bash
# =============================================================================
# settings-markup-polish.sh — QA test: the markup Settings' finish (Rick 2026-12-21)
#   - GRID's square presets (a role=segmented row): a click on 64, then a
#     middle-click puts the factory size back (UX middle_reset)
#   - GENERAL FPS LIMIT's number box: 75 typed = 75; 10 = 15 and 500 = 120 once left
#     (typed like a text box, put in range after - the slider beside it waits); erased a
#     key at a time it stays empty (not refilled with the min); Enter puts the value in
#     without closing Settings; Enter at the end (no field) is OK - 120 saved
#   - a field clicked, then the dialog's background: the caret and focus ring
#     go (the field looks as before it was clicked)
#   - APPEARANCE TRACK BG (a colour) typed, then a middle-click on its swatch:
#     the factory colour again
#   - PANELS scrolled down, then PEN CONTROL: it opens at its top (ANIMATION, Rick's
#     case, fits QA's window)
#   - CODE -> TEXTMODE: the frame right after the click is the settled page
#     (laid out off the screen first - SETUX.ready)
#
# Dump: <dump>.settings (SETTINGS tab scrollY ..., SETTAB, SETUXV, SETTMB).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings from markup: resets, blur, tab top, no reflow ==="
draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash

tab_go() { # N PAGE: a click on tab N
    local l; su_init "$2" "$1"
    l=$(grep -m1 "^SETTAB $1 " <<< "$S"); read -r _ _ TX TY TW TH <<< "$l"
    su_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
}
scroll_y() { awk '/^SETTINGS /{ print $3; exit }' <<< "$S"; }

# -- GRID: the square presets - 64, then a middle-click: the factory size --
su_init GRID 1
su_open
D0=$(su_v GRID_SIZE_X)
if su_show GRID_SQUARE; then
    su_click $(( BX + BW - 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_SIZE_X)" == 64 ]] && pass "GRID: the square preset 64 sets the width" || fail "grid width '$(su_v GRID_SIZE_X)' after 64 (want 64)"
    su_middle $(( BX + BW - 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_SIZE_X)" == "$D0" ]] && pass "... a middle-click on the row: its default ($D0)" || fail "grid width '$(su_v GRID_SIZE_X)' after a middle-click (want $D0)"
else fail "no GRID_SQUARE box"; fi

# -- a field, then the background: the caret goes --
if su_show GRID_SIZE_X; then
    FX=$BX; FY=$BY; FW=$BW; FH=$BH
    snap_region $(( FX - 2 )) $(( FY - 2 )) $(( FW + 4 )) $(( FH + 4 )) "field-idle"; A=$SNAP_RESULT
    su_click $(( FX + FW - 8 )) $(( FY + FH / 2 ))
    snap_region $(( FX - 2 )) $(( FY - 2 )) $(( FW + 4 )) $(( FH + 4 )) "field-focused"; B=$SNAP_RESULT
    assert_regions_differ "$A" "$B" "a click in GRID WIDTH focuses it"
    su_click $(( FX + FW + 160 )) $(( FY + FH / 2 ))
    snap_region $(( FX - 2 )) $(( FY - 2 )) $(( FW + 4 )) $(( FH + 4 )) "field-blurred"; C=$SNAP_RESULT
    assert_regions_same "$A" "$C" "... a click on the background takes the caret out" 10
else fail "no GRID_SIZE_X box"; fi

# -- GENERAL: a slider's number box types like a text box, checked only when left (Rick
#    2026-12-21: the slider beside it put each half-typed number in its range, "1" -> 15) --
num_type() { # KEY TEXT: click KEY's number box (p_KEY), type TEXT, Tab away
    local i
    for (( i = 0; i < 40; i++ )); do su_box "p_$1" && break; su_wheel down "$HX" "$HY"; done
    su_box "p_$1" || { fail "no p_$1 box"; return 1; }
    su_click $(( BX + 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "$2"; key Tab; wait_for 0.6 "typed"
    rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 )) $(( BY + 3 ))
}
tab_go 0 GENERAL
read -r HX HY <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 24 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
num_type FPS_LIMIT 75
[[ "$(su_v FPS_LIMIT)" == 75 ]] && pass "FPS LIMIT's box: 75 typed over the old value" || fail "fps limit '$(su_v FPS_LIMIT)' after typing 75"
num_type FPS_LIMIT 10
[[ "$(su_v FPS_LIMIT)" == 15 ]] && pass "... 10 typed: 15 (its min) once the box is left, not mid-typing" || fail "fps limit '$(su_v FPS_LIMIT)' after typing 10 (want 15)"
num_type FPS_LIMIT 500
[[ "$(su_v FPS_LIMIT)" == 120 ]] && pass "... 500 typed: 120 (its max)" || fail "fps limit '$(su_v FPS_LIMIT)' after typing 500 (want 120)"
# erased a key at a time (End, Backspace x4: the box empty - it is not refilled with the min), typed,
# then Enter: the value in, Settings still up (Enter in a field is not OK)
num_enter() { # KEY TEXT
    su_box "p_$1" || { fail "no p_$1 box"; return 1; }
    su_click $(( BX + 8 )) $(( BY + BH / 2 ))
    key End; key BackSpace; key BackSpace; key BackSpace; key BackSpace
    type_text "$2"; key Return; wait_for 0.6 "entered"
    rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 )) $(( BY + 3 ))
}
num_enter FPS_LIMIT 25
[[ "$(su_v FPS_LIMIT)" == 25 ]] && pass "FPS LIMIT erased a key at a time, 25 typed, Enter: 25" || fail "fps limit '$(su_v FPS_LIMIT)' (want 25: the erased box refilled?)"
[[ "$(su_dlg)" == "DLG 1"* ]] && pass "... Enter in the box did not close Settings" || fail "Settings closed by Enter in a field [$(su_dlg)]"
num_enter FPS_LIMIT 9
[[ "$(su_v FPS_LIMIT)" == 15 ]] && pass "... 9 typed, Enter: 15 (its min)" || fail "fps limit '$(su_v FPS_LIMIT)' after 9 + Enter (want 15)"
num_enter FPS_LIMIT 200
[[ "$(su_v FPS_LIMIT)" == 120 ]] && pass "... 200 typed, Enter: 120 (its max)" || fail "fps limit '$(su_v FPS_LIMIT)' after 200 + Enter (want 120)"

# -- APPEARANCE: TRACK BG typed, a middle-click on its swatch: the factory colour --
tab_go 6 APPEARANCE
C0=$(su_v SCROLLBAR_BG)
su_type SCROLLBAR_BG "#FF0000"
[[ "$(su_v SCROLLBAR_BG)" == "#FF0000" ]] && pass "TRACK BG: #FF0000 typed" || fail "track bg '$(su_v SCROLLBAR_BG)' (want #FF0000)"
if su_show SCROLLBAR_BG; then
    su_middle $(( BX - 14 )) $(( BY + BH / 2 ))
    [[ "$(su_v SCROLLBAR_BG)" == "$C0" ]] && pass "... a middle-click on its swatch: its default ($C0)" || fail "track bg '$(su_v SCROLLBAR_BG)' after a middle-click (want $C0)"
else fail "no SCROLLBAR_BG box"; fi

# -- PANELS scrolled down, then PEN CONTROL: at its top --
tab_go 3 PANELS
read -r HX HY <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 24 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
for i in 1 2 3 4 5 6; do su_wheel down "$HX" "$HY"; done # (over the labels' column: the tab scrolls)
(( $(scroll_y) > 0 )) && pass "PANELS scrolled down ($(scroll_y))" || fail "PANELS did not scroll ($(scroll_y))"
tab_go 10 PEN
[[ "$SU_TAB" == 10 && "$(scroll_y)" == 0 ]] && pass "PEN CONTROL opens at its top" || fail "tab $SU_TAB scrollY $(scroll_y) (want 10 at 0)"

# -- CODE -> TEXTMODE: the first frame is the settled page --
tab_go 12 CODE
l=$(grep -m1 "^SETTAB 11 " <<< "$S"); read -r _ _ TX TY TW TH <<< "$l"
read -r _ _ SX SY SW SH <<< "$(grep -m1 '^SETTAB 0 ' <<< "$S")"
RX=$(( SX + SW + 4 )); RY=$(( SY + 4 )); RW=600; RH=300
snap_region $RX $RY $RW $RH "code-page"; P=$SNAP_RESULT
click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
for i in $(seq 1 40); do # (the first picture that is not the CODE page: the tab switches as the button goes up)
    QA_SNAP_NOW=1 snap_region $RX $RY $RW $RH "textmode-first"; A=$SNAP_RESULT
    [[ "$(magick compare -metric AE "$P" "$A" null: 2>&1)" == 0* ]] || break
done
wait_real 1 "the page settles"
snap_region $RX $RY $RW $RH "textmode-settled"; B=$SNAP_RESULT
assert_regions_same "$A" "$B" "TEXTMODE: the first frame after the tab click is the settled page" 10

# -- Enter with no field typed in: OK (the FPS LIMIT typed above saved at 120) --
park_mouse; key Return; wait_for 1 "OK"
[[ "$(su_dlg)" != "DLG 1"* ]] && pass "Enter (no field typed in): OK closes Settings" || fail "Settings still up after Enter [$(su_dlg)]"
cfg_has "FPS_LIMIT=120" && pass "... FPS_LIMIT=120 saved (200 typed + Enter)" || fail "saved FPS_LIMIT '$(cfgv FPS_LIMIT)' (want 120)"
assert_no_crash
