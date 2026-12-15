#!/bin/bash
# =============================================================================
# pattern-edit.sh - EDIT PATTERN (GUI/PATTERN-EDIT, PLANS/PATTERN-EDITOR.md):
#   1. the bin menu (PATTERN mode): EDIT PATTERN... opens bin 2 (a two-colour
#      pattern) as a page of its own: the pattern's size, Tile Preview on.
#   2. DONE straight away: the picture comes back (its size, tile mode off) and
#      the bin keeps its FG / BG inks as a role map (DRAWERPR slot:w:h:nFG:nBG).
#   3. a stroke in a palette colour, Ctrl+Enter: those pixels are the pattern's
#      own colour now - fewer ink pixels.
#   4. a stroke, then CANCEL from the bin menu: the bin is as it was.
#   5. the menu bar chips: TILE off / on, AUTO INKS, DONE.
#   6. painting with the pattern after the FG changed: a screenshot to look at.
# Dumps: PATED on slot inkFG inkBG canvasW canvasH tile; DRAWERPR ...;
# DRAWERFM ... yEdit yDone yCancel (GUI/DRAWER DRAWER_menu_dump$).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

pe_read() {
    read -r _ PE_ON PE_SLOT PE_FG PE_BG PE_W PE_H PE_TILE PC_LBL PC_INKS PC_AUTO PC_TILE PC_DONE PC_CANCEL <<< "$(grep -m1 '^PATED ' "$DK_DUMP")"
    PE_ROLES="$(grep -m1 '^DRAWERPR' "$DK_DUMP" | sed 's/^DRAWERPR//')"
    read -r _ _ _ _ _ _ _ _ _ _ _ _ _ _ FM_YEDIT FM_YDONE FM_YCANCEL _ <<< "$(grep -m1 '^DRAWERFM ' "$DK_DUMP")"
    read -r _ FM_X _ <<< "$(grep -m1 '^DRAWERFM ' "$DK_DUMP")"
}
pe_s() { echo "PATED on $PE_ON slot $PE_SLOT ink $PE_FG/$PE_BG page ${PE_W}x$PE_H tile $PE_TILE | roles:$PE_ROLES"; }
dl_read() { read -r _ DL_COLS _ _ _ _ _ DL_CX DL_CY DL_BW DL_BH DL_GX _ <<< "$(grep '^DRAWERL ' "$DK_DUMP")"; }
role_of() { local t; for t in $PE_ROLES; do [[ "${t%%:*}" == "$1" ]] && { echo "$t"; return; }; done; }
ink_n() { local r; r="$(role_of "$1")"; IFS=: read -r _ _ _ nf nb <<< "$r"; echo $(( ${nf:-0} + ${nb:-0} )); }

# the palette strip's chips (image-adj-full.sh: derived from the render code)
PAL_CHIP_W=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16)
PAL_CHIP_H=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
PAL_STRIP_Y=$(( VIEWPORT_H - STATUS_H - (PAL_CHIP_H + 1 + 3) ))
chip() { click $(( 16 + $1 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) $(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 )); wait_for 0.3 "FG = entry $1"; }

bin2_menu() { dl_read; right_click $(( DL_CX + DL_BW + ${DL_GX:-0} + DL_BW / 2 )) $(( DL_CY + DL_BH / 2 )); dk_settle; pe_read; }
stroke() { canvas_focus b; wait_for 0.3 "Brush"; chip "$1"
    drag $(( CANVAS_CX - 3 )) $(( CANVAS_CY )) $(( CANVAS_CX + 3 )) $(( CANVAS_CY )); wait_for 0.4 "stroke"; dk_park; }

info "=== EDIT PATTERN: a drawer pattern as a page of its own ==="
dk_begin
wake_draw; key F3; dk_settle; pe_read
W0=$PE_W; H0=$PE_H
[[ "$PE_ON" == 0 ]] && pass "no session at the start (picture ${W0}x$H0)" || fail "start: $(pe_s)"

# -- 1. EDIT PATTERN... on bin 2 -------------------------------------------------------------
bin2_menu
if [[ -n "$FM_YEDIT" && "$FM_YEDIT" -gt 0 ]]; then pass "the bin menu has EDIT PATTERN..."; else fail "no EDIT PATTERN row (DRAWERFM yEdit '$FM_YEDIT')"; fi
click $(( FM_X + 20 )) "$FM_YEDIT"; wait_for 1.0 "the page opens"; dk_park; dk_settle; pe_read
[[ "$PE_ON $PE_SLOT $PE_TILE" == "1 2 1" ]] && pass "bin 2 opens as a page (${PE_W}x$PE_H), Tile Preview on" || fail "edit: $(pe_s)"
[[ "$PE_W" -lt "$W0" ]] && pass "the page is the pattern's size" || fail "page ${PE_W}x$PE_H (picture ${W0}x$H0)"
screenshot "pattern-edit-page"

# -- 2. DONE straight away -----------------------------------------------------------------
key question; wait_for 0.5 "Command palette"; type_text "Pattern: Done"; wait_for 0.3 "Filter"; key Return; wait_for 1.0 "done"
dk_park; dk_settle; pe_read
[[ "$PE_ON $PE_W $PE_H $PE_TILE" == "0 $W0 $H0 0" ]] && pass "DONE: the picture is back (${W0}x$H0, tile off)" || fail "done: $(pe_s)"
N1=$(ink_n 2)
if [[ -n "$(role_of 2)" && "$N1" -gt 0 ]]; then pass "bin 2 keeps its inks as a role map ($(role_of 2))"; else fail "bin 2 roles: $(pe_s)"; fi
assert_no_crash

# -- 3. a stroke of a palette colour, Ctrl+Enter --------------------------------------------
bin2_menu; click $(( FM_X + 20 )) "$FM_YEDIT"; wait_for 1.0 "the page opens"; dk_park; dk_settle; pe_read
[[ "$PE_ON" == 1 ]] && pass "edit again" || fail "edit again: $(pe_s)"
key grave; wait_for 0.1 "Pointer hidden"
stroke 4
screenshot "pattern-edit-stroke"
key ctrl+Return; wait_for 1.0 "Ctrl+Enter"; dk_park; dk_settle; pe_read
N2=$(ink_n 2)
[[ "$PE_ON" == 0 ]] && pass "Ctrl+Enter: DONE" || fail "Ctrl+Enter: $(pe_s)"
if [[ "$N2" -lt "$N1" ]]; then pass "the stroke's pixels are the pattern's own colour ($N1 -> $N2 ink pixels)"; else fail "ink pixels $N1 -> $N2 ($(role_of 2))"; fi

# -- 4. a stroke, then CANCEL ---------------------------------------------------------------
bin2_menu; click $(( FM_X + 20 )) "$FM_YEDIT"; wait_for 1.0 "the page opens"; dk_park; dk_settle
stroke 2
bin2_menu
if [[ -n "$FM_YCANCEL" && "$FM_YCANCEL" -gt 0 ]]; then pass "while editing, the bin menu has CANCEL"; else fail "no CANCEL row ('$FM_YCANCEL')"; fi
click $(( FM_X + 20 )) "$FM_YCANCEL"; wait_for 1.0 "cancel"; dk_park; dk_settle; pe_read
[[ "$PE_ON $PE_W $PE_H" == "0 $W0 $H0" ]] && pass "CANCEL: the picture is back" || fail "cancel: $(pe_s)"
[[ "$(ink_n 2)" == "$N2" ]] && pass "CANCEL: the bin is as it was ($N2 ink pixels)" || fail "after cancel: $(role_of 2), want $N2 ink pixels"

# -- 5. the menu bar chips: TILE off / on, AUTO INKS, DONE -------------------------------------
bin2_menu; click $(( FM_X + 20 )) "$FM_YEDIT"; wait_for 1.0 "the page opens"; dk_park; dk_settle; pe_read
if [[ "${PC_DONE:-0}" -gt 0 ]]; then pass "the menu bar shows the PATTERN chips"; else fail "no chips: $(pe_s)"; fi
click "$PC_TILE" 6; wait_for 0.5 "TILE"; dk_park; dk_settle; pe_read
[[ "$PE_TILE" == 0 ]] && pass "TILE chip: Tile Preview off" || fail "TILE: $(pe_s)"
click "$PC_TILE" 6; wait_for 0.5 "TILE"; dk_park; dk_settle; pe_read
[[ "$PE_TILE" == 1 ]] && pass "TILE chip: on again" || fail "TILE again: $(pe_s)"
FG0=$PE_FG
click "$PC_AUTO" 6; wait_for 0.5 "AUTO INKS"; dk_park; dk_settle; pe_read
[[ "$PE_ON" == 1 && -n "$PE_FG" ]] && pass "AUTO INKS: inks $FG0 -> $PE_FG / $PE_BG" || fail "AUTO INKS: $(pe_s)"
screenshot "pattern-edit-chips"
click "$PC_DONE" 6; wait_for 1.0 "DONE chip"; dk_park; dk_settle; pe_read
[[ "$PE_ON $PE_W $PE_H" == "0 $W0 $H0" ]] && pass "DONE chip: the picture is back" || fail "DONE chip: $(pe_s)"
[[ "$(ink_n 2)" -gt 0 ]] && pass "after AUTO INKS the bin still has inks ($(role_of 2))" || fail "after AUTO INKS: $(role_of 2)"

# -- 6. paint with it after the FG changed -------------------------------------------------
dl_read; click $(( DL_CX + DL_BW + ${DL_GX:-0} + DL_BW / 2 )) $(( DL_CY + DL_BH / 2 )); wait_for 0.4 "bin 2 picked"
chip 9
canvas_focus b; wait_for 0.3 "Brush"
drag $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 40 )) $(( CANVAS_CY + 20 )); wait_for 0.5 "pattern stroke"
dk_park
screenshot "pattern-edit-painted"
assert_no_crash
assert_window_exists
info "=== EDIT PATTERN PASSED ==="
