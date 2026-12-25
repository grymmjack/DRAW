#!/bin/bash
# =============================================================================
# fx-window-place-1.sh — QA test: the effect window (GUI/FX-WINDOW), part 1 of 3: what the
# preview shows is what OK makes, on a canvas bigger than the preview and a layer that was moved
# (it has an apron round it) - the textures, the reach of shadows, the middle of a twirl.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows: the preview is the result, part 1 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_place_start
fx_place \
    "outline / stroke...|OUTLINE" \
    "bevel...|BEVEL" \
    "wood...|WOOD" \
    "brushed metal...|BRUSHED-METAL" \
    "reptile skin...|REPTILE-SKIN" \
    "clouds...|CLOUDS" \
    "sharpen...|SHARPEN" \
    "kaleidoscope...|KALEIDOSCOPE" \
    "chrome / metallic...|CHROME" \
    "wind...|WIND" \
    "backlight...|BACKLIGHT" \
    "glass...|GLASS" \
    "inner glow...|INNER-GLOW"
assert_no_crash
fx_sweep_end
info "=== done ==="
