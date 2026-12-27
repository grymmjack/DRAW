#!/bin/bash
# =============================================================================
# key-tap-slow-frame.sh - QA test: > and < tapped within one slow frame still rotate
# (INPUT/INPUT INPUT_key%; the arrows: arrow-tap-slow-frame.sh)
#
# They are no bindings: DRAW asks once a frame if they are down, and a tap between two asks
# did nothing (vector-convert on a busy machine, 2026-12-26). Here DRAW is frozen (SIGSTOP)
# while the key is tapped.
#   - > while frozen: 90 degrees, once; < while frozen: back
#   - > as usual and held a moment: once each
#   - Ctrl+Shift+. while frozen is not a >
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-OS: linux
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== > and < tapped within one slow frame ==="
echo '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><rect id="r1" x="200" y="70" width="80" height="30" fill="#aa5500"/></svg>' > "$VX/a.svg"
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
box() { vx_obj 1 | awk '{print $5, $6, $7, $8}'; }
is() { [[ "$(box)" == "$1" ]] && pass "$2: $1" || { fail "$2: '$(box)', wanted '$1'"; screenshot "key-tap-fail"; }; }
tap() { local k i ks; IFS=+ read -ra ks <<< "$1"; for k in "${ks[@]}"; do raw_key down "$k"; done; for (( i = ${#ks[@]} - 1; i >= 0; i-- )); do raw_key up "${ks[$i]}"; done; }
frozen() { sleep 0.5; kill -STOP "$DRAW_PID"; tap "$1"; sleep 0.1; kill -CONT "$DRAW_PID"; wait_for 0.6 "$1 in one frame"; vx_settle; }
FLAT="200 70 280 100"; UP="225 45 255 125"

key v; wait_for 0.4 "Move"; c 240 85; is "$FLAT" "the box picked"
for R in 1 2; do
    frozen shift+period; is "$UP" "> while DRAW was busy ($R)"
    frozen shift+comma; is "$FLAT" "< while DRAW was busy ($R)"
done
frozen ctrl+shift+period; is "$FLAT" "Ctrl+Shift+. is not a >"
key shift+period; wait_for 0.6 ">"; vx_settle; is "$UP" "> as usual: once"
raw_key down shift; raw_key down comma; sleep 0.15; raw_key up comma; raw_key up shift; wait_for 0.6 "held"; vx_settle; is "$FLAT" "< held a moment: once"
assert_no_crash
draw_quit
