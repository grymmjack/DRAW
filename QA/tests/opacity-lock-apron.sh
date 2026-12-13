#!/bin/bash
# =============================================================================
# opacity-lock-apron.sh - opacity lock on a layer an earlier Move promoted to an
# apron-extended buffer (canvas (x,y) = buffer (x+apronW, y+apronH) - gotcha #14).
#
# OPACITY_LOCK_allows_draw% (TOOLS/BRUSH.BM) read the lock pixel at raw canvas
# coords while every paint tool writes at +apron: on a moved layer the lock tested
# the transparent top-left of the buffer, so a locked layer took no paint at all
# (Rick 2026-12-13: "opacity lock doesn't seem to work").
#
#  - a stroke, then Move (whole layer) -> the layer is promoted
#  - lock the layer (click its lock icon), swap FG / BG (the QA cfg's BG is
#    transparent: the brush erases), stroke across the first stroke
#  - where the stroke was: it is erased; on transparent pixels: nothing changes
# =============================================================================

info "=== Opacity lock on an apron-promoted (moved) layer ==="

canvas_focus b
wait_for 0.3 "Brush ready"
key bracketright
key bracketright
key bracketright
wait_for 0.2 "Brush size"
key grave
wait_for 0.1 "Pointer hidden"

info "Draw a horizontal stroke, then move the layer (promotes the apron)"
drag $(( CANVAS_CX - 40 )) $CANVAS_CY $(( CANVAS_CX + 40 )) $CANVAS_CY
wait_for 0.3 "Stroke"
key v
wait_for 0.3 "Move tool (whole layer)"
drag $CANVAS_CX $CANVAS_CY $(( CANVAS_CX + 20 )) $CANVAS_CY
wait_for 0.5 "Moved right 20"
key b
wait_for 0.3 "Brush (commits the move)"
key grave
wait_for 0.1 "Pointer hidden"
assert_no_crash

LP_HEADER_H=16; LAYER_ENTRY_H=20
row_y() { echo $(( LP_Y + LP_HEADER_H + LAYER_ENTRY_H * ($1 - 1) + LAYER_ENTRY_H / 2 )); }   # 1 = top row

BOX=8
ON_X=$(( CANVAS_CX + 20 )); ON_Y=$CANVAS_CY            # on the (moved) stroke
OFF_X=$(( CANVAS_CX + 20 )); OFF_Y=$(( CANVAS_CY - 40 )) # transparent, on the new stroke's path
park_mouse
snap_region $(( ON_X - BOX/2 )) $(( ON_Y - BOX/2 )) $BOX $BOX "lock-on-before";   ON_BEFORE=$SNAP_RESULT
snap_region $(( OFF_X - BOX/2 )) $(( OFF_Y - BOX/2 )) $BOX $BOX "lock-off-before"; OFF_BEFORE=$SNAP_RESULT

info "Lock the layer's opacity, swap FG / BG, paint across the stroke"
click $(( LP_X + 18 )) "$(row_y 1)"; wait_for 0.3 "Lock opacity (layer 1)"
canvas_focus b
wait_for 0.2 "Brush"
key x
wait_for 0.2 "Swap FG / BG"
key grave
wait_for 0.1 "Pointer hidden"
drag $ON_X $(( CANVAS_CY - 60 )) $ON_X $(( CANVAS_CY + 60 ))
wait_for 0.4 "Locked stroke"
park_mouse
snap_canvas "lock-canvas-after"
snap_region $(( ON_X - BOX/2 )) $(( ON_Y - BOX/2 )) $BOX $BOX "lock-on-after"
assert_regions_differ "$ON_BEFORE" "$SNAP_RESULT" "a locked, moved layer takes the stroke where it has pixels (erased)"
snap_region $(( OFF_X - BOX/2 )) $(( OFF_Y - BOX/2 )) $BOX $BOX "lock-off-after"
assert_regions_same "$OFF_BEFORE" "$SNAP_RESULT" "a locked, moved layer takes no paint on its transparent pixels"

click $(( LP_X + 18 )) "$(row_y 1)"; wait_for 0.3 "Unlock opacity (layer 1)"
assert_no_crash
