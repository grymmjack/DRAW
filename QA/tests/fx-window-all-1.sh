#!/bin/bash
# =============================================================================
# fx-window-all-1.sh — QA test: every effect's window (GUI/FX-WINDOW), part 1 of 5: it opens
# from the command palette, has every control of its file (ASSETS/UI/effects) at its default,
# and the preview shows the effect.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows, part 1 of 5 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
fx_sweep \
    "brightness/contrast...|brightness-contrast|same" \
    "hue/saturation...|hue-saturation|same" \
    "levels...|levels|same" \
    "color balance...|color-balance|same" \
    "blur...|blur" \
    "sharpen...|sharpen" \
    "posterize...|posterize" \
    "pixelate...|pixelate" \
    "remove background...|remove-background|same" \
    "threshold...|threshold" \
    "colorize...|colorize" \
    "glow...|glow" \
    "film grain...|film-grain" \
    "vignette...|vignette" \
    "gamma...|gamma|same"
assert_no_crash
fx_sweep_end
info "=== done ==="
