#!/bin/bash
# =============================================================================
# anim-take-frames.sh — QA test: ANIM > TAKE (TEXTMODE) > TAKE TO FRAMES...
# (PLANS/ANSIMATION.md part 3, AN-18; TOOLS/TAKE TAKEF_*, the dialog TAKEF_ in
# GUI/ANSIMATION, the pure ANSM_take_keys& unit-tested in
# QA/unit/ansimate-unit.bas, the sheet ANSMI_sheet% shared with IMPORT
# ANSIMATION).
#
# A take: H, a pause, I J, a pause, K. Its key screens as a new document:
#   - the dialog: at pauses > 1 s: 4 frames (the start, H, HIJ, HIJK); every
#     change: 5; every 2: 3; pauses > 5 s: 2 (the start, the end)
#   - MAKE FRAMES (after the unsaved-changes question): a new document of 4
#     frames of 80 x 3 characters (640 x 48 px) at 4 FPS
#   - those frames exported as ANSIMATION (.cast): frame 1 draws the start
#     screen, then H, then I J, then K
#
# Dumps: <dump>.take, <dump>.artw (the window: QA/art-window-lib.sh), <dump>.takefb (TAKEFB frames cols rows
# used cut), the dock dump's ANIM line, <dump>.ansimx.
#
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TAKE_CURSOR_MOVES=FALSE ANSIMATION_FORMAT=CAST ANSIMATION_BAUD=0 ANSIMATION_HIDE_CURSOR=FALSE ANSIMATION_LOOP=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"

info "=== TAKE TO FRAMES: a take's key screens as frames ==="
TF_DIR="/tmp/draw-qa-takef-$$"
mkdir -p "$TF_DIR"
python3 - "$TF_DIR/art.ans" <<'PY'
import sys
rows = [b"TAKE 3" + b" " * 14, b" " * 20, b"=" * 20]
open(sys.argv[1], "wb").write(b"\x1b[0m" + b"\r\n".join(rows) + b"\r\n")
PY

TK_T="$DK_DUMP.take"; TF_B="$DK_DUMP.takefb"; TF_X="$DK_DUMP.ansimx"
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
type_path() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "$1"; }
tfd() { aw_read; F_CUT=$(aw_v CUT); F_N=$(aw_s 1 | sed -n 's/^\([0-9]*\) FRAME.*/\1/p'); }
tfd_s() { echo "$F_CUT $F_N over $(aw_v OVER) every $(aw_v EVERY) fps $(aw_v FPS) [$(aw_s 1)] $(aw_err)"; }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
edit_at() { # COL ROW: click that cell of the TEXTMODE grid (at the canvas origin)
    local cx cy
    tg_read
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    cx=$(( $1 * ${G_CW:-8} + ${G_CW:-8} / 2 )); cy=$(( $2 * ${G_CH:-16} + ${G_CH:-16} / 2 ))
    click $(( CV_X + cx * CV_W / CAN_W )) $(( CV_Y + cy * CV_H / CAN_H )); wait_for 0.6 "editing at $1, $2"
}

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TK_T" "$AW_DUMPF" "$TF_B" "$TF_X"
DRAW_EXTRA_ARGS="$TF_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
key Escape; settle "editing done"

# --- the take: H, a pause, I J, a pause, K ---
pal_cmd "record take"; settle "recording"
key t; wait_for 0.4 "text tool"; edit_at 0 1
type_text "H"; wait_for 2.0 "a pause"; type_text "I"; wait_for 0.3 "I"; type_text "J"; wait_for 2.0 "a pause"; type_text "K"; settle "typed"
key Escape; settle "editing done"
pal_cmd "record take"; settle "stopped"
read -r _ _ TK_REC TK_N _ <<< "$(grep -m1 '^TAKE ' "$TK_T" 2>/dev/null | tr -d '\r')"
[[ "$TK_REC $TK_N" == "0 4" ]] && pass "the take: 4 changes, stopped" || fail "take: [$(grep -m1 '^TAKE ' "$TK_T" | tr -d '\r')]"

# --- the dialog ---
pal_cmd "take to frames"; aw_wait TAKE_TO_FRAMES; settle "the window"; tfd
[[ "$F_CUT $(aw_v OVER) $(aw_v FPS) $F_N" == "PAUSE 1 4 4" && "$(aw_s 1)" == *"FROM 4 OF"* ]] && pass "TAKE TO FRAMES: at pauses > 1 s: 4 frames (the start, H, HIJ, HIJK), 4 FPS" || fail "dialog: $(tfd_s)"
aw_click CUT_EVERY; aw_type EVERY 1; tfd
[[ "$F_CUT $F_N" == "EVERY 5" ]] && pass "every change: 5 frames" || fail "every 1: $(tfd_s)"
aw_type EVERY 2; tfd
[[ "$F_N" == 3 ]] && pass "every 2 changes: 3 frames (the start, HI, HIJK)" || fail "every 2: $(tfd_s)"
aw_click CUT_PAUSE; aw_type OVER 5; tfd
[[ "$F_CUT $F_N" == "PAUSE 2" ]] && pass "pauses > 5 s: 2 frames (the start, the end)" || fail "pause 5: $(tfd_s)"
aw_type OVER 1
screenshot "anim-take-frames-dialog"
aw_click OK; wait_for 1.0 "asked"; key Return; settle "made"
read -r _ B_N B_C B_R B_USED B_CUT _ <<< "$(grep -m1 '^TAKEFB ' "$TF_B" 2>/dev/null | tr -d '\r')"
[[ "$B_N $B_C $B_R $B_USED $B_CUT" == "4 80 3 4 0" ]] && pass "MAKE FRAMES: 4 frames of 80 x 3 characters" || fail "TAKEFB: [$(grep -m1 '^TAKEFB ' "$TF_B" 2>/dev/null)]"
read -r _ A_ON A_N _ A_FW A_FH _ <<< "$(grep -m1 '^ANIM ' "$DK_DUMP")"
[[ "$A_ON $A_N $A_FW $A_FH" == "-1 4 640 48" ]] && pass "the new document: 4 frames of 640 x 48 px" || fail "ANIM: [$(grep -m1 '^ANIM ' "$DK_DUMP")]"
assert_no_crash

# --- the frames, played back ---
pal_cmd "export ansimation"; settle "the export dialog"; key Return; wait_for 1.2 "the save dialog"
type_path "$TF_DIR/f.cast"; settle "exported"
R=$(python3 - "$TF_DIR/f.cast" <<'PY'
import sys, json, re
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
ev = [json.loads(l) for l in lines[1:] if l.strip()]
txt = [re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", e[2]) for e in ev]
want = [None, "H", "IJ", "K"]
bad = []
if len(ev) < 4: bad.append("%d events" % len(ev))
else:
    if "TAKE" not in txt[0] or "=" * 20 not in txt[0]: bad.append("frame 1 %r" % txt[0])
    for k in (1, 2, 3):
        got = "".join(c for c in txt[k] if c.strip())
        if got != want[k]: bad.append("frame %d draws %r, want %r" % (k + 1, got, want[k]))
print("OK" if not bad else "; ".join(bad))
PY
)
[[ "$R" == OK ]] && pass "the frames played back: the start screen, then H, then I J, then K" || fail "f.cast: $R"
assert_no_crash

rm -rf -- "${TF_DIR:?}"
