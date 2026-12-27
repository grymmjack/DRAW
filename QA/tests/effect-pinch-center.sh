#!/bin/bash
# =============================================================================
# effect-pinch-center.sh — QA test / regression guard
#
# CLICK-TO-SET-CENTER for Pinch / Bulge (added 2026-08-15). The effect used to
# always warp around the image centre. Now a click inside the loupe preview pane
# places the warp centre at that canvas point (FXW_pick_at /
# FXW_point&; the engine takes a centre param, -1 = image centre).
#
# The whole canvas has horizontal stripes (features everywhere); a click in the preview off its
# middle sets the center; round that canvas point the stripes must be displaced.
# effect-pinch.sh covers the default center.
#
# Pinch = open_effect 3 2.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================

info "=== Effect: Pinch Click-to-Centre Test ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"

canvas_focus b
wait_for 0.3 "Brush ready"

CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
click $(( 16 + 11*17 + 8 )) "$CHIP_Y" ; wait_for 0.2 "Green FG"
# Flood the whole canvas with horizontal stripes (thin brush) so wherever the
# loupe looks there are features to displace.
CW=${CANVAS_W:-320}
for dy in $(seq -90 10 90); do
    drag $(( CANVAS_CX - CW/2 )) $(( CANVAS_CY + dy )) $(( CANVAS_CX + CW/2 )) $(( CANVAS_CY + dy ))
done
key grave
wait_for 0.3 "Stripes drawn"
assert_no_crash


open_effect 3 2 ; wait_for 0.5 "Pinch dialog open"
screenshot "pinch-center-dialog"
# Click in the preview pane, off the split bar, to move the warp centre there.
fx_idle; fx_box PREVIEW; click $(( BX + BW * 3 / 10 )) $(( BY + BH * 4 / 10 )) ; wait_for 0.4 "Centre picked in preview"
screenshot "pinch-center-picked"
fx_idle; C="$(fx_v CENTER)"; [[ "$C" == *,* ]] && pass "the center is $C" || fail "no center picked"
key Escape; wait_for 0.4 "closed"
# Sample round that canvas point (zoom 1), before and after.
GX=$(( CANVAS_CX - CW / 2 + ${C%,*} - 30 )); GY=$(( CANVAS_CY - ${CANVAS_H:-200} / 2 + ${C#*,} - 30 )); GW=60; GH=60
park_mouse
snap_region "$GX" "$GY" "$GW" "$GH" "pinch-center-before"
BEFORE="$SNAP_RESULT"
open_effect 3 2 ; wait_for 0.5 "Pinch dialog open again"
fx_idle; fx_box PREVIEW; click $(( BX + BW * 3 / 10 )) $(( BY + BH * 4 / 10 )) ; wait_for 0.4 "the same point"
fx_idle; fx_is "$(fx_v CENTER)" "$C" "the same point"
key Return ; wait_for 0.7 "Applied (OK), dialog closed"; fx_closed
assert_no_crash

park_mouse
snap_region "$GX" "$GY" "$GW" "$GH" "pinch-center-after"
AFTER="$SNAP_RESULT"
screenshot "pinch-center-canvas-after"

assert_regions_differ "$BEFORE" "$AFTER" \
    "Pinch with a picked centre must displace the stripes near the picked point"
assert_no_crash
assert_window_exists
info "=== Effect: Pinch Click-to-Centre Test PASSED ==="
