#!/bin/bash
# =============================================================================
# editbar-apron-ops-sel.sh — QA test: the Edit bar's Flip H / Flip V / Scale /
# Rotate keep art that reaches into the apron (BUGS.md 2026-11-15)
#
# An Edit bar op and its inverse run (Flip H twice, Flip V twice, Rotate CW then
# CCW, Scale 2x then -50%) on art at the canvas's right edge, then the art is
# moved back onto the canvas and its red area counted: it must all be there.
#
#  straddle  - a 40x40 square moved half past the edge (the layer is promoted),
#              no selection
#  sel       - the same, with a selection drawn round the whole square, the
#              apron half included
#  edge      - art on the canvas by the edge, a selection round it; the op
#              itself pushes it past the edge (2x of a 20x20, CW of a 20x60)
#  edge-nosel - the same with no selection: the whole layer turns / doubles
#              about the canvas centre. This is what lost art: the layer's
#              buffer was the canvas, so what went past the edge was cut (a 90
#              degree turn of a 320x200 layer, a 2x). Now the layer is promoted
#              into the apron first, as a Move does.
#
# Dump: VIEW zoom offX offY tool | CVORG x y | BTN editbar i kind id name x y w h
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-COV-AS: editbar-apron-ops   (split from it: its coverage until the map is rebuilt)
# QA-TIMEOUT: 600 (split in three 2026-12-17; Windows took ~729 s for the whole)
# =============================================================================
source "$DRAW_ROOT/QA/editbar-apron-lib.sh"
info "=== Edit bar ops keep apron art: a selection into the apron ==="
# -- sel: a selection round the whole square, apron half included --
for op in "flip-h flip-h" "flip-v flip-v" "rotate-cw rotate-ccw" "scale-up scale-down"; do
    set -- $op
    start square.png; move_layer 160
    key m; wait_for 0.2 "marquee"
    drag "$(sx 290)" "$(sy 70)" "$(sx 350)" "$(sy 130)"; wait_for 0.4 "select into the apron"
    ebclick "$1"; ebclick "$2"
    key Return; wait_for 0.4 "apply"; key ctrl+d; wait_for 0.3 "deselect"
    move_layer -160
    check "sel-$1-$2" 1600
done

assert_no_crash
rm -rf "$EA_DIR"
