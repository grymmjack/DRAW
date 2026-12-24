#!/bin/bash
# =============================================================================
# anim-take-export.sh — QA test: ANIM > TAKE (TEXTMODE) > EXPORT TAKE...
# (PLANS/ANSIMATION.md part 3, AN-17; TOOLS/TAKE TAKEX_*, the dialog TAKED_ in
# GUI/ANSIMATION, the pure ANSM_take_frames& unit-tested in
# QA/unit/ansimate-unit.bas).
#
# A take of three changes - H, I, then (after a 2.5 s pause) ! - played back
# through the ANSIMATION encoder:
#   - the dialog: 4 frames (the screen as the take began + one a change);
#     REAL plays longer than CAPPED (the pause capped at 1 s), EVEN and X2
#     shorter; TRIM TO leaves the last change out; CANCEL keeps nothing
#   - EXPORT .cast: the frames on a 10 FPS clock, no gap over the cap, the
#     letters in order
#   - the take saved in a .draw, then --export-take t.ans (--option
#     TAKE_TIMING=EVEN): written, the changes in order, SAUCE
#
# Dumps: <dump>.take (TAKE slot rec events ...), <dump>.taked (TAKED open
# result timing cap even speed fps from to fmt baud frames used cut,
# TAKEDS summary, TAKEDC name x y w h), <dump>.ansimx (ANSMX fmt frames ...).
#
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TAKE_CURSOR_MOVES=FALSE TAKE_TIMING=CAPPED TAKE_IDLE_CAP=1 TAKE_EVEN=0.1 TAKE_SPEED=1 TAKE_FPS=10 ANSIMATION_FORMAT=ANS ANSIMATION_BAUD=0 ANSIMATION_HIDE_CURSOR=FALSE ANSIMATION_LOOP=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== EXPORT TAKE: a TEXTMODE layer's edits played back ==="
TX_DIR="/tmp/draw-qa-takex-$$"
mkdir -p "$TX_DIR/home"
python3 - "$TX_DIR/art.ans" <<'PY'
import sys
rows = [b"TAKE TWO" + b" " * 12, b" " * 20, b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\r\n")
PY

TK_T="$DK_DUMP.take"; TX_D="$DK_DUMP.taked"; TX_X="$DK_DUMP.ansimx"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return; wait_for 1.5 "$1"; }
take() { read -r _ TK_S TK_REC TK_N _ <<< "$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')"; }
txd() { read -r _ D_OPEN D_RES D_TIM D_CAP D_EVEN D_SPEED D_FPS D_FROM D_TO D_FMT D_BAUD D_N D_USED D_CUT _ <<< "$(grep -m1 '^TAKED ' "$TX_D" 2>/dev/null | tr -d '\r')"; }
txd_s() { echo "[$(grep -m1 '^TAKED ' "$TX_D" 2>/dev/null | tr -d '\r')] [$(grep -m1 '^TAKEDS 2' "$TX_D" 2>/dev/null | tr -d '\r')]"; }
plays() { grep -m1 '^TAKEDS 2' "$TX_D" 2>/dev/null | tr -d '\r' | sed -n 's/.*PLAYS \([0-9.]*\) S.*/\1/p'; } # the summary's play time (.cast)
tx_click() { # CONTROL: click it in the open dialog
    local x y w h
    read -r _ _ x y w h _ <<< "$(grep -m1 "^TAKEDC $1 " "$TX_D" | tr -d '\r')"
    [[ -n "$h" ]] || { fail "control $1 not shown"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.5 "click $1"; txd
}
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
edit_at() { # COL ROW: click that cell of the TEXTMODE grid (at the canvas origin)
    local cx cy
    tg_read
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    cx=$(( $1 * ${G_CW:-8} + ${G_CW:-8} / 2 )); cy=$(( $2 * ${G_CH:-16} + ${G_CH:-16} / 2 ))
    click $(( CV_X + cx * CV_W / CAN_W )) $(( CV_Y + cy * CV_H / CAN_H )); wait_for 0.6 "editing at $1, $2"
}
gt() { python3 -c "import sys; print(1 if float(sys.argv[1] or 0) > float(sys.argv[2] or 0) else 0)" "$1" "$2"; }

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T" "$TX_D" "$TX_X"
DRAW_EXTRA_ARGS="$TX_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
key Escape; settle "editing done"

# --- the take: H, I, a pause, ! ---
pal_cmd "record take"; settle "recording"
key t; wait_for 0.4 "text tool"; edit_at 0 1
type_text "H"; wait_for 0.5 "H"; type_text "I"; wait_for 2.5 "a pause"; type_text "!"; settle "typed"
key Escape; settle "editing done"
pal_cmd "record take"; settle "stopped"; take
[[ "$TK_REC $TK_N" == "0 3" ]] && pass "the take: 3 changes, stopped" || fail "take: [$(grep -m1 '^TAKE ' "$TK_T" | tr -d '\r')]"

# --- the dialog ---
pal_cmd "export take"; settle "the dialog"; txd
[[ "$D_OPEN $D_TIM $D_CAP $D_FPS $D_N $D_USED" == "1 CAPPED 1 10 4 3" ]] && pass "EXPORT TAKE: CAPPED at 1 s, 10 FPS: 4 frames (the start + one a change)" || fail "dialog: $(txd_s)"
tx_click F:CAST; P_CAP=$(plays)
tx_click T:REAL; P_REAL=$(plays)
[[ "$D_TIM" == REAL && $(gt "$P_REAL" "$(python3 -c "print(${P_CAP:-0} + 1)")") == 1 ]] && pass "REAL plays the pause as recorded: $P_REAL s, CAPPED $P_CAP s" || fail "REAL $P_REAL vs CAPPED $P_CAP: $(txd_s)"
tx_click T:EVEN; P_EVEN=$(plays)
[[ "$D_TIM $D_N" == "EVEN 4" && $(gt "$P_CAP" "$P_EVEN") == 1 ]] && pass "EVEN 0.1 s a change: $P_EVEN s" || fail "EVEN $P_EVEN: $(txd_s)"
tx_click T:CAPPED; tx_click S:2; P_X2=$(plays)
[[ "$D_SPEED" == 2 && $(gt "$P_CAP" "$P_X2") == 1 ]] && pass "X2: $P_X2 s (x1 $P_CAP s)" || fail "X2 $P_X2: $(txd_s)"
tx_click S:1
for (( i = 0; i < 30; i++ )); do
    [[ "${D_USED:-3}" -lt 3 ]] && break
    tx_click TO- || break
done
[[ "$D_USED" == 2 && "$D_TO" -gt 0 ]] && pass "TRIM TO $D_TO ms: the last change left out ($D_USED of 3)" || fail "trim: $(txd_s)"
screenshot "anim-take-export-dialog"
key Escape; settle "cancelled"
pal_cmd "export take"; settle "again"; txd
[[ "$D_TIM $D_FMT $D_TO $D_USED" == "CAPPED ANS 0 3" ]] && pass "CANCEL kept nothing: CAPPED, .ANS, the whole take again" || fail "after cancel: $(txd_s)"

# --- EXPORT .cast ---
tx_click F:CAST; key Return; wait_for 1.2 "the save dialog"
type_path "$TX_DIR/t.cast"; settle "exported"
read -r _ X_FMT X_N X_C X_R _ <<< "$(grep -m1 '^ANSMX ' "$TX_X" 2>/dev/null | tr -d '\r')"
[[ -s "$TX_DIR/t.cast" && "$X_FMT $X_N $X_C $X_R" == "CAST 4 80 3" ]] && pass "t.cast: 4 frames of 80 x 3 (the layer's grid)" || fail "t.cast: [$(grep -m1 '^ANSMX ' "$TX_X" 2>/dev/null)]"
R=$(python3 - "$TX_DIR/t.cast" <<'PY'
import sys, json, re
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
ev = [json.loads(l) for l in lines[1:] if l.strip()]
ts = [e[0] for e in ev]
text = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", "".join(e[2] for e in ev))
text = text[text.rfind("=") + 1:] # (after the start screen's last row)
gaps = [round(b - a, 3) for a, b in zip(ts, ts[1:])]
bad = []
if any(abs(t * 10 - round(t * 10)) > 1e-6 for t in ts): bad.append("not on 0.1 s ticks %s" % ts)
if any(g > 1.0 + 1e-6 for g in gaps): bad.append("a gap over the cap %s" % gaps)
if [c for c in text if c.strip()] != list("HI!"): bad.append("changes %r" % text)
print("OK" if not bad else "; ".join(bad))
PY
)
[[ "$R" == OK ]] && pass "t.cast: on 0.1 s ticks, no gap over the 1 s cap, the changes H I ! in order" || fail "t.cast: $R"
assert_no_crash

# --- the CLI: --export-take ---
park_mouse; key ctrl+shift+s; wait_for 1.2 "Save As"; type_path "$TX_DIR/take.draw"
key Return; wait_for 0.3 "any dialog"; key Escape; wait_for 0.3 "escape"
[[ -s "$TX_DIR/take.draw" ]] && pass "saved take.draw" || fail "no take.draw"
draw_quit; draw_settle
( cd "$DRAW_ROOT" && HOME="$TX_DIR/home" XDG_CONFIG_HOME="$TX_DIR/home/.config" APPDATA="$TX_DIR/home/.config" XDG_DATA_HOME="$TX_DIR/home/.local/share" DRAW_DATA_DIR="$TX_DIR/home/.local/share/DRAW" XDG_CACHE_HOME="$TX_DIR/home/.cache" LOCALAPPDATA="$TX_DIR/home/.cache" \
  timeout --foreground -k 5 60 "$DRAW_BIN" "$TX_DIR/take.draw" --export-take "$TX_DIR/t.ans" --option TAKE_TIMING=EVEN --option ANSIMATION_BAUD=0 </dev/null > "$TX_DIR/cli.txt" 2>&1 ); TX_RC=$?
R=$(python3 - "$TX_DIR/t.ans" <<'PY'
import sys, re
d = open(sys.argv[1], "rb").read()
body, _, sauce = d.partition(b"\x1a")
t = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]", b"", body).decode("cp437")
bad = []
if "TAKE" not in t or "=" * 20 not in t: bad.append("no first screen")
after = [c for c in t[t.rfind("=") + 1:] if c.strip()]
if after != list("HI!"): bad.append("changes %r" % "".join(after))
if not sauce.startswith(b"SAUCE00"): bad.append("no SAUCE")
print("OK" if not bad else "; ".join(bad))
PY
)
[[ $TX_RC == 0 && "$R" == OK ]] && pass "--export-take t.ans (EVEN): the first screen, then H I ! in order, SAUCE" || fail "CLI exit $TX_RC: $R $(tr '\n' ' ' < "$TX_DIR/cli.txt" | tail -c 300)"

rm -rf -- "${TX_DIR:?}"
