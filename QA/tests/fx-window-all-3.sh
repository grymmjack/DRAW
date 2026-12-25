#!/bin/bash
# =============================================================================
# fx-window-all-3.sh — QA test: every effect's window (GUI/FX-WINDOW), part 3 of 5: it opens
# from the command palette, has every control of its file (ASSETS/UI/effects) at its default,
# and the preview shows the effect.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows, part 3 of 5 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
fx_sweep \
    "twirl...|twirl" \
    "pinch / bulge...|pinch" \
    "kaleidoscope...|kaleidoscope" \
    "crystallize...|crystallize" \
    "stained glass...|stained-glass" \
    "mosaic / tessellate...|mosaic" \
    "extrude...|extrude" \
    "pointillize...|pointillize" \
    "wind...|wind" \
    "clouds...|clouds" \
    "lens flare...|lens-flare" \
    "terrain...|terrain" \
    "add noise...|add-noise" \
    "dust & scratches...|dust-scratches" \
    "render grid...|render-grid"
assert_no_crash
fx_sweep_end
info "=== done ==="
