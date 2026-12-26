#!/bin/bash
# =============================================================================
# arrow-tap-slow-frame.sh - QA test: an arrow tapped within one slow frame still nudges
# (INPUT/INPUT INPUT_arrow%).
#
# The nudges ask which arrows are down now, once a frame: a tap that began and ended
# between two asks did nothing (rec-tools on a busy machine, 2026-12-26). Here DRAW is
# frozen (SIGSTOP) while the key is tapped. A Move tool nudge on an armed layer keys X,
# so its value counts the steps.
#   - Right tapped while frozen: one step, each time
#   - Shift+Right while frozen: Shift is up again when it is read - no plain step instead
#   - Right as usual, and held: one step
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=0 LAYER_THUMBNAILS=0
# QA-OS: linux
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== An arrow tapped within one slow frame ==="

RT_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
RT_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
RT_DIR="/tmp/draw-qa-rectools-$$"
mkdir -p "$RT_DIR"
magick -size 64x16 xc:none -fill '#c04040' -draw 'rectangle 2,3 5,12' -fill '#40c040' -draw 'rectangle 21,3 24,12' "PNG32:$RT_DIR/plain.png"
python3 "$RT_PY" put "$RT_DIR/plain.png" "$RT_DIR/sheet.png" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,16,16,0,0,4,1,10,0,0).hex())")"

rt_line() { grep -m1 "^$1 " "$RT_DUMPF" 2>/dev/null; }
rt_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.25 "render"; } >&2
    read -r _ _ A_COUNT A_CUR _ <<< "$(rt_line ANIM)"
    C="$(rt_line ANIMC | cut -d' ' -f2-)"
    LLN="$(rt_line LLN | cut -d' ' -f5-)"
    DOT=$(rt_line XLREC | tr ' ' '\n' | grep '^1:' | cut -d: -f2)
    read -r _ V_ZOOM V_OX V_OY V_TOOL _ <<< "$(rt_line VIEW)"
    read -r _ LPX _ <<< "$(rt_line LPREC)"
    read -r _ LPTOP LPRH _ <<< "$(rt_line LPGEO)"
    read -r _ CVX CVY _ <<< "$(rt_line CVORG)"
    read -r _ H_CUR H_N _ <<< "$(rt_line HIST)"
    read -r _ XF_ON XF_MODE XF_Q _ <<< "$(rt_line XFQ)"
    XQ=($(rt_line XFQ | cut -d' ' -f4-))
}
rt_lane() { # LANE -> "frame:value:ease,..." of that lane, or empty
    tr ' ' '\n' <<< "$LLN" | grep "^$1=" | cut -d= -f2
}
rt_key() { park_mouse; key "$1"; wait_for 0.6 "$1"; }
rt_cmd() {
    park_mouse; key question; wait_for 1.0 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 1.0 "$1"
}
rt_s() { echo "lanes [${LLN}] dot ${DOT:-?} tool ${V_TOOL:-?}"; }

draw_quit
draw_settle
DRAW_EXTRA_ARGS="$RT_DIR/sheet.png"
draw_launch 15
wait_for 1.5 "Sheet loaded"
assert_no_crash
rt_key ctrl+0
rt_read
C0="$C"
if [[ "$A_COUNT" != 4 || "$A_CUR" != 1 ]]; then
    fail "start: $A_COUNT frames, current '${A_CUR:-}'"
else
    rt_cmd "arm layer for recording"; rt_read
    [[ "$DOT" == 3 ]] || fail "arming: dot '${DOT:-}'"
    rt_key v
    PID=$DRAW_PID
    at_x() { [[ "$(rt_lane 1)" == 0:$1:* ]]; }
    tap() { local k i ks; IFS=+ read -ra ks <<< "$1"; for k in "${ks[@]}"; do raw_key down "$k"; done; for (( i = ${#ks[@]} - 1; i >= 0; i-- )); do raw_key up "${ks[$i]}"; done; }
    frozen() { park_mouse; sleep 0.5; kill -STOP "$PID"; tap "$1"; sleep 0.1; kill -CONT "$PID"; wait_for 0.6 "$1 in one frame"; rt_read; }
    for R in 1 2 3 4; do
        frozen Right
        at_x "$R" && pass "tap $R while DRAW was busy: X = $R" || fail "tap $R while DRAW was busy: X '$(rt_lane 1)', wanted $R - $(rt_s)"
    done
    frozen shift+Right
    at_x 4 && pass "Shift+Right in one frame: no plain step instead" || fail "Shift+Right in one frame: X '$(rt_lane 1)', wanted 4"
    for R in 5 6 7; do
        rt_key Right; rt_read
        at_x "$R" && pass "Right as usual: one step (X = $R)" || fail "Right as usual: X '$(rt_lane 1)', wanted $R"
    done
    park_mouse; raw_key down Right; sleep 0.15; raw_key up Right; wait_for 0.6 "held"; rt_read
    at_x 8 && pass "Right held a moment: one step (X = 8)" || fail "Right held a moment: X '$(rt_lane 1)', wanted 8"
fi
assert_no_crash
draw_quit
rm -rf "$RT_DIR"
