#!/bin/bash
# =============================================================================
# fx-window-place-2.sh — QA test: the effect window (GUI/FX-WINDOW), part 2 of 3: what the
# preview shows is what OK makes, on a canvas bigger than the preview and a layer that was moved
# (it has an apron round it) - the textures, the reach of shadows, the middle of a twirl.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows: the preview is the result, part 2 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_place_start
fx_place \
    "grow / shrink...|GROW-SHRINK" \
    "long shadow...|PERSPECTIVE-SHADOW" \
    "marble...|MARBLE" \
    "weave...|WEAVE" \
    "diamond plate...|DIAMOND-PLATE" \
    "terrain...|TERRAIN" \
    "twirl...|TWIRL" \
    "mosaic / tessellate...|MOSAIC" \
    "render sky...|RENDER-SKY" \
    "wave / ripple...|WAVE" \
    "fire...|FIRE" \
    "vignette...|VIGNETTE" \
    "outer glow...|OUTER-GLOW"
assert_no_crash
fx_sweep_end
info "=== done ==="
