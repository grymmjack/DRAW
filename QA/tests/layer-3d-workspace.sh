#!/bin/bash
# =============================================================================
# layer-3d-workspace.sh - QA test: the 3D workspace (ASSETS/WORKSPACES/3d.workspace): Rotate, Scale,
#   Orbit Camera and Add Light in the toolbox and what they do on a 3D layer; the toolbox's Move
#   (and V) puts a drag back to moving; the 3D panel is open
# QA-OPTIONS: WORKSPACE=3d DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== the 3D workspace ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "3d-ws-fail"; }; }
st() { grep -m1 '^L3D ' "$VX_DUMP" | cut -d' ' -f$1; }      # 3 things 5 mode (1 move 2 turn 3 scale 4 camera)
btn() { # NAME: click it in the toolbox
    local x y w h; read -r x y w h <<< "$(awk -v n="$1" '$1 == "BTN" && $2 == "toolbox" && $6 == n {print $7, $8, $9, $10; exit}' "$VX_DUMP")"
    (( ${w:-0} > 0 )) || { fail "$1 is not in the toolbox"; return 1; }
    click $((x + w / 2)) $((y + h / 2)); wait_for 0.6 "$1"; vx_settle; }
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=160 --new-set HEIGHT=120 --model new --3d-set ADD=cube --3d-set VIEW=fit"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; vx_settle; screenshot "3d-workspace"
is "$(grep -c '^LPPV MODE=' "$VX_DUMP")" 1 "the 3D panel is open"
is "$(st 3) $(st 5)" "2 1" "a light and a cube, a drag moves"
btn cmd:3863; is "$(st 5)" 2 "ROTATE: a drag turns"; screenshot "3d-workspace-rotate"
btn move; is "$(st 5)" 1 "MOVE: a drag moves again"
btn cmd:3864; is "$(st 5)" 3 "SCALE"
park_mouse; key v; wait_for 0.6 "V"; vx_settle; is "$(st 5)" 1 "V: moves again"
btn cmd:3865; is "$(st 5)" 4 "ORBIT CAMERA"
btn cmd:3866; is "$(st 3)" 3 "ADD LIGHT"
btn picker; btn cmd:3863; is "$(st 5)" 2 "ROTATE from the Picker: turns (it takes the Move tool)"
key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(st 3)" 2 "Ctrl+Z: the light is gone"
assert_no_crash
vx_done
