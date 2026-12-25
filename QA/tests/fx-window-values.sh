#!/bin/bash
# =============================================================================
# fx-window-values.sh — QA test: the effect window (GUI/FX-WINDOW), its values and preview:
# BLUR, BRIGHTNESS / CONTRAST and DROP SHADOW.
#   slider, typed number (one out of range = the nearest in it), a double-click on the name
#   and RESET back to the default; TYPE's radio shows / hides ANGLE; the dial; a hand-typed
#   color stays, USE BG takes it back; MIX AND BLEND folded until it is opened, MIX 0 = the
#   picture as it was; zoom by button and wheel, dragging the picture and the yellow line,
#   BEFORE while it is held; Esc = nothing changed.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder of its own: no values used before)
# =============================================================================
info "=== Effect window: values and preview ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_own_data
canvas_focus b
for n in 1 2 3 4 5 6; do key bracketright; done
click $(( 16 + 5 * 17 + 8 )) $(( VIEWPORT_H - STATUS_H - 6 )); wait_for 0.3 "Cyan"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.3 "a line"
fx_doc; H0=$H_CNT

fx_half() { # LABEL: the preview's right half, below its captions, clear of the line -> SNAP_RESULT
    fx_box PREVIEW; snap_region $(( BX + BW / 2 + 8 )) $(( BY + 16 )) $(( BW / 2 - 12 )) $(( BH - 20 )) "$1"
}

# --- BLUR ---
fx_open "blur..." BLUR
fx_is "$(fx_v BLURTYPE) $(fx_v RADIUS) $(fx_v BANGLE) $(fx_v MIX) $(fx_v BLEND)" "0 3 0 100 NORMAL" "opens with the defaults"
fx_is "$(sed -n 's/^FXWP //p' <<< "$FX")" "*DEFAULT" "PRESET names them"
fx_box BANGLE && fail "ANGLE shows with TYPE BOX" || pass "no ANGLE with TYPE BOX"
fx_half "fxv-blur-1"; A="$SNAP_RESULT"; N0=$(fx_f FXWR 1)
fx_slide RADIUS 50; V=$(fx_v RADIUS)
(( V > 80 && V < 120 )) && pass "the slider: RADIUS $V" || fail "slider: RADIUS $V"
fx_half "fxv-blur-2"; B="$SNAP_RESULT"
assert_regions_differ "$A" "$B" "the preview is blurred more"
(( $(fx_f FXWR 1) > N0 )) && pass "it was drawn again" || fail "drawn $(fx_f FXWR 1), was $N0"
fx_type RADIUS 12; fx_is "$(fx_v RADIUS)" 12 "a typed number"
fx_type RADIUS 999; fx_is "$(fx_v RADIUS)" 200 "typed 999: the most there is"
fx_dbl L_RADIUS; fx_is "$(fx_v RADIUS)" 3 "a double-click on the name: the default"
fx_half "fxv-blur-3"; assert_regions_same "$A" "$SNAP_RESULT" "the preview as at first"
fx_click BLURTYPE2; fx_is "$(fx_v BLURTYPE)" 2 "TYPE MOTION"
if fx_box D_BANGLE; then
    pass "ANGLE and its dial show"
    click $(( BX + BW / 2 )) $(( BY + 2 )); wait_for 0.3 "dial"; fx_idle
    V=$(fx_v BANGLE); (( V > 80 && V < 100 )) && pass "the dial, up: ANGLE $V" || fail "dial: ANGLE $V"
else fail "no dial"; fi
fx_click RESET; fx_is "$(fx_v BLURTYPE) $(fx_v RADIUS) $(fx_v BANGLE)" "0 3 0" "RESET"

# --- the preview ---
Z=$(fx_f FXWR 4); fx_click ZIN; Z2=$(fx_f FXWR 4)
(( Z2 > Z )) && pass "+ : $Z % -> $Z2 %" || fail "+ : $Z -> $Z2"
fx_click ZOUT; fx_is "$(fx_f FXWR 4)" "$Z" "- : back"
fx_box PREVIEW; scroll_up $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"; fx_idle
(( $(fx_f FXWR 4) > Z )) && pass "the wheel: $(fx_f FXWR 4) %" || fail "wheel: $(fx_f FXWR 4) %"
X0=$(fx_f FXWX 1)
fx_box PREVIEW; drag $(( BX + BW * 3 / 4 )) $(( BY + BH / 4 )) $(( BX + BW * 3 / 4 - 20 )) $(( BY + BH / 4 )); wait_for 0.3 "dragged"; fx_idle
(( $(fx_f FXWX 1) > X0 )) && pass "dragging the picture moves it ($X0 -> $(fx_f FXWX 1))" || fail "pan: $X0 -> $(fx_f FXWX 1)"
S0=$(fx_f FXWR 5)
fx_box PREVIEW; drag $(( BX + BW * S0 / 100 )) $(( BY + BH / 4 )) $(( BX + BW / 5 )) $(( BY + BH / 4 )); wait_for 0.3 "line"; fx_idle
V=$(fx_f FXWR 5); (( V >= 17 && V <= 23 )) && pass "the yellow line: $S0 % -> $V %" || fail "line: $S0 -> $V"
fx_box BEFORE; mouse_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "held"; fx_read
fx_is "$(fx_f FXWR 6)" 1 "BEFORE held"
mouse_up; wait_for 0.3 "let go"; fx_read
fx_is "$(fx_f FXWR 6)" 0 "BEFORE let go"
key Escape; wait_for 0.4 "Esc"; fx_read; fx_is "$FX_ON" 0 "Esc closes it"
fx_doc; fx_is "$H_CNT" "$H0" "Esc: no undo step"

# --- BRIGHTNESS / CONTRAST: the check box, MIX AND BLEND ---
fx_open "brightness/contrast" BRIGHTNESS-CONTRAST
fx_half "fxv-br-1"; A="$SNAP_RESULT"
fx_slide BRIGHTNESS 20; (( $(fx_v BRIGHTNESS) < -40 )) && pass "BRIGHTNESS $(fx_v BRIGHTNESS)" || fail "BRIGHTNESS $(fx_v BRIGHTNESS)"
fx_click PRESERVEBLACKS; [[ "$(fx_v PRESERVEBLACKS)" != 0 ]] && pass "PRESERVE BLACKS on" || fail "PRESERVE BLACKS still off"
fx_box MIX && fail "MIX shows before it is opened" || pass "MIX AND BLEND is folded away"
fx_half "fxv-br-2"; assert_regions_differ "$A" "$SNAP_RESULT" "the preview is darker"
fx_click MIXFOLD; fx_box MIX && pass "opened: MIX" || fail "MIXFOLD: no MIX"
screenshot "fxv-mix"
fx_type MIX 0; fx_half "fxv-br-3"; assert_regions_same "$A" "$SNAP_RESULT" "MIX 0: the picture as it was"
fx_type MIX 100; fx_click BLEND; wait_for 0.3 "list"; key Down; key Down; key Return; wait_for 0.4 "picked"; fx_read
[[ "$(fx_v BLEND)" != NORMAL && -n "$(fx_v BLEND)" ]] && pass "BLEND $(fx_v BLEND)" || fail "BLEND $(fx_v BLEND)"
[[ "$FX_ON" == 1 ]] && pass "Enter in the list only picks" || fail "Enter in the list closed the window"
key Escape; wait_for 0.4 "Esc"

# --- DROP SHADOW: the color ---
fx_open "drop shadow" DROP-SHADOW
fx_is "$(fx_v COLOR)" BG "COLOR starts as BG"
if fx_box COLOR; then
    # (the hex field right of the swatch)
    click $(( BX + BW - 20 )) $(( BY + BH / 2 )); wait_for 0.3 "hex field"; key ctrl+a; type_text "#00FF00"; key Tab; wait_for 0.4 "typed"; fx_idle
    fx_is "$(fx_v COLOR)" "#00FF00" "a color typed in"
    screenshot "fxv-color"
    fx_click USE_COLOR; fx_is "$(fx_v COLOR)" BG "USE BG"
else fail "no COLOR"; fi
key Escape; wait_for 0.4 "Esc"
fx_doc; fx_is "$H_CNT" "$H0" "nothing changed in the document"
assert_no_crash
fx_own_data_end
info "=== done ==="
