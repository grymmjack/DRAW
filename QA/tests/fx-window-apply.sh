#!/bin/bash
# =============================================================================
# fx-window-apply.sh — QA test: the effect window (GUI/FX-WINDOW), what OK does.
#   what the preview shows is what the layer becomes; one undo step; Ctrl+F does it again
#   with no window (BLUR's used to open); several layers at once are one undo step.
#   The values used last and the presets: fx-window-presets.sh.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder of its own: no values used before)
# =============================================================================
info "=== Effect window: OK ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_own_data
RX=60; ry() { echo $(( 16 + $1 * 20 + 10 )); }
CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
spot() { park_mouse; wait_for 0.4 "drawn"; snap_region $(( CANVAS_CX - 70 )) $(( CANVAS_CY - 50 )) 140 100 "$1"; }
paint() {
    canvas_focus b
    for n in 1 2 3 4 5 6; do key bracketright; done
    click $(( 16 + 5 * 17 + 8 )) "$CHIP_Y"; wait_for 0.3 "Cyan"
    drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.3 "a line"
}
fx_low() { # LABEL: the preview below its captions, clear of the line at either end -> SNAP_RESULT
    fx_box PREVIEW; snap_region $(( BX + 12 )) $(( BY + 16 )) $(( BW - 24 )) $(( BH - 20 )) "$1"
}
fx_line() { # PCT: the yellow line dragged there
    fx_box PREVIEW; local s; s=$(fx_f FXWR 5)
    local a=$(( BX + BW * s / 100 )) b=$(( BX + BW * $1 / 100 ))
    (( a >= BX + BW )) && a=$(( BX + BW - 1 )); (( b >= BX + BW )) && b=$(( BX + BW - 1 ))
    drag $a $(( BY + BH / 4 )) $b $(( BY + BH / 4 )); wait_for 0.3 "line"; fx_idle
}
paint; spot "fxa-start"; START="$SNAP_RESULT"
fx_doc; H0=$H_CUR

# --- BLUR: OK = what the preview showed ---
fx_open "blur..." BLUR
fx_type RADIUS 9; fx_line 0; fx_low "fxa-after"; SHOWN="$SNAP_RESULT"
fx_click OK; fx_read; fx_is "$FX_ON" 0 "OK closes it"
fx_doc; fx_is "$H_CUR" $(( H0 + 1 )) "one undo step"
spot "fxa-blur1"; ONE="$SNAP_RESULT"; assert_regions_differ "$START" "$ONE" "the layer is blurred"
fx_open "blur..." BLUR
fx_is "$(fx_v RADIUS) $(sed -n 's/^FXWP //p' <<< "$FX")" "9 *LAST" "opens with the values used last"
fx_line 100; fx_low "fxa-before"; assert_regions_same "$SHOWN" "$SNAP_RESULT" "the layer is what the preview showed"
fx_type RADIUS 20; key Escape; wait_for 0.4 "Esc"

# (the layer has half-transparent pixels now: the other two on it)
shown() { # WORDS ID NAME VALUE
    fx_open "$1" "$2"; fx_type "$3" "$4"; fx_line 0; fx_low "fxa-s-$2"; local a="$SNAP_RESULT"
    fx_click OK; wait_for 0.4 "applied"
    fx_open "$1" "$2"; fx_line 100; fx_low "fxa-l-$2"
    assert_regions_same "$a" "$SNAP_RESULT" "$2: the layer is what the preview showed"
    key Escape; wait_for 0.4 "Esc"; key ctrl+z; wait_for 0.4 "undo"
}
shown "brightness/contrast" BRIGHTNESS-CONTRAST BRIGHTNESS -40
shown "drop shadow" DROP-SHADOW DISTANCE 14

# --- Ctrl+F: again, no window ---
fx_open "blur..." BLUR; fx_click OK; wait_for 0.4 "applied"; key ctrl+z; wait_for 0.4 "undo" # (BLUR is the last effect again)
key ctrl+f; wait_for 0.8 "Ctrl+F"; fx_read
fx_is "$FX_ON" 0 "Ctrl+F: no window"
fx_doc; fx_is "$H_CUR" $(( H0 + 2 )) "Ctrl+F: one more step"
spot "fxa-blur2"; assert_regions_differ "$ONE" "$SNAP_RESULT" "blurred again"
key ctrl+z; wait_for 0.4 "undo"; spot "fxa-undo1"; assert_regions_same "$ONE" "$SNAP_RESULT" "Ctrl+Z: once blurred"
key ctrl+z; wait_for 0.4 "undo"; spot "fxa-undo2"; assert_regions_same "$START" "$SNAP_RESULT" "Ctrl+Z: as at the start"

# --- two layers, one step ---
key ctrl+shift+d; wait_for 0.6 "a second layer"
click $RX $(ry 0); wait_for 0.35 "first"; ctrl_click $RX $(ry 1); wait_for 0.4 "and second"
fx_doc; H1=$H_CUR
fx_open "brightness/contrast" BRIGHTNESS-CONTRAST; fx_type BRIGHTNESS -60; fx_click OK; wait_for 0.6 "applied"
spot "fxa-two"; TWO="$SNAP_RESULT"; assert_regions_differ "$START" "$TWO" "both layers darker"
key ctrl+z; wait_for 0.5 "undo"; spot "fxa-two-undo"; assert_regions_same "$START" "$SNAP_RESULT" "one Ctrl+Z takes both back"
fx_doc; fx_is "$H_CUR" "$H1" "it was one step"

assert_no_crash
fx_own_data_end
info "=== done ==="
