#!/bin/bash
# =============================================================================
# fx-window-all-4.sh — QA test: every effect's window (GUI/FX-WINDOW), part 4 of 5: it opens
# from the command palette, has every control of its file (ASSETS/UI/effects) at its default,
# and the preview shows the effect.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect windows, part 4 of 5 ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
fx_sweep \
    "render sky...|render-sky" \
    "backlight...|backlight" \
    "corona...|corona" \
    "cutout...|cutout" \
    "motion trail...|motion-trail" \
    "rust...|rust" \
    "snow...|snow" \
    "fire...|fire" \
    "smoke...|smoke" \
    "icicles...|icicles" \
    "drip...|drip" \
    "glass...|glass" \
    "electrify...|electrify" \
    "water drops...|water-drops" \
    "wood...|wood"
assert_no_crash
fx_sweep_end
info "=== done ==="
