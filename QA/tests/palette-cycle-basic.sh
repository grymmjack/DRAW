#!/bin/bash
# =============================================================================
# palette-cycle-basic.sh — QA test: palette color cycling end to end
#
# Fills the canvas with palette chip #2, marks chips 2-5 in Color Ops,
# creates a cycle range from the marked chips (command palette), then:
#   Shift+Tab ON  -> the canvas animates (two snaps a beat apart differ, and
#                    differ from the uncycled art)
#   Shift+Tab OFF -> the canvas shows the true colors again (== before)
#   Ctrl+Z        -> the range is gone: Shift+Tab no longer animates
#
# Snaps meant to catch motion are 0.15 s apart on purpose: a 4-color range at
# 10 steps/s repeats every 0.4 s, so snaps ~0.4 s apart can land on the same
# frame of the loop and look "identical" (also at 12/15 steps/s after Ctrl+Wheel).
# =============================================================================

info "=== Palette Cycle Basic Test ==="
canvas_focus b
wait_for 0.3 "Canvas focused, brush tool"
key grave
wait_for 0.1 "Pointer arrow hidden"

# -- Geometry (see palette-ops-color-edit.sh for the derivation) --
ORG_TOP=$(( TOOLBAR_H + 1 ))
ORG_COLW=$(( 11 * TOOLBAR_SCALE ))
ORG_ROW0=$(( 10 * TOOLBAR_SCALE ))
ORG_SP=$(( 1 * TOOLBAR_SCALE ))
ORG_COL0_CX=$(( TB_X + 1 + ORG_COLW / 2 ))
PALOPS_BTN_Y=$(( ORG_TOP + ORG_ROW0 + ORG_SP + ORG_ROW0 / 2 ))
CHIP_W=${PALETTE_CHIP_WIDTH:-16}
chip_x() { echo $(( 16 + $1 * (CHIP_W + 1) + CHIP_W / 2 )); }
CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
ART_X=$(( CANVAS_CX - 60 )); ART_Y=$(( CANVAS_CY - 40 ))

# -- FG = chip #2, flood-fill the (transparent) canvas with it: one click,
#    deterministic (a rect drag occasionally lands before the tool switch) --
info "FG = chip 2, fill the canvas"
park_mouse
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-empty"
EMPTY="$SNAP_RESULT"
click $(chip_x 2) $CHIP_Y
wait_for 0.2 "FG picked"
key f
wait_for 0.3 "Fill tool"
click $CANVAS_CX $CANVAS_CY
wait_for 0.5 "Canvas filled"
assert_no_crash

park_mouse
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-art"
ART="$SNAP_RESULT"
assert_regions_differ "$EMPTY" "$ART" "Setup: the canvas must be filled with chip 2"

# -- Color Ops: mark chips 2..5, range from marked --
info "Color Ops: mark chips 2-5"
click $ORG_COL0_CX $PALOPS_BTN_Y
wait_for 0.4 "Color Ops active"
for i in 2 3 4 5; do right_click $(chip_x $i) $CHIP_Y; wait_for 0.15 "mark chip $i"; done
park_mouse
info "Range from marked chips (command palette)"
key question
wait_for 0.4 "Command palette open"
type_text "range from marked"
wait_for 0.3 "Filtered"
key Return
wait_for 0.4 "Range added"
assert_no_crash

# -- Cycling on: the art animates --
info "Shift+Tab: cycling ON"
park_mouse
with_mods shift key Tab
wait_for 0.25 "Cycling"
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-on-a"
ON_A="$SNAP_RESULT"
# up to 4 tries: one snap takes ~1.5 s on a busy Xvfb, so two snaps can fall a
# whole number of loops of the 0.4 s range apart and catch the same colors
# (this check failed every run that way, 2026-11-07..15; see palette-cycle-gestures)
for i in 1 2 3 4; do
    wait_for "0.$(( 5 + i * 10 ))" "a few steps later" # (each gap a step longer: even gaps of 0.4 s saw one picture four times)
    snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-on-b$i"
    ON_B="$SNAP_RESULT"
    [[ "$(magick compare -metric AE "$ON_A" "$ON_B" null: 2>&1 | cut -d' ' -f1)" == 0 ]] || break
done
screenshot "cyc-on"
assert_regions_differ "$ON_A" "$ON_B" "Cycling must animate the canvas"

# -- Cycling off: true colors --
info "Shift+Tab: cycling OFF"
with_mods shift key Tab
wait_for 0.3 "Cycling off"
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-off"
OFF="$SNAP_RESULT"
assert_regions_same "$ART" "$OFF" "Cycling off must restore the true colors"

# -- Undo the range: cycling no longer animates --
info "Ctrl+Z removes the range"
key ctrl+z
wait_for 0.3 "Undone"
with_mods shift key Tab
wait_for 0.25 "Cycling on (no ranges)"
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-undo-a"
U_A="$SNAP_RESULT"
wait_for 0.15 "later"
snap_region $(( ART_X + 10 )) $(( ART_Y + 10 )) 100 60 "cyc-undo-b"
U_B="$SNAP_RESULT"
assert_regions_same "$U_A" "$U_B" "After undoing the range nothing cycles"
with_mods shift key Tab
wait_for 0.2 "Cycling off"

assert_no_crash
assert_window_exists
info "=== Palette Cycle Basic Test PASSED ==="
