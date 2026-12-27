#!/bin/bash
# =============================================================================
# textmode-export-selection.sh — QA test: Export Selection on a TEXTMODE layer
# writes the selected cells as text art (R4-51, Rick 2026-12-08: "export
# selection tool would also export textmode if it is on textmode layer").
#
#   1 a TEXTMODE block (Shift+arrows), Ctrl+Alt+S, an .ans name: the block's
#     5 x 3 cells only (SAUCE 5 x 3), the rest of the grid left out
#   2 the same block, a .png name: the block's pixels (5 x 3 cells of 8 x 16)
#   3 editing ended, nothing selected: Ctrl+Alt+S picks the marquee; the cells
#     under the box dragged go out as an .asc (plain text + SAUCE)
#
# Dumps: TMG / TMSEL (while editing), VIEW / CANVAS / CANVR.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Export Selection on a TEXTMODE layer ==="
XS_DIR="$(mktemp -d /tmp/draw-qa-tmexsel-XXXXXX)"
python3 - "$XS_DIR" <<'PY'
import sys, os
open(os.path.join(sys.argv[1], 'art.ans'), 'wb').write(b''.join(b'\x1b[0;1;31mHELLO WORLD %02d\r\n' % i for i in range(10)))
PY

tsel() { grep -m1 '^TMSEL ' "$DK_DUMP" | cut -d' ' -f2-; }
check() { # PYTHON-EXPRESSION-ON-b-AND-sauce  FILE
    python3 -c "
import sys, struct
b = open(sys.argv[1], 'rb').read()
r = b[-128:] if b[-128:].startswith(b'SAUCE00') else b''
sauce = struct.unpack('<HH', r[96:100]) if r else (0, 0)
art = b[:len(b) - 128 - (1 if r else 0)] if r else b
sys.exit(0 if ($1) else 1)" "$2" 2>/dev/null
}
export_as() { # NAME: the Export Selection dialog is up - type the path, Return, then the alert's OK
    type_text "$XS_DIR/$1"; sleep 0.3; key Return Return; wait_for 1.5 "export $1"
    screenshot "tm-exsel-done-${1%%.*}"
    key Return; wait_for 0.5 "alert ok"
}

draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$XS_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"
n=0; while [[ ! -f "$DK_DUMP" && $n -lt 20 ]]; do sleep 0.2; n=$((n + 1)); done
dk_park; dk_settle
assert_no_crash

# 1 the block -> .ans
for k in shift+Right shift+Right shift+Right shift+Right shift+Down shift+Down; do key $k; wait_for 0.2 "$k"; done
dk_park; dk_settle
[[ "$(tsel)" == "1 0 0 4 2 0" ]] && pass "a 5 x 3 block marked at 0,0" || fail "block: TMSEL $(tsel)"
key ctrl+alt+s; wait_for 1.5 "Export Selection dialog"
screenshot "tm-exsel-dialog"
export_as blk.ans
if [[ -f "$XS_DIR/blk.ans" ]]; then
    check "sauce == (5, 3)" "$XS_DIR/blk.ans" && pass "blk.ans: SAUCE says 5 x 3" || fail "blk.ans SAUCE: $(tail -c 32 "$XS_DIR/blk.ans" | od -An -tu1 | head -1)"
    check "art.count(b'HELLO') == 3 and b'WORLD' not in art and b'\x1b[' in art" "$XS_DIR/blk.ans" && pass "blk.ans: HELLO three times, no WORLD (only the block's cells), ANSI colour" || fail "blk.ans art: $(head -c 80 "$XS_DIR/blk.ans" | cat -v)"
else
    fail "nothing exported to blk.ans"
fi
dk_park; dk_settle
[[ "$(tsel)" == "1 0 0 4 2 0" ]] && grep -q '^TMG ' "$DK_DUMP" && pass "still editing, the block kept" || fail "after the export: TMSEL $(tsel)"
assert_no_crash

# 2 the same block -> .png: the block's pixels
key ctrl+alt+s; wait_for 1.5 "Export Selection dialog"
export_as blk.png
if [[ -f "$XS_DIR/blk.png" ]]; then
    read -r PW PH <<< "$(magick identify -format '%w %h' "$XS_DIR/blk.png" 2>/dev/null)"
    [[ "$PW $PH" == "40 48" ]] && pass "blk.png: the block's pixels, 40 x 48" || fail "blk.png is ${PW}x$PH, want 40x48"
    RED=$(magick "$XS_DIR/blk.png" -fill black -fuzz 30% +opaque '#ff5555' -format '%[fx:mean>0.02]' info: 2>/dev/null)
    [[ "$RED" == "1" ]] && pass "... with the red HELLO letters in it" || fail "blk.png has no bright red ink ($RED)"
else
    fail "nothing exported to blk.png"
fi
assert_no_crash

# 3 not editing, no selection: Ctrl+Alt+S arms the marquee; the box's cells -> .asc
key Escape; wait_for 0.3 "deselect"; key Escape; wait_for 0.4 "editing ended"
dk_park; dk_settle
grep -q '^TMG ' "$DK_DUMP" && fail "still editing after Esc Esc" || pass "editing ended"
key ctrl+alt+s; wait_for 0.8 "arm the marquee"
dk_park; dk_settle
read -r _ _ _ _ TOOL <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"
(( TOOL == 5 )) && pass "nothing selected: Ctrl+Alt+S picks the marquee" || fail "tool $TOOL after Ctrl+Alt+S (want 5)"
read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
sx() { echo $(( CR_X + $1 * CR_W / CV_W )); }
sy() { echo $(( CR_Y + $1 * CR_H / CV_H )); }
# cells 6-10 x 1-3: "WORLD" on rows 1-3
drag "$(sx 50)" "$(sy 20)" "$(sx 85)" "$(sy 60)"; wait_for 1.5 "select -> the export dialog"
screenshot "tm-exsel-marquee-dialog"
export_as box.asc
if [[ -f "$XS_DIR/box.asc" ]]; then
    check "sauce == (5, 3)" "$XS_DIR/box.asc" && pass "box.asc: SAUCE says 5 x 3" || fail "box.asc SAUCE: $(tail -c 32 "$XS_DIR/box.asc" | od -An -tu1 | head -1)"
    check "art.count(b'WORLD') == 3 and b'HELLO' not in art and b'\x1b' not in art" "$XS_DIR/box.asc" && pass "box.asc: WORLD three times, plain text, the marquee's cells only" || fail "box.asc art: $(head -c 80 "$XS_DIR/box.asc" | cat -v)"
else
    fail "nothing exported to box.asc"
fi
assert_no_crash
assert_window_exists

draw_quit; draw_settle
rm -rf "${XS_DIR:?}"
info "=== Export Selection on a TEXTMODE layer done ==="
