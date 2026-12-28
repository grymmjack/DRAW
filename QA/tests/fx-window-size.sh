#!/bin/bash
# =============================================================================
# fx-window-size.sh - the built-in effects' window can be sized (Rick 2026-12-27: "Resizable
# windows for effects sounds good")
#   1. the corner makes it bigger: the preview gets most of it, the sliders some; the right edge
#      only changes the width; a slider, the yellow line and OK still work there
#   2. never smaller than its own size
#   3. closed and opened again: the size it was left in, for another effect too, also after a
#      restart; REMAP TO PALETTE: its rows keep their width, the preview gets the rest
# Dump <dump>.fxw: FXWW w h (dialog px), FXWB WINDOW x y w h (viewport px)
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
. "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== The effect window: its size ==="
P="$(mktemp -d /tmp/draw-qa-fxz-XXXXXX)"
magick -size 200x140 gradient:'#f0c060'-'#203070' PNG32:"$P/pic.png"
DRAW_EXTRA_ARGS="$P/pic.png"; fx_own_data
rd() { fx_idle; W=$(fx_f FXWW 1); H=$(fx_f FXWW 2); fx_box PREVIEW; PW=$BW; PH=$BH; fx_box WINDOW; X=$BX; Y=$BY; VW=$BW; VH=$BH; }
near() { (( ${1:-0} - ${2:-0} <= $3 && ${2:-0} - ${1:-0} <= $3 )); }
corner() { drag $(( X + VW - 3 )) $(( Y + VH - 3 )) $(( X + VW - 3 + $1 )) $(( Y + VH - 3 + $2 )); wait_for 0.4 "$3"; rd; }
shut() { key Escape; fx_closed; }

fx_open "brightness" BRIGHTNESS-CONTRAST || { return 0 2>/dev/null || exit 0; }
rd; W0=$W; H0=$H; PW0=$PW; PH0=$PH; N=$(sed -n 's/^FXWV \([A-Z]*\)=.*/\1/p' <<< "$FX" | head -1); fx_box "$N"; SW0=$BW
corner 70 40 "bigger"
(( W > W0 && H > H0 && PW > PW0 + 40 && PH > PH0 + 25 )) && pass "the corner: $W0 x $H0 -> $W x $H, the preview $PW0 x $PH0 -> $PW x $PH" || fail "the corner: $W x $H, preview $PW x $PH (was $W0 x $H0, $PW0 x $PH0)"
fx_box "$N"; (( BW > SW0 + 8 )) && pass "$N's slider is longer: $SW0 -> $BW" || fail "$N's slider: $SW0 -> $BW"
screenshot "fxsize-bigger"
V0="$(fx_v "$N")"; fx_slide "$N" 80; [[ "$(fx_v "$N")" != "$V0" ]] && pass "the slider works there: $V0 -> $(fx_v "$N")" || fail "the slider: still $V0"
fx_box PREVIEW; drag $(( BX + BW / 2 )) $(( BY + BH / 2 )) $(( BX + BW / 5 )) $(( BY + BH / 2 )); wait_for 0.3 "the line"; fx_idle
near "$(fx_f FXWR 5)" 20 4 && pass "the yellow line went to $(fx_f FXWR 5) %" || fail "the yellow line: $(fx_f FXWR 5) %"
rd; W1=$W; H1=$H
drag $(( X + VW - 2 )) $(( Y + VH / 2 )) $(( X + VW - 2 - 20 )) $(( Y + VH / 2 + 30 )); wait_for 0.4 "narrower"; rd
(( W < W1 )) && [[ $H == $H1 ]] && pass "the right edge: only the width ($W1 -> $W)" || fail "the right edge: $W x $H (was $W1 x $H1)"
W1=$W; fx_click OK; fx_closed

info "--- another effect, after a restart, REMAP TO PALETTE"
fx_open "gamma" GAMMA; rd; near $W $W1 2 && near $H $H1 2 && pass "another effect has it: $W x $H" || fail "another effect: $W x $H, left at $W1 x $H1"
shut; fx_again; fx_open "gamma" GAMMA; rd; near $W $W1 2 && near $H $H1 2 && pass "after a restart: $W x $H" || fail "after a restart: $W x $H, left at $W1 x $H1"
corner -400 -300 "as small as it goes"; [[ "$W $H" == "$W0 $H0" ]] && pass "never under its own size: $W x $H" || fail "smallest: $W x $H, wanted $W0 x $H0"
[[ "$PW $PH" == "$PW0 $PH0" ]] && pass "laid out as before" || fail "its preview: $PW x $PH, was $PW0 x $PH0"
shut
fx_open "remap to palette" REMAP-TO-PALETTE; rd; W2=$W; PW2=$PW; fx_box PAIRS; RW=$BW; (( W2 >= W0 )) && pass "REMAP TO PALETTE at its own size: $W x $H" || fail "REMAP TO PALETTE: $W x $H"
corner 40 20 "bigger"; fx_box PAIRS; near $BW $RW 1 && (( PW > PW2 + 30 )) && pass "its rows keep their width, the preview $PW2 -> $PW" || fail "rows $RW -> $BW, preview $PW2 -> $PW"
screenshot "fxsize-remap"; shut
assert_no_crash; fx_own_data_end
[[ "$P" == /tmp/draw-qa-fxz-* ]] && rm -rf "$P"
