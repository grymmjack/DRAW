#!/bin/bash
# =============================================================================
# dock-small.sh — QA test: the small-window rule (DOCK_hide_for_width).
# Two 400px columns plus the toolbox leave the 958px window less than 160px of
# canvas. 2026-12-12 (Rick: a TEXTMODE column carried 807 px from a row was hidden
# whole and could not be brought back): a column set wider than its natural width
# gives that back first - Swatches (LEFT.1) stay, narrower; only a row still short
# hides a column (the outermost of the wider side, as before). Hiding the Preview
# (F4) frees the room and Swatches get their 400 px back. The arrangement is not
# changed either way.
# 2026-11-20: was layers (LEFT.1) + the edit bar (RIGHT.1, F5) - a column is capped
# at its panels' widest (DOCK_col_max_w%), so those two never reached 400 px and
# nothing was squeezed. Swatches and the Preview stretch (1200 / 600 px).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt DOCK_CUSTOM=1 SWATCHES_VISIBLE=1 DOCK_LEFT_1=WIDTH:400;swatches DOCK_LEFT_2=AUTO;toolbox|organizer|drawer DOCK_RIGHT_1=WIDTH:400;preview
# QA-DISPLAY-SCALE: 2   (sizes as DRAW draws them at DISPLAY_SCALE 2 - a Retina Mac run pins 1 until QB64-PE #789, and skips it)
# =============================================================================

source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Dock small window Test ==="
dk_begin
sw_col() { dk_p swatches; dk_slot "$P_SLOT"; dk_col "$S_COL"; }
sw_col
dk_scr
info "squeezed: swatches column w $C_W vis $C_VIS hid ${C_HID:-0}; canvas $CAN_LX..$CAN_RX"
(( C_VIS != 0 && ${C_HID:-0} == 0 && C_W > 0 && C_W < 400 )) && pass "squeezed: the Swatches column gives back width (400 -> $C_W px), not hidden" || fail "squeezed: swatches column w $C_W vis $C_VIS hid ${C_HID:-0}"
(( CAN_RX - CAN_LX + 1 >= 150 )) && pass "the canvas keeps its minimum ($(( CAN_RX - CAN_LX + 1 )) px)" || fail "canvas $CAN_LX..$CAN_RX"
W0=$C_W
screenshot "dock-small-squeezed"
canvas_focus
key F4
wait_for 0.6 "Preview hidden"
dk_park; dk_settle
sw_col
(( C_VIS != 0 && C_W == 400 )) && pass "with room again: its 400 px back ($W0 -> $C_W)" || fail "roomy: swatches column w $C_W vis $C_VIS"
screenshot "dock-small-roomy"
L1=$(grep -m1 '^DOCK_LEFT_1=' "$QA_CFG" | tr -d '\r')
if [[ -z "$L1" || "$L1" == *swatches* ]]; then
    pass "the rule did not change the arrangement (${L1:-unsaved})"
else
    fail "the arrangement changed (DOCK_LEFT_1='$L1')"
fi

assert_no_crash
assert_window_exists
info "=== Dock small window Test PASSED ==="
