#!/bin/bash
# =============================================================================
# anim-take-full.sh — QA test: a RECORD TAKE that fills up (AN-20; TOOLS/TAKE
# TAKE_full%, cfg TAKE_MAX_KB).
#
# A take keeps at most TAKE_MAX_KB (its start screen + its changes), so a
# TEXTMODE layer + its take always fit in what a .draw holds for the layer
# (DRW_TM_BLOB_MAX; a bigger block is skipped on open, not the end of the
# file). Here TAKE_MAX_KB=1 on an 80 x 3 grid (960 bytes): 64 bytes of
# events, room for 3 one-letter changes (20 bytes each). The 4th stops the
# recording; the take still replays to where it ended, and RECORD TAKE again
# says it is full instead of going on. Saved and reopened, the grid has all
# 5 letters and the take its 3 changes. A .draw whose TEXTMODE block is over
# the limit (crafted: a junk block 1 byte too big, then the real one) opens
# with the real one: the loader skips the big block and reads on.
#
# Dumps: <dump>.take (TAKE slot rec events bytes ms cols rows, TAKEC replay =
# layer).
#
# QA-TIMEOUT: 220
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TAKE_CURSOR_MOVES=FALSE TAKE_MAX_KB=1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== RECORD TAKE: a take that fills up ==="
TK_DIR="/tmp/draw-qa-takefull-$$"
mkdir -p "$TK_DIR"
python3 - "$TK_DIR/art.ans" <<'PY'
import sys
rows = [b"FULL" + b" " * 16, b" " * 20, b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\r\n")
PY

TK_T="$DK_DUMP.take"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
take() { read -r _ TK_S TK_REC TK_N TK_B TK_MS TK_C TK_R _ <<< "$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')"; TK_SAME=$(grep -m1 '^TAKEC' "$TK_T" 2>/dev/null | tr -d '\r' | cut -d' ' -f2); TK_SH=$(grep -m1 '^TAKES' "$TK_T" 2>/dev/null | tr -d '\r' | cut -d' ' -f2); }
tk_s() { echo "take [$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')] replay=layer ${TK_SAME:-?} replay=shadow ${TK_SH:-?}"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l" | tr -d '\r'; }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "$1"; }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
edit_at() { # COL ROW: click that cell of the TEXTMODE grid (at the canvas origin)
    local cx cy
    tg_read
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    cx=$(( $1 * ${G_CW:-8} + ${G_CW:-8} / 2 )); cy=$(( $2 * ${G_CH:-16} + ${G_CH:-16} / 2 ))
    click $(( CV_X + cx * CV_W / CAN_W )) $(( CV_Y + cy * CV_H / CAN_H )); wait_for 0.6 "editing at $1, $2"
}

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
key Escape; settle "editing done"

pal_cmd "record take"; settle "recording"; take
[[ "$TK_REC $TK_N" == "1 0" ]] && pass "recording, no events yet" || fail "start: $(tk_s)"
key t; wait_for 0.4 "text tool"; edit_at 0 1
for L in A B C D E; do type_text "$L"; wait_for 0.4 "$L"; done
settle "typed"; take
[[ "$TK_REC $TK_N $TK_B $TK_SH $TK_SAME" == "0 3 60 1 0" ]] && pass "TAKE_MAX_KB=1: full after 3 changes (60 bytes), recording stopped, the take replays to where it ended (ABC; the layer went on)" || fail "full: $(tk_s)"
[[ "$(tr_row 1 | cut -c1-5)" == ABCDE ]] && pass "the layer has all 5 letters" || fail "row 1: [$(tr_row 1 | cut -c1-12)]"
key Escape; settle "editing done"
pal_cmd "record take"; settle "record again"; take
[[ "$TK_REC $TK_N" == "0 3" ]] && pass "RECORD TAKE again: still stopped (it is full)" || fail "again: $(tk_s)"

park_mouse; key ctrl+shift+s; wait_for 1.2 "Save As"; type_path "$TK_DIR/full.draw"
key Return; wait_for 0.3 "any dialog"; key Escape; wait_for 0.3 "escape"
[[ -s "$TK_DIR/full.draw" ]] && pass "saved full.draw" || fail "no full.draw"
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/full.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "reopened"; assert_no_crash; settle "reopened"; take
[[ "$TK_REC $TK_N $TK_B" == "0 3 60" ]] && pass "reopened: the take is back, its 3 changes" || fail "reopened: $(tk_s)"
key t; wait_for 0.4 "text tool"; edit_at 0 2; settle "editing"
[[ "$(tr_row 1 | cut -c1-5)" == ABCDE ]] && pass "reopened: the grid has all 5 letters" || fail "reopened row 1: [$(tr_row 1 | cut -c1-12)]"
screenshot "anim-take-full"

# --- a TEXTMODE block over DRW_TM_BLOB_MAX is skipped, not the end ---
# full.draw's block written twice: first as one byte too big (junk), then as
# it is. Read on past the first, the second gives the layer its grid + take.
key Escape; settle "editing done"
R=$(python3 - "$TK_DIR/full.draw" "$TK_DIR/big.draw" <<'PY'
import sys, struct, zlib
d = open(sys.argv[1], "rb").read()
out, pos, done = [d[:8]], 8, False
while pos < len(d):
    n = struct.unpack(">I", d[pos:pos + 4])[0]; t = d[pos + 4:pos + 8]; body = d[pos + 8:pos + 8 + n]
    if t == b"drAw" and not done:
        raw = zlib.decompress(body[6:])
        p = raw.find(b"TM02")
        cnt, lay, ln = struct.unpack("<hhi", raw[p - 8:p])
        if cnt != 1 or p < 8: print("count %d" % cnt); sys.exit()
        blob = raw[p:p + ln]
        big = 16777216 + 1
        raw = raw[:p - 8] + struct.pack("<hhi", 2, lay, big) + blob + b"\0" * (big - ln) + struct.pack("<hi", lay, ln) + raw[p:]
        body = body[:2] + struct.pack("<i", len(raw)) + zlib.compress(raw, 9)
        done = True
    out.append(struct.pack(">I", len(body)) + t + body + struct.pack(">I", zlib.crc32(t + body) & 0xffffffff))
    pos += 12 + n
open(sys.argv[2], "wb").write(b"".join(out))
print("OK" if done else "no drAw")
PY
)
[[ "$R" == OK ]] || fail "big.draw: $R"
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/big.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 2.5 "opened big.draw"; assert_no_crash; settle "opened"; take
[[ "$TK_REC $TK_N $TK_B" == "0 3 60" ]] && pass "a TEXTMODE block 1 byte over the limit is skipped: the one after it still loads (the take's 3 changes)" || fail "big.draw: $(tk_s)"
key t; wait_for 0.4 "text tool"; edit_at 0 2; settle "editing"
[[ "$(tr_row 1 | cut -c1-5)" == ABCDE ]] && pass "... and the grid" || fail "big.draw row 1: [$(tr_row 1 | cut -c1-12)]"
assert_no_crash

rm -rf -- "${TK_DIR:?}"
