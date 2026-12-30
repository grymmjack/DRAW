#!/bin/bash
# =============================================================================
# modem-view.sh - QA test: VIEW > MODEM PREVIEW / Num . (TOOLS/MODEM, native/modem.h): a RIP layer
#   and an ANSI picture come in at a modem's speed; play, pause, step, seek, speed, compression,
#   the code strip, scrolling text art, a picture too big to send says why
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 MODEM_COMPRESSION=TRUE MODEM_LOOP=FALSE MODEM_CODE=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/modem-lib.sh"
info "=== Modem preview ==="
R="${QA_TMP:-/tmp}/modem-$$.rip"; A="${QA_TMP:-/tmp}/modem-$$.ans"
{ printf '!|*|1K|S0104|B0000HRAH\r\n!|c0F|L00000A0A|c0E|L0A0A1E0A\r\n'; for i in 1 2 3 4 5 6 7 8; do printf '!|c0%s|L0%s0%sGK0%s|@2020%sTEXT\r\n' $i $i $i $i $i; done; for i in $(seq 1 60); do printf '!|c0E|L000A0A1E0A|c0C|L000B0A1E0B\r\n'; done; printf '!|#|#|#\r\n'; } > "$R"
python3 - "$A" <<'PY'
import sys
o = b''.join(b'\x1b[0;3%d;44m' % (1 + r % 7) + (b'ROW %02d ' % (r + 1)) * 11 + b'\r\n' for r in range(40))
open(sys.argv[1], 'wb').write(o)
PY
DRAW_EXTRA_ARGS="--rip $R"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; park_mouse
key KP_Decimal; md_wait "$(md_n 3) -gt 0" 2 >/dev/null; screenshot "modem-rip-playing"
[[ -n "$(md_l MODEM)" ]] && pass "Num . opens it" || { fail "Num . did not open it"; return 0 2>/dev/null || exit 0; }
is "$(md_n 1)" -1 "it plays"; is "$(md_n 10)" 0 "no code while it plays"; is "$(md_n 17)" 5 "RIPscrip"
B0=$(md_n 2); sleep 0.6; B1=$(md_n 2); (( B1 > B0 )) && pass "bytes come in ($B0 -> $B1)" || fail "stuck at $B0"
key space; md_settle; is "$(md_n 1)" 0 "SPACE: paused"; is "$(md_n 10)" -1 "paused: the code shows"
B0=$(md_n 2); sleep 0.5; is "$(md_n 2)" "$B0" "and nothing comes in"; screenshot "modem-rip-paused"
key Home; md_settle; is "$(md_n 2) $(md_n 4)" "0 0" "HOME: nothing yet"
is "$(md_px 60 6)" 000000 "a black screen"
key Right; key Right; key Right; key Right; md_settle; is "$(md_n 4)" 4 "RIGHT four times: four commands"
C="$(md_px 60 6)"; [[ "$C" == AA0000 ]] && pass "the red bar is there" || fail "the bar: $C"
key Left; md_settle; is "$(md_n 4)" 3 "LEFT: one back"; is "$(md_px 60 6)" 000000 "and it is gone"
key End; md_settle; is "$(md_n 2)" "$(md_n 3)" "END: all of it"; screenshot "modem-rip-done"
md_seek 50; H=$(( $(md_n 3) / 2 )); D=$(( $(md_n 2) - H )); (( D > -4 && D < 4 )) && pass "the bar: half of it" || fail "the bar: $(md_n 2) of $(md_n 3)"
key Up; md_settle; is "$(md_n 6)" 4800 "UP: faster"; is "$(md_l MODEMS)" "*640 CHARACTERS A SECOND" "with compression 640 a second"
key z; md_settle; is "$(md_l MODEMS)" "*480 CHARACTERS A SECOND" "Z: 480 without"; key z; key Down; md_settle; is "$(md_n 6)" 2400 "DOWN: slower"
md_press SPEED; screenshot "modem-speeds"; md_press LIST2; is "$(md_n 6)" 300 "the list: 300"
md_press LOOP; is "$(md_n 8)" -1 "LOOP"; md_press LOOP; md_press CODE; is "$(md_n 9)" -1 "CODE"; md_press PLAY; is "$(md_n 1) $(md_n 10)" "-1 -1" "plays with the code"; md_press CODE
Z=$(md_n 12); scroll_up 400 200; md_settle; (( $(md_n 12) > Z )) && pass "the wheel zooms" || fail "zoom $Z -> $(md_n 12)"
key KP_Decimal; md_settle; is "$(md_l MODEM)" "" "Num . closes it"; assert_no_crash

info "--- text art ---"
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$A"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; park_mouse
key Escape; wait_for 0.4 "not typing"
key KP_Decimal; md_wait "$(md_n 3) -gt 0" 2 >/dev/null; is "$(md_n 6)" 300 "the speed used last"; is "$(md_n 17)" 1 "ANSI"
key End; md_settle; H=$(md_n 16); W=$(md_n 15); screenshot "modem-ansi-end"
md_press WHOLE; is "$(md_n 11)" -1 "WHOLE"; (( $(md_n 16) * W * 10 > H * $(md_n 15) * 14 )) && pass "all 40 rows, not 25" || fail "WHOLE: $(md_n 15) x $(md_n 16), was $W x $H"; screenshot "modem-ansi-whole"
key w; key Home; for i in 1 2 3; do key Right; done; md_settle; is "$(md_n 4)" 3 "three steps: three rows"; screenshot "modem-ansi-steps"
md_press CLOSE; is "$(md_l MODEM)" "" "CLOSE"; assert_no_crash

info "--- too big to send ---"
draw_quit; draw_settle; magick -size 700x500 xc:red "PNG32:${QA_TMP:-/tmp}/modem-$$.png"; DRAW_EXTRA_ARGS="${QA_TMP:-/tmp}/modem-$$.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; park_mouse; key KP_Decimal; wait_for 0.6 "Num ."; is "$(md_l MODEM)" "" "a 700 x 500 picture: no modem"; [[ -n "$(md_l ANIMFS)" ]] && pass "it is shown full screen as it is" || fail "nothing opened"; key m; wait_for 0.5 "M"; screenshot "modem-why-not"; is "$(md_l MODEM)" "" "M there: it says why"; key Escape; wait_for 0.4 "closed"; is "$(md_l ANIMFS)" "" "Esc closes it"
assert_no_crash
rm -f "$R" "$A" "${QA_TMP:-/tmp}/modem-$$.png"
