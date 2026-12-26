#!/bin/bash
# =============================================================================
# posterize-dither-color.sh — QA test / regression guard
#
# Posterize with a dither mode enabled must preserve COLOUR. The dither routines
# used to reduce every pixel to 1-bit grayscale (black/white); they now dither
# per-channel to the posterize level count. (Fixed 2026-08-14.)
#
# Draws cyan/gray/magenta strokes, applies Posterize + Ordered-2x2 dither, and
# asserts the result still contains many colours (not the ~2 of a B/W collapse).
# The old code physically could not exceed 2 colours from the dither, so the
# > 6 threshold is a hard guard.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== Posterize + Dither Colour Test ==="

canvas_focus b
wait_for 0.3 "Brush ready"
for n in 1 2 3 4 5 6; do key bracketright; done
wait_for 0.2 "Brush enlarged"

# Three strokes in three palette colours (chip centre: x = 16 + i*17 + 8).
CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
click $(( 16 + 5*17 + 8 ))  "$CHIP_Y" ; wait_for 0.2 "Colour 1"
drag $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 40 )) $(( CANVAS_CX + 80 )) $(( CANVAS_CY - 40 ))
click $(( 16 + 15*17 + 8 )) "$CHIP_Y" ; wait_for 0.2 "Colour 2"
drag $(( CANVAS_CX - 80 )) "$CANVAS_CY" $(( CANVAS_CX + 80 )) "$CANVAS_CY"
click $(( 16 + 25*17 + 8 )) "$CHIP_Y" ; wait_for 0.2 "Colour 3"
drag $(( CANVAS_CX - 80 )) $(( CANVAS_CY + 40 )) $(( CANVAS_CX + 80 )) $(( CANVAS_CY + 40 ))
key grave
wait_for 0.3 "Content drawn"
assert_no_crash

STRIP_X=$(( CANVAS_CX - 90 )); STRIP_Y=$(( CANVAS_CY - 55 )); STRIP_W=180; STRIP_H=110

# Open Posterize, turn on a dither mode, and apply.
fx_open "Posterize" POSTERIZE
fx_reset
fx_click DITHER          # the list opens; Down = the first algorithm after OFF
key Down; wait_for 0.2 "the first algorithm"
key Return; wait_for 0.4 "picked"; fx_idle; fx_read
[[ -n "$(fx_v DITHER)" && "$(fx_v DITHER)" != -1 ]] && pass "DITHER is on ($(fx_v DITHER))" || fail "DITHER is still '$(fx_v DITHER)'"
screenshot "posterize-dither-window"
fx_click OK; wait_for 0.5 "applied"
assert_no_crash

park_mouse
snap_region "$STRIP_X" "$STRIP_Y" "$STRIP_W" "$STRIP_H" "posterize-dither-result"
RESULT_IMG="$SNAP_RESULT"
NCOLOURS=$(identify -format %k "$RESULT_IMG" 2>/dev/null)
info "  [colours] unique colours after posterize+dither: ${NCOLOURS:-?}"
screenshot "posterize-dither-canvas"

# Chromatic colours (max - min channel > 40): the old 1-bit dither left none (B/W + the
# grey checkerboard). 2026-11-20: the "> 6 unique" guard failed on a CORRECT result -
# cyan and grey land exactly on posterize levels (no dither there), so the strip holds
# checker 2 + cyan + grey + the dithered purple's 2 = 6.
NCHROMA=$(magick "$RESULT_IMG" -alpha off -depth 8 -unique-colors txt:- 2>/dev/null | sed -n 's/^[0-9]*,[0-9]*: *(\([0-9]*\),\([0-9]*\),\([0-9]*\).*/\1 \2 \3/p' | awk '{ mx = $1; mn = $1; for (i = 2; i <= 3; i++) { if ($i > mx) mx = $i; if ($i < mn) mn = $i }; if (mx - mn > 40) n++ } END { print n + 0 }')
info "  [colours] chromatic colours: ${NCHROMA:-?}"
if [[ "${NCHROMA:-0}" -ge 2 ]] 2>/dev/null; then
    pass "Posterize+dither preserved colour (${NCHROMA} chromatic of ${NCOLOURS} unique colours)"
else
    fail "Posterize+dither collapsed to ~B/W (${NCHROMA:-?} chromatic colours of ${NCOLOURS:-?}, expected >= 2)"
fi

assert_no_crash
assert_window_exists
info "=== Posterize + Dither Colour Test PASSED ==="
