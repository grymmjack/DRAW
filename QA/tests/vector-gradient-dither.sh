#!/bin/bash
# =============================================================================
# vector-gradient-dither.sh - QA test: a gradient bin's dither on a vector object
#   1. the bin laid; its dither set in the GRADIENT EDITOR: the object has it when that closes
#   2. it stays through Ctrl+Z / Ctrl+Y and in the object's own handles
# QA-LAUNCH: self   (its own file)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DRAWER_MINI_PALETTE=0 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
vn_helpers
info "=== vector layers: a gradient's dither ==="
echo '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><rect x="40" y="30" width="100" height="60" fill="#00ff00"/></svg>' > "$VX/a.svg"
di() { grep -m1 '^VGRD ' "$VX_DUMP" | cut -d' ' -f2-; }   # mode + 1, strength (0 0 = none)
sel() { grep -m1 '^GRADSEL ' "$VX_DUMP" | awk '{print $4}'; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k f; k F2; vx_settle
read -r _ X Y W H <<< "$(grep -m1 '^DRWB ' "$VX_DUMP")"; X=$(( X + W / 2 )); Y=$(( Y + H / 2 ))
click $X $Y; wait_for 0.6 "bin 1"; c 90 60; vx_settle
w "$(di)" "0 0" "laid from a bin with no dither"
right_click $X $Y; wait_for 0.6 "its menu"; vx_settle
read -r _ _ PX PY PW PH <<< "$(grep -m1 '^POPUP' "$VX_DUMP")"; click $(( PX + PW / 2 )) $(( PY + 8 )); wait_for 1 "GRADIENT EDITOR"
aw_click DITHER; key Down; wait_for 0.2 "the next"; key Return; wait_for 0.6 "its dither"; screenshot "vector-gradient-dither-editor"
key Return; wait_for 0.8 "OK"; vx_settle
w "$(sel)" "0" "the bin: ORDERED 2X2"
w "$(di | cut -d' ' -f1)" "1" "the object has it too"; D=$(di); screenshot "vector-gradient-dither"
undo; w "$(di)" "0 0" "Ctrl+Z: smooth again"
key ctrl+y; wait_for 0.5 "redo"; vx_settle; w "$(di)" "$D" "Ctrl+Y"
assert_no_crash
vx_done
