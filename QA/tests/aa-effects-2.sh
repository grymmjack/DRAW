#!/bin/bash
# =============================================================================
# aa-effects-2.sh - QA test: ANTI-ALIAS in the effect windows, the ones made of cells, dots and
#   blocks (see aa-effects.sh): the box starts as the AA button, on = in-between colors
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
AE_LIST="crystallize...|CRYSTALLIZE stained glass...|STAINED-GLASS mosaic / tessellate...|MOSAIC extrude...|EXTRUDE pointillize...|POINTILLIZE long shadow...|PERSPECTIVE-SHADOW"
source "$DRAW_ROOT/QA/tests/aa-effects.sh"
