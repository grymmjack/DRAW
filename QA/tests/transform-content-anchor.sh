#!/bin/bash
# =============================================================================
# transform-content-anchor.sh - the whole-layer FLIP / SCALE / ROTATE keys turn
# the art about the centre of its own non-transparent pixels, not the layer's
# (Rick 2026-12-13: "when i scale up, the content goes off the screen").
#
# A mark up-left of the canvas centre: before, Scale 2x (PgUp) about the buffer's
# centre threw it twice as far up-left, Flip H (Home) mirrored it to the right
# of the centre and Rotate 90 (>) swung it to another quarter. Now each keeps it
# where it was: the box at the mark is not blank, the mirror spot stays blank.
# Then Scale -50% (PgDn) undoes the 2x where it was, and Ctrl+Z steps back.
# =============================================================================

info "=== Whole-layer transforms about the content's centre ==="

canvas_focus b
wait_for 0.3 "Brush ready"
key bracketright
key bracketright
wait_for 0.2 "Brush size"
key grave
wait_for 0.1 "Pointer hidden"

BOX=36
MX=$(( CANVAS_CX - 70 )); MY=$(( CANVAS_CY - 40 ))   # the mark
RX=$(( CANVAS_CX + 70 )); RY=$(( CANVAS_CY - 40 ))   # its mirror about the canvas centre (Flip H, old)
FX=$(( CANVAS_CX - 140 )); FY=$(( CANVAS_CY - 80 ))  # where 2x about the canvas centre threw it (old)
snap_at() { snap_region $(( $1 - BOX/2 )) $(( $2 - BOX/2 )) $BOX $BOX "$3"; }

park_mouse
snap_at $MX $MY "anchor-mark-blank";   BLANK_M="$SNAP_RESULT"
snap_at $RX $RY "anchor-mirror-blank"; BLANK_R="$SNAP_RESULT"
snap_at $FX $FY "anchor-far-blank";    BLANK_F="$SNAP_RESULT"

info "Draw an L-shaped mark up-left of the centre"
drag $(( MX - 6 )) $(( MY - 6 )) $(( MX - 6 )) $(( MY + 6 ))
wait_for 0.25 "stroke 1"
drag $(( MX - 6 )) $(( MY + 6 )) $(( MX + 6 )) $(( MY + 6 ))
wait_for 0.25 "stroke 2"
park_mouse
snap_at $MX $MY "anchor-mark-drawn"; DRAWN="$SNAP_RESULT"
assert_regions_differ "$BLANK_M" "$DRAWN" "the mark was painted"

info "Flip H (Home): the mark flips where it is"
key Home
wait_for 0.6 "Flip H"
park_mouse
snap_at $MX $MY "anchor-flip-mark";   FLIP_M="$SNAP_RESULT"
snap_at $RX $RY "anchor-flip-mirror"; FLIP_R="$SNAP_RESULT"
assert_regions_differ "$BLANK_M" "$FLIP_M" "after Flip H the mark is still at its spot"
assert_regions_differ "$DRAWN" "$FLIP_M" "and it is mirrored (the L faces the other way)"
assert_regions_same  "$BLANK_R" "$FLIP_R" "nothing landed at the mirror spot across the canvas centre"
key Home
wait_for 0.6 "Flip H back"

info "Scale 2x (PgUp): the mark grows about its own centre"
key Prior
wait_for 0.8 "Scale 2x"
park_mouse
snap_at $MX $MY "anchor-2x-mark"; UP_M="$SNAP_RESULT"
snap_at $FX $FY "anchor-2x-far";  UP_F="$SNAP_RESULT"
assert_regions_differ "$BLANK_M" "$UP_M" "after Scale 2x the mark is still at its spot"
assert_regions_differ "$DRAWN" "$UP_M" "and it is bigger"
assert_regions_same  "$BLANK_F" "$UP_F" "it was not thrown away from the canvas centre"

info "Scale -50% (PgDn): back to its size, where it was"
key Next
wait_for 0.8 "Scale -50%"
park_mouse
snap_at $MX $MY "anchor-half-mark"; HALF_M="$SNAP_RESULT"
assert_regions_same "$DRAWN" "$HALF_M" "2x then -50% gives the mark back as drawn, in place"

info "Rotate 90 CW (>): the mark turns where it is"
key greater
wait_for 0.8 "Rotate CW"
park_mouse
snap_at $MX $MY "anchor-rot-mark"; ROT_M="$SNAP_RESULT"
assert_regions_differ "$BLANK_M" "$ROT_M" "after Rotate 90 the mark is still at its spot"
assert_regions_differ "$DRAWN" "$ROT_M" "and it is turned"
key less
wait_for 0.8 "Rotate CCW"
park_mouse
snap_at $MX $MY "anchor-rot-back"; BACK_M="$SNAP_RESULT"
assert_regions_same "$DRAWN" "$BACK_M" "Rotate CW then CCW gives the mark back in place"

info "Undo steps back through them"
key ctrl+z
wait_for 0.5 "Undo CCW"
key ctrl+z
wait_for 0.5 "Undo CW"
park_mouse
snap_at $MX $MY "anchor-undo"; UNDO_M="$SNAP_RESULT"
assert_regions_same "$DRAWN" "$UNDO_M" "undoing both turns leaves the mark as drawn"

assert_no_crash
screenshot "transform-content-anchor"
