#!/bin/bash
# =============================================================================
# layer-3d.sh - QA test: a 3D layer on the canvas (TOOLS/LAYER-3D, GUI/L3D-PROPS): click selects, a drag
#   moves, G / R / S with an axis and a number, middle drag and the wheel turn and move the camera, the
#   panel's numbers, adding, deleting, the tools and hotkeys it takes; each one undo step
# Dump: L3D slot things selected mode op frame; L3DC yaw pitch dist fov ortho tx ty tz;
#   L3DN i kind x y keys |name| px py pz rx ry rz sx sy sz
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== 3D layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "3d-fail"; }; }
st() { grep -m1 '^L3D ' "$VX_DUMP" | cut -d' ' -f$1; }      # 3 things 4 selected 5 mode 6 op
cam() { grep -m1 '^L3DC ' "$VX_DUMP" | cut -d' ' -f$1; }    # 2 yaw 3 pitch 4 dist
nums() { sed -n "s/^L3DN $1 .*|[^|]*| //p" "$VX_DUMP" | head -1; }
num() { nums $1 | cut -d' ' -f$2; }                          # 1-3 at 4-6 turned 7-9 scale
at() { sed -n "s/^L3DN $1 [0-9]* \([-0-9]*\) \([-0-9]*\) .*/\1 \2/p" "$VX_DUMP" | head -1; }
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
gt() { awk -v a="${1:-0}" -v b="${2:-0}" 'BEGIN { exit !(a + 0 > b + 0) }'; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BH" ]]; }
press() { # NAME: a button of the panel, scrolled to when it is out of sight
    local px py ph i; read -r _ _ px py _ ph _ <<< "$(grep -m1 '^LPP ' "$VX_DUMP")"
    for i in 1 2 3 4 5 6 7 8; do box "$1" || { fail "no box for $1"; return; }
        (( BY + BH > py + ph )) && { hover $((px + 40)) $((py + 60)); xdotool click 5; wait_for 0.3 "down"; vx_settle; continue; }
        (( BY < py + 12 )) && { hover $((px + 40)) $((py + 60)); xdotool click 4; wait_for 0.3 "up"; vx_settle; continue; }
        break; done
    click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.6 "$1"; vx_settle; }
k() { key "$1"; wait_for 0.6 "$1"; vx_settle; }
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=160 --new-set HEIGHT=120 --model new --3d-set ADD=cube --3d-set COLOR=#FF4040 --3d-set VIEW=fit"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle
is "$(st 3)" 2 "a light and a cube"; is "$(v KIND)" 0 "its panel: the cube"; screenshot "3d-start"
info "--- pointer ---"
read -r CX CY <<< "$(at 1)"; info "the cube is at $CX,$CY"
click $(vx_xy 4 116); wait_real 1 "beside it"; vx_settle; is "$(st 4)" -1 "a click beside it: nothing selected"
click $(vx_xy $((CX - 12)) $((CY + 4))); wait_for 0.6 "on it"; vx_settle; is "$(st 4)" 1 "a click on it selects it"
A="$(nums 1)"; drag $(vx_xy $((CX - 12)) $((CY + 6))) $(vx_xy $((CX - 42)) $((CY + 6))); wait_for 0.6 "drag"; vx_settle
B="$(nums 1)"; [[ "$A" != "$B" && "$(num 1 2)" == 0 ]] && pass "a drag moves it over the ground: $B" || fail "drag: '$A' -> '$B'"
screenshot "3d-moved"; k ctrl+z; is "$(nums 1)" "$A" "one step"; k ctrl+y; is "$(nums 1)" "$B" "Ctrl+Y"; k ctrl+z
info "--- keys ---"
hover $(vx_xy 80 60); T0="$(grep -m1 '^TOOL' "$VX_DUMP")"
key r; wait_for 0.4 "R"; key y; wait_for 0.3 "Y"; type_text "45"; wait_for 0.3 "45"; hover $(vx_xy 81 60); wait_for 0.3 "render"; screenshot "3d-turning"; is "$(st 6)" 2 "R: turning"
key Return; wait_for 0.6 "Enter"; vx_settle; is "$(num 1 5)" 45 "R Y 45 Enter"; is "$(st 6)" 0 "done"
is "$(grep -m1 '^TOOL' "$VX_DUMP")" "$T0" "R did not pick the Rect tool"
key g; wait_for 0.4 "G"; key z; wait_for 0.3 "Z"; type_text "-1.5"; key Return; wait_for 0.6 "Enter"; vx_settle; is "$(num 1 3)" -1.5 "G Z -1.5"
key s; wait_for 0.4 "S"; type_text "2"; wait_for 0.3 "2"; key Escape; wait_for 0.6 "Esc"; vx_settle; is "$(num 1 7)" 1 "S 2 Esc: as it was"
k ctrl+z; is "$(num 1 3) $(num 1 5)" "0 45" "Ctrl+Z: the move only"; k ctrl+z; is "$(num 1 5)" 0 "and the turn"
info "--- camera ---"
Y0="$(cam 2)"; D0="$(cam 4)"; read -r X1 Y1 <<< "$(vx_xy 40 100)"
hover $X1 $Y1; xdotool mousedown 2; wait_for 0.2 "down"; hover $((X1 + 60)) $Y1; wait_for 0.3 "turned"; xdotool mouseup 2; wait_for 0.6 "up"; vx_settle
[[ "$(cam 2)" != "$Y0" ]] && pass "middle drag turns the camera: $Y0 -> $(cam 2)" || fail "the camera stayed at $Y0"
hover $X1 $Y1; xdotool click 5; wait_for 0.8 "wheel"; vx_settle; gt "$(cam 4)" "$D0" && pass "the wheel goes away: $D0 -> $(cam 4)" || fail "the wheel: $D0 -> $(cam 4)"
wait_for 0.8 "timer: recorded"; click $(vx_xy 4 116); wait_real 1 "the camera"; press ISO; is "$(cam 2) $(cam 3) $(cam 6)" "45 30 1" "ISO 2:1"; screenshot "3d-iso"
info "--- panel ---"
press ADD_SPHERE; is "$(st 3) $(st 4)" "3 2" "BALL: added and selected"; is "$(v PX)" 0 "its numbers"
k Delete; is "$(st 3)" 2 "Delete takes it out"; k ctrl+z; is "$(st 3)" 3 "Ctrl+Z: back"
click $(vx_xy 4 116); wait_for 0.6 "nothing"; vx_settle; is "$(v KIND)" -1 "nothing selected: the camera's panel"; screenshot "3d-panel"
k b; click $(vx_xy 100 100); wait_for 0.5 "Brush"; vx_settle; is "$(st 3)" 3 "the Brush does not paint on it"
assert_no_crash
vx_done
