#!/bin/bash
# =============================================================================
# anim-take-resize.sh — QA test: a take with no changes yet, then the grid
# changes size (AN-22; TOOLS/TAKE TAKE_toggle).
#
# RECORD TAKE, stopped with no edits, keeps its start screen at the old grid
# size. DELETE TAKE cannot reach it ("no take": no changes), so RECORD after
# a resize must start a new take - before the fix it kept the old start and
# the next pass stopped it again ("the grid changed size"), every time.
#
# Dumps: <dump>.take (TAKE slot rec events bytes ms cols rows, TAKEC replay =
# layer), TMB / TMBC / TMBDD / TMG (the Text bar + grid).
#
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TAKE_CURSOR_MOVES=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== RECORD TAKE: an empty take, then a new grid size ==="
TK_DIR="/tmp/draw-qa-takersz-$$"
mkdir -p "$TK_DIR"
python3 - "$TK_DIR/art.ans" <<'PY'
import sys
rows = [b"RESIZE" + b" " * 14, b" " * 20, b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\r\n")
PY

TK_T="$DK_DUMP.take"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
take() { read -r _ TK_S TK_REC TK_N TK_B TK_MS TK_C TK_R _ <<< "$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')"; TK_SAME=$(grep -m1 '^TAKEC' "$TK_T" 2>/dev/null | tr -d '\r' | cut -d' ' -f2); }
tk_s() { echo "take [$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')] replay=layer ${TK_SAME:-?}"; }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
edit_at() { # COL ROW: click that cell of the TEXTMODE grid (at the canvas origin)
    local cx cy
    tg_read
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    cx=$(( $1 * ${G_CW:-8} + ${G_CW:-8} / 2 )); cy=$(( $2 * ${G_CH:-16} + ${G_CH:-16} / 2 ))
    click $(( CV_X + cx * CV_W / CAN_W )) $(( CV_Y + cy * CV_H / CAN_H )); wait_for 0.6 "editing at $1, $2"
}
tm_pick() { # CONTROL ROW: open the Text bar list, click row ROW
    local l x y w h; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP")
    [[ -n "$l" ]] || { fail "control $1 not shown"; return 1; }
    read -r _ _ x y w <<< "$l"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.4 "open $1"; dk_park; dk_settle
    read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"
    [[ -n "$h" ]] || { fail "control $1: no list"; return 1; }
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.6 "pick row $2"; dk_park; dk_settle
}

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
key Escape; settle "editing done"

pal_cmd "record take"; settle "recording"
pal_cmd "record take"; settle "stopped"; take
[[ "$TK_REC $TK_N $TK_C $TK_R" == "0 0 80 3" ]] && pass "RECORD, then stop with no edits: an empty take of the 80 x 3 grid" || fail "empty take: $(tk_s)"

key t; wait_for 0.4 "text tool"; edit_at 0 1
tm_pick 3 0; tg_read # CANVAS 80X25
[[ "$G_COLS $G_ROWS" == "80 25" ]] && pass "CANVAS 80X25: the grid is 80 x 25" || fail "grid after 80X25: $G_COLS x $G_ROWS"
key Escape; settle "editing done"

pal_cmd "record take"; settle "recording again"; take
[[ "$TK_REC $TK_N $TK_C $TK_R" == "1 0 80 25" ]] && pass "RECORD again: a new take of the 80 x 25 grid, recording (not stopped at once)" || fail "after resize: $(tk_s)"
key t; wait_for 0.4 "text tool"; edit_at 0 10
type_text "Z"; settle "typed"; take
[[ "$TK_REC $TK_N $TK_SAME" == "1 1 1" ]] && pass "typing is logged: 1 change, the take replays to the layer" || fail "typed: $(tk_s)"
key Escape; settle "editing done"
pal_cmd "record take"; settle "stopped"
assert_no_crash

rm -rf -- "${TK_DIR:?}"
