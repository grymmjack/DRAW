#!/bin/bash
# =============================================================================
# editbar-apron-ops-edge.sh — QA test: the Edit bar's Flip H / Flip V / Scale /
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
info "=== Edit bar ops keep apron art: the op pushes art past the edge ==="
# -- edge: the op pushes the art past the edge, and back --
start edge-small.png                            # 20x20 at x 300..319 -> 2x = 290..329
key m; wait_for 0.2 "marquee"
drag "$(sx 298)" "$(sy 88)" "$(sx 319)" "$(sy 111)"; wait_for 0.4 "select"
ebclick scale-up; ebclick scale-down
key Return; wait_for 0.4 "apply"; key ctrl+d; wait_for 0.3 "deselect"
move_layer -100
check "edge-scale-up-down" 400
start edge-tall.png                             # 20x60 at x 290..309 -> CW = 60x20, x 270..329
key m; wait_for 0.2 "marquee"
drag "$(sx 288)" "$(sy 68)" "$(sx 311)" "$(sy 131)"; wait_for 0.4 "select"
ebclick rotate-cw; ebclick rotate-ccw
key Return; wait_for 0.4 "apply"; key ctrl+d; wait_for 0.3 "deselect"
move_layer -100
check "edge-rotate-cw-ccw" 1200
# -- edge, no selection: the whole-layer op pushes it past the edge, and back --
start edge-small.png                            # 2x about the canvas centre: x 280..319 -> 440..479
key b; wait_for 0.2 "brush"
ebclick scale-up; ebclick scale-down
move_layer -100
check "edge-nosel-scale-up-down" 400
start edge-tall.png                             # CW about (160,100): x 290..309 -> y 230..249, past the bottom
key b; wait_for 0.2 "brush"
ebclick rotate-cw; ebclick rotate-ccw
move_layer -100
check "edge-nosel-rotate-cw-ccw" 1200
start edge-small.png                            # 2x alone: x 280..319 -> 440..479, all in the apron
key b; wait_for 0.2 "brush"
ebclick scale-up
move_layer -200                                 # -> 240..279: on the canvas, 40x40
check "edge-nosel-scale-up-move" 1600
start edge-tall.png                             # rotate, then Ctrl+Z: back as it was
key b; wait_for 0.2 "brush"
ebclick rotate-cw
key ctrl+z; wait_for 0.5 "undo"
move_layer -100
check "edge-nosel-rotate-undo" 1200
assert_no_crash
rm -rf "$EA_DIR"
