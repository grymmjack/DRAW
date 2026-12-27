#!/bin/bash
# =============================================================================
# anim-take-record.sh — QA test: ANIM > TAKE (TEXTMODE) > RECORD TAKE
# (PLANS/ANSIMATION.md part 3, AN-15; TOOLS/TAKE TAKE_tick / TAKE_toggle, the
# pure ANSM_cells_diff$ / ANSM_take_apply& in TOOLS/ANSIMATE).
#
# While RECORD TAKE is on, every change to the TEXTMODE layer's cells is an
# event with its time: typing (a key, an event), an undo (just more changes).
# The take replayed from its start must show the layer as it is (TAKEC 1).
# Stopped, edits are not logged; RECORD again (here: a click on the status
# bar's TAKE badge) goes on with the take, and what changed meanwhile is one
# event. Saved in the .draw (AN-16), the take is back on open, stopped, and
# RECORD goes on with it. DELETE TAKE (asked first) empties it.
#
# Dumps: <dump>.take (TAKE slot rec events bytes ms cols rows, TAKEC replay =
# layer), the dock dump's TAKEB badge x1 x2 y1 y2 rec events.
#
# QA-TIMEOUT: 220
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TAKE_CURSOR_MOVES=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== RECORD TAKE: a TEXTMODE layer's edits, timed ==="
TK_DIR="/tmp/draw-qa-take-$$"
mkdir -p "$TK_DIR"
python3 - "$TK_DIR/art.ans" <<'PY'
import sys
rows = [b"TAKE ONE" + b" " * 12, b" " * 20, b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\r\n")
PY

TK_T="$DK_DUMP.take"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
take() { read -r _ TK_S TK_REC TK_N TK_B TK_MS TK_C TK_R _ <<< "$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')"; TK_SAME=$(grep -m1 '^TAKEC' "$TK_T" 2>/dev/null | tr -d '\r' | cut -d' ' -f2); }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "$1"; }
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

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
grep -q '^TMG ' "$DK_DUMP" || { key t; settle "the Text tool"; }
tg_read
[[ "${G_SLOT:-0}" -gt 0 ]] && pass "art.ans: a TEXTMODE layer, being edited (slot $G_SLOT, ${G_COLS}x${G_ROWS})" || fail "no TMG: [$(grep -m1 '^TMB ' "$DK_DUMP")]"
key Escape; settle "editing done"

# --- RECORD TAKE on: the Text bar's REC TAKE ---
key t; settle "the Text tool"
read -r _ _ RB_X RB_Y RB_W _ <<< "$(grep -m1 '^TMBC 15 ' "$DK_DUMP")"
[[ -n "$RB_W" ]] && { click $(( RB_X + RB_W / 2 )) $(( RB_Y + 6 )); settle "REC TAKE"; } || fail "no REC TAKE on the Text bar: [$(grep '^TMBC' "$DK_DUMP" | tr '\n' ' ')]"
take
[[ "$TK_REC $TK_N" == "1 0" ]] && pass "REC TAKE (the Text bar): recording, no events yet" || fail "start: $(tk_s)"
key t; wait_for 0.4 "text tool"; edit_at 0 1
type_text "A"; wait_for 0.4 "A"; type_text "B"; settle "typed"; take # (apart: changes in one pass are one event)
[[ "$TK_REC" == 1 && "$TK_N" -ge 2 && "$TK_SAME" == 1 ]] && pass "typed AB: $TK_N events, the take replays to the layer" || fail "typed: $(tk_s)"
N_TYPED=$TK_N
key ctrl+z; settle "undo"; take
[[ "$TK_N" -gt "$N_TYPED" && "$TK_SAME" == 1 ]] && pass "Ctrl+Z: one more event (an undo is more changes), still replays to the layer" || fail "undo: $(tk_s)"
N_UNDO=$TK_N
key Escape; settle "editing done"
pal_cmd "record take"; settle "stopped"; take
[[ "$TK_REC" == 0 && "$TK_N" == "$N_UNDO" && "${TK_MS:-0}" -gt 0 ]] && pass "RECORD TAKE again: stopped, $TK_N events over ${TK_MS} ms" || fail "stop: $(tk_s)"
read -r _ B_X1 B_X2 B_Y1 B_Y2 B_REC B_N _ <<< "$(grep -m1 '^TAKEB ' "$DK_DUMP")"
[[ "${B_X2:-0}" -gt "${B_X1:-0}" && "$B_REC $B_N" == "0 $N_UNDO" ]] && pass "the status bar's TAKE badge: a stopped take of $B_N" || fail "TAKEB: [$(grep -m1 '^TAKEB ' "$DK_DUMP")]"

# --- stopped: not logged; going on logs it as one event ---
key t; wait_for 0.4 "text tool"; edit_at 5 1
type_text "XYZ"; settle "typed while stopped"; take
[[ "$TK_N" == "$N_UNDO" ]] && pass "stopped: typing is not logged" || fail "stopped: $(tk_s)"
key Escape; settle "editing done"
read -r _ B_X1 B_X2 B_Y1 B_Y2 _ <<< "$(grep -m1 '^TAKEB ' "$DK_DUMP")"
click $(( (B_X1 + B_X2) / 2 )) $(( (B_Y1 + B_Y2) / 2 )); settle "the badge"; take
[[ "$TK_REC" == 1 && "$TK_N" == $(( N_UNDO + 1 )) && "$TK_SAME" == 1 ]] && pass "a click on the badge goes on: what changed meanwhile is one event, the take replays to the layer" || fail "resume: $(tk_s)"
click $(( (B_X1 + B_X2) / 2 )) $(( (B_Y1 + B_Y2) / 2 )); settle "the badge again"; take
[[ "$TK_REC" == 0 ]] && pass "... and again: stopped" || fail "badge stop: $(tk_s)"
screenshot "anim-take-record"

# --- saved in the .draw (a TK01 block after the layer's grid), back on open ---
N_SAVED=$TK_N; MS_SAVED=$TK_MS
park_mouse; key ctrl+shift+s; wait_for 1.2 "Save As"; type_path "$TK_DIR/take.draw"
key Return; wait_for 0.3 "any dialog"; key Escape; wait_for 0.3 "escape"
[[ -s "$TK_DIR/take.draw" ]] && pass "saved take.draw" || fail "no take.draw"
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T"
DRAW_EXTRA_ARGS="$TK_DIR/take.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "reopened"; assert_no_crash; settle "reopened"; take
[[ "$TK_REC $TK_N $TK_MS $TK_SAME" == "0 $N_SAVED $MS_SAVED 1" ]] && pass "reopened: the take is back, stopped ($TK_N events, $TK_MS ms), it replays to the layer" || fail "reopened: $(tk_s) (saved $N_SAVED events, $MS_SAVED ms)"
read -r _ B_X1 B_X2 B_Y1 B_Y2 _ <<< "$(grep -m1 '^TAKEB ' "$DK_DUMP")"
click $(( (B_X1 + B_X2) / 2 )) $(( (B_Y1 + B_Y2) / 2 )); settle "the badge"
key t; wait_for 0.4 "text tool"; edit_at 9 1
type_text "Q"; settle "typed after reopening"; take
[[ "$TK_REC" == 1 && "$TK_N" == $(( N_SAVED + 1 )) && "$TK_SAME" == 1 ]] && pass "RECORD goes on with it: one more event, still replays to the layer (the shadow rebuilt by replay)" || fail "after reopening: $(tk_s)"
key Escape; settle "editing done"
click $(( (B_X1 + B_X2) / 2 )) $(( (B_Y1 + B_Y2) / 2 )); settle "stopped"

# --- DELETE TAKE ---
pal_cmd "delete take"; wait_for 0.6 "asked"; key Return; settle "deleted"; take
[[ "$TK_REC $TK_N" == "0 0" ]] && pass "DELETE TAKE (asked first): no take" || fail "delete: $(tk_s)"
read -r _ B_X1 B_X2 _ <<< "$(grep -m1 '^TAKEB ' "$DK_DUMP")"
[[ "${B_X2:-0}" -lt "${B_X1:-0}" ]] && pass "no take: no badge" || fail "badge left: [$(grep -m1 '^TAKEB ' "$DK_DUMP")]"
assert_no_crash

rm -rf -- "${TK_DIR:?}"
