#!/bin/bash
# =============================================================================
# color-balance-preserve-blacks.sh — QA test / regression guard
#
# Color Balance dialog "Preserve Blacks" toggle: when ON, pure-black (0,0,0)
# pixels are left untouched while other pixels get the channel shift.
# (Added 2026-08-14.)
#
# Draws a blue stroke + a black stroke, shifts RED up with Preserve Blacks ON,
# and asserts the black stroke stays black while the blue stroke changes.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== Color Balance Preserve Blacks Test ==="

canvas_focus b
wait_for 0.3 "Brush ready"
for n in 1 2 3 4 5 6; do key bracketright; done
wait_for 0.2 "Brush enlarged"

CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
click $(( 16 + 2*17 + 8 )) "$CHIP_Y" ; wait_for 0.2 "Blue"
drag $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX + 80 )) $(( CANVAS_CY - 30 ))
click $(( 16 + 0*17 + 8 )) "$CHIP_Y" ; wait_for 0.2 "Black"
drag $(( CANVAS_CX - 80 )) $(( CANVAS_CY + 30 )) $(( CANVAS_CX + 80 )) $(( CANVAS_CY + 30 ))
key grave
wait_for 0.3 "Content drawn"
assert_no_crash

# Tight CORE sample of the black stroke (drawn at CANVAS_CY+30, ~7px tall). The
# old 120x16 band caught the stroke's AA edges + rounded ends + surrounding canvas,
# which shift and lifted the mean to ~16; the pure-black core stays 0.
BLK_X=$(( CANVAS_CX - 40 )); BLK_Y=$(( CANVAS_CY + 28 )); BLK_W=80; BLK_H=4
BLU_X=$(( CANVAS_CX - 60 )); BLU_Y=$(( CANVAS_CY - 38 )); BLU_W=120; BLU_H=16

park_mouse
snap_region "$BLU_X" "$BLU_Y" "$BLU_W" "$BLU_H" "cbpb-blue-before"
BLUE_BEFORE="$SNAP_RESULT"

# Open Color Balance, enable Preserve Blacks, shift RED up, apply.
fx_open "Color Balance" COLOR-BALANCE
fx_reset
fx_click CBPRESERVEBLACKS
fx_type REDSHIFT 120
fx_read
[[ "$(fx_v REDSHIFT)" == 120 && "$(fx_v CBPRESERVEBLACKS)" != 0 ]] && pass "the window: RED 120, PRESERVE BLACKS ticked" || fail "RED '$(fx_v REDSHIFT)', PRESERVE BLACKS '$(fx_v CBPRESERVEBLACKS)'"
screenshot "cbpb-dialog"
fx_click OK; wait_for 0.5 "applied"
assert_no_crash

park_mouse
snap_region "$BLK_X" "$BLK_Y" "$BLK_W" "$BLK_H" "cbpb-black-after"
BLACK_AFTER="$SNAP_RESULT"
BMEAN=$(identify -format '%[fx:int(mean*255)]' "$BLACK_AFTER" 2>/dev/null)
info "  [black mean after RED shift w/ preserve] ${BMEAN:-?}"

snap_region "$BLU_X" "$BLU_Y" "$BLU_W" "$BLU_H" "cbpb-blue-after"
BLUE_AFTER="$SNAP_RESULT"
screenshot "cbpb-canvas-after"

assert_regions_differ "$BLUE_BEFORE" "$BLUE_AFTER" "RED shift should change the blue stroke"
if [[ "${BMEAN:-99}" -le 8 ]] 2>/dev/null; then
    pass "Preserve Blacks kept the black stroke black (mean ${BMEAN})"
else
    fail "Preserve Blacks failed — black stroke tinted (mean ${BMEAN})"
fi

assert_no_crash
assert_window_exists
info "=== Color Balance Preserve Blacks Test PASSED ==="
