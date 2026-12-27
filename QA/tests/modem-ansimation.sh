#!/bin/bash
# =============================================================================
# modem-ansimation.sh - QA test: an ansimation made elsewhere (cursor saved and put back over a line's
#   end, erase line, a clear in the middle, cursor up) plays from the file's own bytes in the MODEM
#   PREVIEW, and opens as the screen it ends with (INPUT/ANS-PARSE, native/ansi_play.h)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 MODEM_COMPRESSION=TRUE MODEM_LOOP=FALSE MODEM_CODE=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/modem-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== Modem preview: an ansimation from elsewhere ==="
A="${QA_TMP:-/tmp}/modem-anim-$$.ans"; P="${QA_TMP:-/tmp}/modem-anim-$$.png"
python3 - "$A" <<'PY'
import sys
E = b'\x1b['
def bar(n, c): return E + b'0;%dm' % c + b'\xdb' * n
a = b''
for r in range(4): # red | green, the line's end between them undone
    a += bar(40, 31) + E + b's\r\n' + E + b'u' + bar(40, 32)
a += bar(80, 35) + E + b'A' + E + b'40C' + E + b'K' + E + b'B'  # row 5: its right half erased
b = E + b'2J' + bar(80, 34) + bar(80, 36) + E + b'2A' + bar(10, 33)  # blue, cyan, then ten brown on the first
pause = (E + b's') * ((len(a) + 2000) // 3)
tail = len(a) + len(pause) - len(b)
open(sys.argv[1], 'wb').write(a + pause + b + (E + b's') * (tail // 3) + b' '[:0])
PY
DRAW_EXTRA_ARGS="$A"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash
bx_wait "THIS IS AN ANSIMATION"; screenshot "ansimation-offer"; bx_click B1; bx_gone; wait_for 1.0 "one page"; park_mouse; key Escape; wait_for 0.4 "not typing"
key KP_Decimal; md_wait "" 2; is "$(md_n 17)" 1 "ANSI"; is "$(md_n 3)" "$(stat -c %s "$A" 2>/dev/null || stat -f %z "$A")" "the file's own bytes"
key space; md_settle; md_seek 40; screenshot "modem-ansimation-first"
is "$(md_px 100 8) $(md_px 500 8)" "AA0000 00AA00" "the first row: red, green"
is "$(md_px 100 56) $(md_px 500 56)" "AA0000 00AA00" "the fourth row: red, green"
is "$(md_px 100 72) $(md_px 500 72)" "AA00AA 000000" "the fifth: its right half erased"
key End; md_settle; screenshot "modem-ansimation-last"
is "$(md_px 40 8) $(md_px 300 8) $(md_px 300 24)" "AA5500 0000AA 00AAAA" "after the clear: brown on blue, cyan"
is "$(md_px 100 56)" 000000 "nothing left of the first screen"
md_seek 40; is "$(md_px 100 8)" AA0000 "back again: the first screen"
key KP_Decimal; md_settle; is "$(md_l MODEM)" "" "Num . closes it"; assert_no_crash

info "--- the page ---"
draw_quit; draw_settle
timeout --foreground -k 5 60 "$DRAW_BIN" "$A" --export "$P" </dev/null >/dev/null 2>&1
px() { magick "$P" -format "%[hex:p{$1,$2}]" info: 2>/dev/null | cut -c1-6; }
is "$(px 40 8) $(px 300 8) $(px 300 24)" "AA5500 0000AA 00AAAA" "the page is the last screen"

info "--- as frames ---"
DRAW_EXTRA_ARGS="$A"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"
bx_wait "THIS IS AN ANSIMATION"; bx_click B0; bx_gone; wait_for 1.5 "IMPORT ANSIMATION"; screenshot "ansimation-import"
key Return Return; wait_for 2.0 "the frames"; screenshot "ansimation-frames"
X="$(cat "$DK_DUMP.ansimi" 2>/dev/null)"; [[ -n "$X" ]] && pass "frames came in: $(head -1 <<< "$X" | cut -c1-80)" || fail "no frames"
is "$(grep -c "^ANIM " "$DK_DUMP")" 1 "a document with frames"; assert_no_crash

info "--- more pauses than a sheet has frames ---"
draw_quit; draw_settle; python3 - "$A" <<'PY'
import sys
E = b'\x1b['
open(sys.argv[1], 'wb').write(b''.join(b'x' + (E + b's') * (60 if i % 10 == 9 else 3) for i in range(140)) + E + b'2J' + b'THE END OF IT ALL, AND A LAST WORD')
PY
DRAW_EXTRA_ARGS="$A"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"
bx_wait "THIS IS AN ANSIMATION"; key Return; bx_gone; wait_for 1.5 "IMPORT ANSIMATION"; screenshot "ansimation-joined"; key Return Return; wait_for 2.0 "the frames"
read -r _ N _ _ _ CUT <<< "$(head -1 "$DK_DUMP.ansimi" | tr -d "\r")"; (( N > 10 && N <= 50 && CUT == 0 )) && pass "140 pauses: joined to $N frames, none cut off" || fail "joined: $N frames, cut $CUT"
rm -f "$A" "$P"
