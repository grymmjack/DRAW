#!/bin/bash
# =============================================================================
# fx-window-big.sh — QA test: the effect window (GUI/FX-WINDOW) on a big canvas (800 x 600),
# where the preview works on the part in view only: SPIN and ZOOM still turn round the
# canvas's middle with the layer's strength - what it shows is what OK makes -, and it
# zooms out below 100 %.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a canvas of its own)
# =============================================================================
info "=== Effect window: a big canvas ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=800 --new-set HEIGHT=600"
fx_own_data
half() { fx_box PREVIEW; snap_region $(( BX + $2 )) $(( BY + 16 )) $(( BW / 2 - 20 )) $(( BH - 20 )) "$1"; }
canvas_focus b
for n in 1 2 3 4 5 6; do key bracketright; done
drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX + 80 )) $(( CANVAS_CY + 20 )); wait_for 0.3 "a line"
for t in 3 4; do
    fx_open "blur..." BLUR; fx_click BLURTYPE$t; fx_type RADIUS 100
    fx_is "$(fx_f FXWR 3)" 0 "TYPE $t: the preview is a part of the canvas"
    # the picture dragged to the left: the part's middle is not the canvas's any more
    fx_box PREVIEW; drag $(( BX + BW * 3 / 4 )) $(( BY + BH / 4 )) $(( BX + BW * 3 / 4 - 60 )) $(( BY + BH / 4 - 20 )); wait_for 0.3 "moved"; fx_idle
    X=$(fx_f FXWX 1); half "fxb-shown-$t" $(( BW / 2 + 10 )); SHOWN="$SNAP_RESULT"
    fx_click OK; wait_for 0.5 "applied"; fx_closed
    fx_open "blur..." BLUR
    fx_box PREVIEW; drag $(( BX + BW * 3 / 4 )) $(( BY + BH / 4 )) $(( BX + BW * 3 / 4 - 60 )) $(( BY + BH / 4 - 20 )); wait_for 0.3 "moved"; fx_idle
    fx_is "$(fx_f FXWX 1)" "$X" "the same part"
    fx_box PREVIEW; drag $(( BX + BW / 2 )) $(( BY + BH / 4 )) $(( BX + BW - 1 )) $(( BY + BH / 4 )); wait_for 0.3 "line"; fx_idle
    screenshot "fxb-$t"; half "fxb-layer-$t" $(( BW / 2 + 10 ))
    assert_regions_same "$SHOWN" "$SNAP_RESULT" "TYPE $t: the layer is what the preview showed"
    (( t == 3 )) && { fx_click ZOUT; wait_real 1 "drawn"; fx_idle; fx_is "$(fx_f FXWR 4)" 50 "- : 50 %"; }
    key Escape; wait_for 0.4 "Esc"; key ctrl+z; wait_for 0.4 "undo"
done
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
info "=== done ==="
