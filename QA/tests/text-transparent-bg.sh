#!/bin/bash
# =============================================================================
# text-transparent-bg.sh — typed text takes no background while the BG swatch
# is transparent (the default, PALETTE_DEFAULT_BG_TRANSPARENT=TRUE).
#
# Found 2026-12-09 taking the 1.0 release screenshots: every typed character
# sat on an opaque black box. PAINT_BG_COLOR keeps its colour (black) while the
# swatch is transparent, and the Text tool stored it as each cell's BG without
# looking at PAL_BG_IS_TRANSPARENT (TOOLS/TEXT.BM TEXT_cell_bg now does).
#
#   * Open SAMPLES/TRON-GRID.png, add a layer, FG white, fill it, snap a region.
#   * Type white text there (FG white): with no cell BG it is white on white,
#     so the region must be unchanged; with the bug it shows black boxes.
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)

info "=== Text: no background box under a transparent BG swatch ==="

# as found: a picture opened first (opening one leaves PAINT_BG_COLOR opaque
# black while the swatch stays transparent), then the text on a new layer
draw_quit
draw_settle
DRAW_EXTRA_ARGS="$DRAW_ROOT/SAMPLES/TRON-GRID.png"
draw_launch 15
wait_for 1.5 "picture loaded"
assert_no_crash
key ctrl+shift+n ; wait_for 0.6 "new layer"
canvas_focus b
wait_for 0.3 "Brush ready"
# FG white: the QA FG is black, and black text on a black fill hides a black
# box (the first version of this test passed on the broken build). ANSI32 chip
# 31 is #ffffff; chip geometry as in image-adj-full.sh (from the render code).
PAL_CHIP_W=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16)
PAL_CHIP_H=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
PAL_STRIP_Y=$(( VIEWPORT_H - STATUS_H - (PAL_CHIP_H + 1 + 3) ))
click $(( 16 + 31 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) $(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 ))
wait_for 0.3 "FG white"
key f ; wait_for 0.4 "Fill tool"
click "$CANVAS_CX" "$CANVAS_CY" ; wait_for 0.6 "Filled white"
key grave ; wait_for 0.2 "pointer hidden"
assert_no_crash

WX=$(( CANVAS_CX - 50 )); WY=$(( CANVAS_CY - 14 )); WW=100; WH=32
park_mouse
snap_region "$WX" "$WY" "$WW" "$WH" "text-bg-before"
BEFORE="$SNAP_RESULT"
# the layer panel's top rows (docked left, 16 px header + 20 px rows): a text
# layer row must appear - so the region check below is not passing on no text
snap_region 0 16 120 40 "text-bg-layers-before"
LBEFORE="$SNAP_RESULT"

key t ; wait_for 0.5 "Text tool"
click "$CANVAS_CX" "$CANVAS_CY" ; wait_for 0.3 "Editing started"
type_text "WHITE"
wait_for 0.4 "Typed"
key Escape ; wait_for 0.5 "Text committed (text layer)"
key grave ; wait_for 0.2 "pointer hidden"
park_mouse
snap_region "$WX" "$WY" "$WW" "$WH" "text-bg-after"
AFTER="$SNAP_RESULT"
snap_region 0 16 120 40 "text-bg-layers-after"
LAFTER="$SNAP_RESULT"
screenshot "text-transparent-bg"

assert_regions_differ "$LBEFORE" "$LAFTER" "typing made a text layer (a new row in the layer panel)"
assert_regions_same "$BEFORE" "$AFTER" "white text on white with a transparent BG swatch leaves no box behind the characters" 40
assert_no_crash
assert_window_exists
info "=== text transparent BG done ==="
