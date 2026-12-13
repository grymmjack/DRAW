#!/bin/bash
# =============================================================================
# apron-outline-after-move.sh — 1 px OUTLINES and CLIPPED shapes land on the canvas
# after a Move has promoted the layer to an apron-extended buffer.
#
# Companion to apron-fill-after-move.sh (the filled shapes). Found 2026-12-09: with
# Antialias off the rectangle outline (LINE B), the ellipse outline
# (ELLIPSE_plot_outline), the polygon / bezier edges (LINE) and the rectangle inside
# a selection (RECT_draw_clipped_*) wrote raw canvas coords into the promoted buffer
# (canvas (x, y) is buffer (x + apronW, y + apronH)), so they landed in the apron
# border, off the canvas. They now offset by the apron (RECT_apron, LINE_OX / OY).
# Also the 1 px ellipse RINGS and rect DIVIDER lines (modifier arrows while dragging), and
# FILL ADJUST's writes (paint mode / custom brush tiles / dither: GUI/FILL-ADJ).
# QA-OPTIONS: ANTIALIAS=FALSE
# =============================================================================

info "=== Outlines + clipped shapes land on the canvas after a Move promotes the apron ==="

canvas_focus b
wait_for 0.3 "Brush ready"
key bracketright
key bracketright
key bracketright
wait_for 0.2 "Brush size"
key grave
wait_for 0.1 "Pointer hidden"

# -- Draw content spanning the canvas so a move pushes some of it off-edge --
info "Draw content"
drag $(( CANVAS_CX - 40 )) $CANVAS_CY $(( CANVAS_CX + 40 )) $CANVAS_CY
wait_for 0.3 "Stroke"

# -- Select all, then Move the content far to the right (past the edge -> promote) --
info "Select all + move content past the right edge (promotes the apron)"
key ctrl+a
wait_for 0.5 "Select all"
key v
wait_for 0.3 "Move tool"
drag $CANVAS_CX $CANVAS_CY $(( CANVAS_CX + 120 )) $CANVAS_CY
wait_for 0.5 "Moved right past the edge"
assert_no_crash

# -- Commit the move (tool switch) and deselect; layer STAYS promoted (the shape
#    tools are apron-allowed, so they do not demote it). --
key b
wait_for 0.3 "Brush (commits move)"
key ctrl+d
wait_for 0.2 "Deselect"
key grave
wait_for 0.1 "Pointer hidden"

# back to a 1 px brush: a thicker one strokes outlines with LINE_draw_brushed (apron-aware
# already) - the 1 px LINE / PSET paths are the ones under test
key bracketleft
key bracketleft
key bracketleft
wait_for 0.2 "Brush size 1"

info "Rectangle OUTLINE (1 px, a raw LINE B) on the promoted layer"
key r
wait_for 0.3 "Rect tool"
RX=$(( CANVAS_CX - 38 )) ; RY=$(( CANVAS_CY - 28 ))
park_mouse
snap_region $(( RX - 14 )) $(( RY - 12 )) 32 28 "apron-outline-rect-before"
BEFORE="$SNAP_RESULT"
drag $(( RX - 10 )) $(( RY - 8 )) $(( RX + 10 )) $(( RY + 8 ))
wait_for 0.4 "Rect drawn"
park_mouse
snap_region $(( RX - 14 )) $(( RY - 12 )) 32 28 "apron-outline-rect-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "rectangle OUTLINE lands on the canvas after a Move promotes the apron"
assert_no_crash

info "Ellipse OUTLINE (ELLIPSE_plot_outline) on the promoted layer"
key c
wait_for 0.3 "Ellipse tool"
EX=$(( CANVAS_CX - 38 )) ; EY=$(( CANVAS_CY + 24 ))
park_mouse
snap_region $(( EX - 15 )) $(( EY - 13 )) 34 28 "apron-outline-ellipse-before"
BEFORE="$SNAP_RESULT"
drag $(( EX - 11 )) $(( EY - 9 )) $(( EX + 11 )) $(( EY + 9 ))
wait_for 0.4 "Ellipse drawn"
park_mouse
snap_region $(( EX - 15 )) $(( EY - 13 )) 34 28 "apron-outline-ellipse-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "ellipse OUTLINE lands on the canvas after a Move promotes the apron"
assert_no_crash

# (weak: the old build passed this one too - the open polygon's live preview alone
#  changes the region; the rect / ellipse / clipped cases are the real checks)
info "Polygon OUTLINE (1 px edges) on the promoted layer"
key p
wait_for 0.3 "Polygon tool"
PSX=$(( CANVAS_CX + 8 )) ; PSY=$(( CANVAS_CY - 20 ))
park_mouse
snap_region $(( PSX - 20 )) $(( PSY - 6 )) 40 38 "apron-outline-poly-before"
BEFORE="$SNAP_RESULT"
click $PSX $PSY
wait_for 0.2 "poly v1"
click $(( PSX + 15 )) $(( PSY + 26 ))
wait_for 0.2 "poly v2"
click $(( PSX - 15 )) $(( PSY + 26 ))
wait_for 0.2 "poly v3"
key Return
wait_for 0.5 "poly commit"
park_mouse
snap_region $(( PSX - 20 )) $(( PSY - 6 )) 40 38 "apron-outline-poly-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "polygon OUTLINE lands on the canvas after a Move promotes the apron"
assert_no_crash

info "Filled rectangle INSIDE A SELECTION (RECT_draw_clipped_filled) on the promoted layer"
SX=$(( CANVAS_CX + 8 )) ; SY=$(( CANVAS_CY + 30 ))
key m
wait_for 0.3 "Marquee"
drag $(( SX - 14 )) $(( SY - 10 )) $(( SX + 14 )) $(( SY + 10 ))
wait_for 0.4 "selected"
key shift+r
wait_for 0.3 "Filled rect tool"
park_mouse
snap_region $(( SX - 10 )) $(( SY - 6 )) 20 12 "apron-clipped-rect-before"
BEFORE="$SNAP_RESULT"
drag $(( SX - 8 )) $(( SY - 5 )) $(( SX + 8 )) $(( SY + 5 ))
wait_for 0.4 "Clipped rect drawn"
park_mouse
snap_region $(( SX - 10 )) $(( SY - 6 )) 20 12 "apron-clipped-rect-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "a filled rectangle inside a selection lands on the canvas after a Move promotes the apron"
key ctrl+d
wait_for 0.2 "Deselect"

# -- Modifiers (arrows while dragging): 1 px rings / divider lines on the promoted layer.
#    Drawn inside the earlier outlines; only the middle is snapped, where nothing but
#    the inner rings / the divider can land.
info "Ellipse with RINGS (Down while dragging) inside the rectangle outline"
key c
wait_for 0.3 "Ellipse tool"
park_mouse
snap_region $(( RX - 5 )) $(( RY - 4 )) 10 8 "apron-rings-before"
BEFORE="$SNAP_RESULT"
mouse_down $(( RX - 9 )) $(( RY - 7 ))
hover $(( RX )) $(( RY )); hover $(( RX + 9 )) $(( RY + 7 )); wait_for 0.3 "dragging"
key Down; key Down; wait_for 0.3 "2 rings"
hover $(( RX + 9 )) $(( RY + 8 )); wait_for 0.2 "move"
mouse_up; wait_for 0.6 "ellipse + rings committed"
park_mouse
snap_region $(( RX - 5 )) $(( RY - 4 )) 10 8 "apron-rings-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "an ellipse's inner RINGS land on the canvas after a Move promotes the apron"
assert_no_crash

info "Rectangle with a DIVIDER (Right while dragging) across the ellipse outline"
key r
wait_for 0.3 "Rect tool"
park_mouse
snap_region $(( EX - 1 )) $(( EY - 4 )) 3 8 "apron-divider-before"
BEFORE="$SNAP_RESULT"
mouse_down $(( EX - 16 )) $(( EY - 12 ))
hover $(( EX )) $(( EY )); hover $(( EX + 16 )) $(( EY + 12 )); wait_for 0.3 "dragging"
key Right; wait_for 0.3 "1 divider"
hover $(( EX + 16 )) $(( EY + 13 )); wait_for 0.2 "move"
mouse_up; wait_for 0.6 "rect + divider committed"
park_mouse
snap_region $(( EX - 1 )) $(( EY - 4 )) 3 8 "apron-divider-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "a rectangle's DIVIDER lines land on the canvas after a Move promotes the apron"
assert_no_crash

info "Gradient fill through FILL ADJUST (F2 gradient, F8 adjust, Enter) on the promoted layer"
key F2; wait_for 0.3 "gradient paint mode"
key F8; wait_for 0.3 "Fill Adjust on"
key shift+r
wait_for 0.3 "Filled rect tool"
park_mouse
snap_region $(( SX - 10 )) $(( SY - 6 )) 20 12 "apron-filladj-before"
BEFORE="$SNAP_RESULT"
drag $(( SX - 12 )) $(( SY - 8 )) $(( SX + 12 )) $(( SY + 8 ))
wait_for 0.6 "adjusting"
key Return; wait_for 0.6 "Fill Adjust committed"
park_mouse
snap_region $(( SX - 10 )) $(( SY - 6 )) 20 12 "apron-filladj-after"
assert_regions_differ "$BEFORE" "$SNAP_RESULT" "a gradient fill through Fill Adjust lands on the canvas after a Move promotes the apron"
assert_no_crash

screenshot "apron-outline-after-move"
assert_no_crash
assert_window_exists
info "=== apron outlines test COMPLETE ==="
