#!/bin/bash
# =============================================================================
# fx-window-all-5.sh — QA test: every effect's window (GUI/FX-WINDOW), part 5 of 5: it opens
# from the command palette, has every control of its file (ASSETS/UI/effects) at its default,
# and the preview shows the effect.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows, part 5 of 5 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
fx_sweep \
    "marble...|marble" \
    "brick wall...|brick-wall" \
    "brushed metal...|brushed-metal" \
    "weave...|weave" \
    "ripples...|ripples" \
    "animal fur...|animal-fur" \
    "texture noise...|texture-noise" \
    "stone wall...|stone-wall" \
    "reptile skin...|reptile-skin" \
    "diamond plate...|diamond-plate" \
    "lightning...|lightning" \
    "remap to palette...|remap-to-palette"
assert_no_crash
fx_sweep_end
info "=== done ==="
