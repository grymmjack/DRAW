#!/bin/bash
# =============================================================================
# mouse-double-click-slow-frame.sh - QA test: a double-click inside one slow frame
# still is one (INPUT/MOUSE, MOUSE_AGAIN).
#
# DRAW reads all waiting mouse events once a frame. With button 1 let go and pressed
# again in one read the button looked held all along, and the second click was lost
# (X-sheet lanes on a busy machine, 2026-12-26). Here DRAW is frozen (SIGSTOP) while the
# clicks are made, so they all wait for one frame.
#   - down up down up within one frame: a key on the lane (its double-click)
#   - held, then up + down within one frame: the same
# (Two clicks in different places can't be tested this way: a frozen DRAW reads where the
# pointer is once it wakes, so both arrive with the second place. In a real slow frame
# QB64-PE's window thread goes on noting each one's own place.)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=0
# QA-OS: linux
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== A double-click within one slow frame ==="

KS_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
KS_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
KS_DIR="/tmp/draw-qa-keysel-$$"
mkdir -p "$KS_DIR"
KS_COLORS=(c04040 40c040 4040c0 c0c040 c040c0 40c0c0)
KS_DRAW=()
for n in 0 1 2 3 4 5; do
    x=$(( n * 16 + 5 ))
    KS_DRAW+=(-fill "#${KS_COLORS[$n]}" -draw "rectangle $x,5 $(( x + 5 )),10")
done
magick -size 96x16 xc:none "${KS_DRAW[@]}" "PNG32:$KS_DIR/plain.png"
python3 "$KS_PY" put "$KS_DIR/plain.png" "$KS_DIR/sheet.png" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,16,16,0,0,6,1,10,0,0).hex())")"

ks_line() { grep -m1 "^$1 " "$KS_DUMPF" 2>/dev/null; }
ks_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.25 "render"; } >&2
    read -r _ XO_SLOT XO_OPEN XO_X XO_Y _ <<< "$(ks_line ANIMXSLO)"
    read -r _ XA_SLOT XA_Y _ <<< "$(ks_line ANIMXSLA)"
    XF=($(ks_line ANIMXSF))
    read -r _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ XLH _ <<< "$(ks_line ANIMXS)"
    XM=($(ks_line ANIMXLM))
    LLN="$(ks_line LLN | cut -d' ' -f5-)"
    read -r _ S_ON S_F1 S_F2 S_N S_LANES <<< "$(ks_line XLSEL)"
}
ks_s() { echo "sel on '${S_ON:-}' frames ${S_F1:-?}-${S_F2:-?} keys ${S_N:-?} lanes [${S_LANES:-}] lanes now [$LLN]"; }
ks_key() { park_mouse; key "$1"; wait_for 0.6 "$1"; }
ks_hclick() { mouse_down "$1" "$2"; sleep 0.15; mouse_up; wait_for 0.5 "click"; }
ks_fmid() { local i; for (( i = 1; i + 2 < ${#XF[@]}; i += 3 )); do [[ "${XF[$i]}" == "$1" ]] && { echo $(( XF[i + 1] + XF[i + 2] / 2 )); return; }; done; echo 0; }
ks_item() { local i; for (( i = 4; i + 1 < ${#XM[@]}; i += 2 )); do [[ "${XM[$i]}" == "$1" ]] && { echo "${XM[$((i + 1))]}"; return; }; done; echo ""; }
ks_pick() { local iy; iy=$(ks_item "$1"); [[ -z "$iy" ]] && return 1; ks_hclick $(( XM[1] + XM[3] / 2 )) $(( iy + 4 )); ks_read; }
ks_lane_y() { grep -m1 "^ANIMXSLN [0-9]* $1 " "$KS_DUMPF" 2>/dev/null | cut -d' ' -f4; }
ks_add_lane() { # LANE VALUE: + LANE on frame 1, pick it
    ks_hclick "$(ks_fmid 1)" $(( XA_Y + XLH / 2 )); ks_read
    ks_pick "$2"
}

draw_quit
draw_settle
DRAW_EXTRA_ARGS="$KS_DIR/sheet.png"
draw_launch 15
wait_for 1.5 "Sheet loaded"
assert_no_crash
ks_key ctrl+0
ks_key KP_8
ks_read
if [[ "$XO_SLOT" != 1 || -z "$(ks_fmid 4)" || "$(ks_fmid 4)" == 0 ]]; then
    fail "start: no lanes arrow / frames (arrow '${XO_SLOT:-}' frames '${XF[*]}')"
else
    ks_hclick $(( XO_X + 4 )) $(( XO_Y + XLH / 2 )); ks_read
    ks_add_lane X 31101
    ks_add_lane Y 31102
    XY=$(( $(ks_lane_y 1) + XLH / 2 )); YY=$(( $(ks_lane_y 2) + XLH / 2 ))
    PID=$(xdotool getwindowpid "$DRAW_WID" 2>/dev/null); PID=${PID:-$DRAW_PID}
    at() { local ax ay; _qa_to_screen_v "$1" "$2"; read -r ax ay <<< "$_QTS"; driver_input_move "$ax" "$ay"; SX=$ax; SY=$ay; }
    undo_to_start() { ks_key ctrl+z; ks_read; }
    XLANE() { [[ "$LLN" =~ (^|\ )1=([^ ]*) ]] && echo "${BASH_REMATCH[2]}"; }
    START="$(XLANE)"
    for R in 1 2 3; do
        at "$(ks_fmid 4)" "$XY"; sleep 0.6
        kill -STOP "$PID"
        driver_input_seq down 1 sleep 60 up 1 sleep 70 down 1 sleep 60 up 1; sleep 0.1
        kill -CONT "$PID"; wait_for 0.6 "both clicks in one frame"; ks_read
        [[ "$(XLANE)" == 0:0:0,3:0:0 ]] && pass "round $R: down up down up in one frame: a key on frame 4" || fail "round $R: no key on frame 4: [$(XLANE)]"
        [[ "$(XLANE)" != "$START" ]] && undo_to_start

        at "$(ks_fmid 3)" "$XY"; sleep 0.6
        driver_input_seq down 1; sleep 0.15
        kill -STOP "$PID"
        driver_input_seq up 1 sleep 70 down 1; sleep 0.1
        kill -CONT "$PID"; sleep 0.2; driver_input_seq up 1; wait_for 0.6 "the second press in one frame"; ks_read
        [[ "$(XLANE)" == 0:0:0,2:0:0 ]] && pass "round $R: held, then up + down in one frame: a key on frame 3" || fail "round $R: no key on frame 3: [$(XLANE)]"
        [[ "$(XLANE)" != "$START" ]] && undo_to_start
    done
fi
assert_no_crash
draw_quit
rm -rf "$KS_DIR"
