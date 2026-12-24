#!/bin/bash
# =============================================================================
# textmode-cli-export.sh — QA test: text art on the command line (OUTPUT/BATCH).
#   1. t.seq --export o.seq o.png o.ans: exit 0, all three written; o.seq opened and
#      exported again is byte for byte o.seq (DRAW's own PETSCII stream is stable)
#   2. the PNG of a text document is the picture: opaque, many colours (it was fully
#      transparent - a batch export ran before any frame had drawn the TEXTMODE layer)
#   3. t.ans --export o.png / o.ans: the same for ANSI
#   4. a picture without a TEXTMODE layer --export x.seq: exit 1, nothing written,
#      "no TEXTMODE layer" on the console
# Each run is its own DRAW (no window input: a CLI run exits when done), with its own
# HOME / XDG folders. The retro-lab round trip (c64-seq) shows o.seq on a real C64.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== text art: --export .seq / .ans / .png from the command line ==="

TC="$(mktemp -d /tmp/draw-qa-tmcli-XXXXXX)"
mkdir -p "$TC/home"
python3 - "$TC/t.seq" "$TC/t.ans" <<'PY'
import sys
codes = [5, 28, 30, 31, 129, 149, 150, 151, 152, 153, 154, 155, 156, 158, 159]
b = bytearray([147])
for r in range(8):
    b.append(codes[r % len(codes)])
    if r % 3 == 2: b.append(18)
    b += bytes(range(65 + r, 65 + r + 20)) + bytes(range(160 + r * 4, 180 + r * 4))
    b.append(13)
open(sys.argv[1], "wb").write(bytes(b))
a = b"\x1b[0m"
for r in range(6):
    a += b"\x1b[1;%dm" % (31 + r) + b"\x1b[%dm" % (40 + (r + 3) % 8) + (b"ROW %d " % r) + bytes(range(0xB0, 0xC0)) + b"\x1b[0m\r\n"
open(sys.argv[2], "wb").write(a)
PY
magick -size 40x30 gradient:orange-navy "PNG32:$TC/pic.png"

# run DRAW ARGS...: its exit code in RC, its console in $TC/out.txt
run() { ( cd "$DRAW_ROOT" && HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/out.txt" 2>&1 ); RC=$?; }
colours() { magick "$1" -format %k info: 2>/dev/null; }
opaque() { magick "$1" -format '%[opaque]' info: 2>/dev/null | sed 's/^t/T/'; }   # (ImageMagick 6: true)

run "$TC/t.seq" --export "$TC/o.seq" --export "$TC/o.png" --export "$TC/o.ans"
(( RC == 0 )) && [[ -s "$TC/o.seq" && -s "$TC/o.png" && -s "$TC/o.ans" ]] && pass "t.seq --export .seq .png .ans: all written, exit 0" \
    || fail "exit $RC, [$(ls "$TC" | tr '\n' ' ')] $(tail -3 "$TC/out.txt" | tr '\n' '|')"
N=$(colours "$TC/o.png"); O=$(opaque "$TC/o.png")
[[ "$O" == True ]] && (( ${N:-0} >= 6 )) && pass "o.png is the picture: opaque, $N colours" || fail "o.png: opaque '$O', $N colours (a text layer not drawn before the export?)"
run "$TC/o.seq" --export "$TC/o2.seq"
(( RC == 0 )) && cmp -s "$TC/o.seq" "$TC/o2.seq" && pass "o.seq opened and exported again: the same bytes" \
    || fail "exit $RC; o.seq $(qa_fsize "$TC/o.seq") vs o2.seq $(qa_fsize "$TC/o2.seq") bytes"

run "$TC/t.ans" --export "$TC/a.png" --export "$TC/a.ans"
N=$(colours "$TC/a.png"); O=$(opaque "$TC/a.png")
(( RC == 0 )) && [[ -s "$TC/a.ans" && "$O" == True ]] && (( ${N:-0} >= 6 )) && pass "t.ans --export .png .ans: written, the PNG opaque, $N colours" \
    || fail "exit $RC, a.ans $(qa_fsize "$TC/a.ans") bytes, a.png opaque '$O' $N colours"

run "$TC/pic.png" --export "$TC/x.seq"
(( RC == 1 )) && [[ ! -e "$TC/x.seq" ]] && grep -q "no TEXTMODE layer" "$TC/out.txt" && pass "a picture --export x.seq: exit 1, nothing written, 'no TEXTMODE layer'" \
    || fail "no TEXTMODE layer: exit $RC, x.seq $( [[ -e "$TC/x.seq" ]] && echo written || echo absent); $(tail -2 "$TC/out.txt" | tr '\n' '|')"
assert_no_crash
rm -rf "$TC"
# (no relaunch: the runner starts every test on a fresh DRAW)
