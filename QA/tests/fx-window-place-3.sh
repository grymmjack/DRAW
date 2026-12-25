#!/bin/bash
# =============================================================================
# fx-window-place-3.sh — QA test: the effect window (GUI/FX-WINDOW), part 3 of 3: what the
# preview shows is what OK makes, on a canvas bigger than the preview and a layer that was moved
# (it has an apron round it) - the textures, the reach of shadows, the middle of a twirl.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows: the preview is the result, part 3 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_place_start
fx_place \
    "emboss...|EMBOSS" \
    "motion trail...|MOTION-TRAIL" \
    "brick wall...|BRICK-WALL" \
    "stone wall...|STONE-WALL" \
    "rust...|RUST" \
    "glow...|GLOW" \
    "pinch / bulge...|PINCH" \
    "lens flare...|LENS-FLARE" \
    "render grid...|RENDER-GRID" \
    "extrude...|EXTRUDE" \
    "snow...|SNOW" \
    "pixelate...|PIXELATE"
assert_no_crash
fx_sweep_end
info "=== done ==="
