#!/bin/bash
# =============================================================================
# textmode-save.sh — QA test: File > Save writes text art from a TEXTMODE layer
# (R4-47, Rick 2026-12-08: "can we also save text art from textmode layers via
# file save").
#
#   1 an .ans opened, a letter typed, Ctrl+S: the .ans itself is written back
#     (the letter in it, a SAUCE record) - no .draw beside it, sidecar or not
#   2 a .txt the same: plain text back (no escape codes, no SAUCE)
#   3 an .xb: written back as XBIN (palette, font, cells, SAUCE) and it reopens
#   4 Save As with a .bin name (the current layer not being edited): Binary Text
#
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE SAVE_DRAW_SIDECAR=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== File > Save writes text art ==="
TS_DIR="/tmp/draw-qa-tmsave-$$"
mkdir -p "$TS_DIR"
python3 - "$TS_DIR" <<'PY'
import sys, struct, os
d = sys.argv[1]
w = lambda n, b: open(os.path.join(d, n), 'wb').write(b)
w('a-art.ans', b''.join(b'\x1b[0;1;31mHELLO WORLD %02d\r\n' % i for i in range(10)))
w('b-plain.txt', b''.join(b'Line %d of the plain text file\n' % i for i in range(10)))
w('d-art.xb', b'XBIN\x1a' + struct.pack('<HHBB', 40, 12, 16, 0) + (b'X\x4f' * 40 * 12))
PY

open_cli() { # FILE: DRAW launched with it (TEXTMODE editing starts, the cursor at 0,0)
    draw_quit; draw_settle
    rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="$TS_DIR/$1"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "opened $1"
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 20 ]]; do sleep 0.2; n=$((n + 1)); done
}
check() { # PYTHON-EXPRESSION-ON-b  FILE  LABEL
    python3 -c "import sys; b=open(sys.argv[1],'rb').read(); sys.exit(0 if ($1) else 1)" "$2" 2>/dev/null
}

# 1 .ans: type a letter, Ctrl+S
open_cli a-art.ans
BEFORE=$(md5sum < "$TS_DIR/a-art.ans")
type_text "Q"; wait_for 0.4 "Q typed"
key ctrl+s; wait_for 1.2 "saved"
[[ "$(md5sum < "$TS_DIR/a-art.ans")" != "$BEFORE" ]] && pass "Ctrl+S wrote a-art.ans back" || fail "a-art.ans did not change after Ctrl+S"
check "b.find(b'Q') >= 0 and b.find(b'Q') < b.find(b'WORLD 00')" "$TS_DIR/a-art.ans" && pass "the typed Q is in the .ans, before row 0's text" || fail "no Q in row 0 of the .ans: $(head -c 60 "$TS_DIR/a-art.ans" | cat -v)"
check "b'\x1b[' in b and b'SAUCE00' in b[-128:]" "$TS_DIR/a-art.ans" && pass "it is ANSI with a SAUCE record" || fail "not ANSI + SAUCE"
[[ ! -f "$TS_DIR/a-art.draw" ]] && pass "no a-art.draw beside it (SAVE_DRAW_SIDECAR on)" || fail "a sidecar a-art.draw was written"
assert_no_crash

# 2 .txt: plain text back
open_cli b-plain.txt
type_text "Q"; wait_for 0.4 "Q typed"
key ctrl+s; wait_for 1.2 "saved"
check "b.startswith(b'Qine 0 of the plain') or b.startswith(b'QLine 0 of the plain')" "$TS_DIR/b-plain.txt" && pass "b-plain.txt written back with the Q" || fail "b-plain.txt: $(head -c 40 "$TS_DIR/b-plain.txt" | cat -v)"
check "b'\x1b' not in b and b'SAUCE00' not in b and b.count(b'\r\n') == 10" "$TS_DIR/b-plain.txt" && pass "plain text: no escape codes, no SAUCE, 10 lines" || fail "b-plain.txt is not plain text ($(wc -c < "$TS_DIR/b-plain.txt") bytes)"
[[ ! -f "$TS_DIR/b-plain.draw" ]] && pass "no b-plain.draw" || fail "a sidecar b-plain.draw was written"
assert_no_crash

# 3 .xb: Ctrl+S writes XBIN back (palette + 8-wide font + cells + SAUCE), and it reopens the same
open_cli d-art.xb
XB_BEFORE=$(md5sum < "$TS_DIR/d-art.xb")
type_text "Q"; wait_for 0.4 "Q typed"
key ctrl+s; wait_for 1.2 "saved"
[[ "$(md5sum < "$TS_DIR/d-art.xb")" != "$XB_BEFORE" ]] && pass "Ctrl+S wrote d-art.xb back" || fail "d-art.xb did not change"
[[ ! -f "$TS_DIR/d-art.draw" ]] && pass "no d-art.draw beside it" || fail "a sidecar d-art.draw was written"
check "b[:5] == b'XBIN\x1a' and b[5:9] == bytes([40,0,12,0]) and (b[10] & 3) == 3 and b'SAUCE00' in b[-128:]" "$TS_DIR/d-art.xb" && pass "it is XBIN 40 x 12 with a palette and a font, + SAUCE" || fail "d-art.xb header: $(head -c 11 "$TS_DIR/d-art.xb" | od -An -tu1)"
check "(lambda h, p: b[p] == ord('Q') and b[p+2:p+4] == b'X\x4f')(b[9], 11 + (48 if b[10] & 1 else 0) + (256 * b[9] if b[10] & 2 else 0))" "$TS_DIR/d-art.xb" && pass "its first cells: the typed Q (in the current colours), then X with its attribute" || fail "d-art.xb cells"
open_cli d-art.xb; dk_park; dk_settle
read -r _ _ XC XR _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
(( XC == 40 && XR == 12 )) && pass "the saved .xb opens again: 40 x 12" || fail "the saved .xb reopens as ${XC:-?} x ${XR:-?}"
assert_no_crash

# 4 Save As a .bin: Ctrl+L the folder, Enter (FILENAME has the keyboard again), the name
key Escape; wait_for 0.4 "editing ended"
key ctrl+shift+s; wait_for 1.5 "Save As"
key ctrl+l; wait_for 0.3 "path"; type_text "$TS_DIR"; key Return; wait_for 0.8 "in $TS_DIR"
key ctrl+a; wait_for 0.3 "FILENAME"; type_text "e-out.bin"
screenshot "textmode-save-as"
key Return Return; wait_for 1.5 "saved .bin"
check "len(b) >= 960 and b[0] == ord('Q') and b[2:4] == b'X\x4f' and b'SAUCE00' in b[-128:]" "$TS_DIR/e-out.bin" && pass "Save As e-out.bin: Binary Text, 40 x 12 pairs + SAUCE ($(wc -c < "$TS_DIR/e-out.bin") bytes)" || fail "e-out.bin: $( [[ -f "$TS_DIR/e-out.bin" ]] && wc -c < "$TS_DIR/e-out.bin" || echo missing)"
assert_no_crash
assert_window_exists

draw_quit; draw_settle
rm -rf "${TS_DIR:?}"
info "=== File > Save writes text art done ==="
