#!/bin/bash
# =============================================================================
# fx-window-all-2.sh — QA test: every effect's window (GUI/FX-WINDOW), part 2 of 5: it opens
# from the command palette, has every control of its file (ASSETS/UI/effects) at its default,
# and the preview shows the effect.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows, part 2 of 5 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
fx_sweep \
    "outline / stroke...|outline" \
    "edge detect...|edge-detect" \
    "gradient map...|gradient-map" \
    "grow / shrink...|grow-shrink" \
    "chromatic aberration...|chromatic-aberration" \
    "emboss...|emboss" \
    "solarize...|solarize" \
    "duotone / tritone...|duotone" \
    "drop shadow...|drop-shadow" \
    "long shadow...|perspective-shadow" \
    "bevel...|bevel" \
    "outer glow...|outer-glow" \
    "inner glow...|inner-glow" \
    "chrome / metallic...|chrome" \
    "wave / ripple...|wave"
assert_no_crash
fx_sweep_end
info "=== done ==="
