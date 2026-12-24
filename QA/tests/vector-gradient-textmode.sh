#!/bin/bash
# =============================================================================
# vector-gradient-textmode.sh - QA test: the Gradient tool on a TEXTMODE layer (TOOLS/VECTOR-GRAD)
#   1. Alt+G with nothing typed; a drag from cell 4 to cell 43 (44 is under the right dock) lays the shade ramp as the
#      TEXTMODE GRADIENT does; the handles stay, an end dragged lays it again over the cells
#      that were there; Ctrl+Z a step at a time
#   2. a stop added in the line and coloured shows in the cells
#   3. only the selected cells; a click lays it across the grid
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE ANTIALIAS=FALSE TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the Gradient tool on a TEXTMODE layer ==="
row() { local l; l=$(grep -m1 "^TMCR $1 " "$VX_DUMP"); echo "${l#*|}"; }
cellv() { local r; r=$(row "$2"); echo "${r:$(( $1 * 4 )):4}"; }
cells() { local c o=""; for c in 2 14 24 34 47; do o+="$(cellv $c $1) "; done; echo "${o% }"; }
CW=8; md() { m $(( $1 * CW + 4 )) $(( $2 * 16 + 8 )) $(( $3 * CW + 4 )) $(( $4 * 16 + 8 )); }   # cell -> cell
hp() { read -r _ _ PX PY _ <<< "$(grep -m1 "^$1 $2 " "$VX_DUMP")"; }
stops() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f7-; }
dk_begin
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--textmode ansi"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key Escape; wait_for 0.6 "no text edit"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
read -r _ _ G_C G_R CW _ <<< "$(grep -m1 '^TMHG ' "$VX_DUMP")"; w "$G_C $G_R" "80 25" "an 80 x 25 page (cells $CW wide)"
# 1
k alt+g; w "$(grep -m1 '^VGR ' "$VX_DUMP")" "VGR 0 -1 0" "Alt+G: the Gradient tool"
md 4 12 43 12; R=$(cells 3)
[[ "$(printf '%s\n' $R | sort -u | wc -l)" == 5 && "$R" == "$(cells 20)" ]] && pass "a drag lays five steps, every row alike: $R" || fail "laid: $R / $(cells 20)"
w "$(grep -c '^VGRH ' "$VX_DUMP")" "2" "its handles stay"
md 43 12 14 12; T=$(cells 3); [[ "$(cellv 24 3)" == "$(cellv 47 3)" && "$T" != "$R" ]] && pass "the end dragged: laid again ($T)" || fail "after the end: $T"
undo; w "$(cells 3)" "$R" "Ctrl+Z: the first line again"
undo; w "$(cellv 24 3)" "...." "Ctrl+Z: no gradient"
# 2
md 4 12 43 12; vn_at $(( 16 * CW + 4 )) 200; double_click $AX $AY; wait_for 0.8 "add"; vx_settle; w "$(grep -c '^VGRS ' "$VX_DUMP")" "3" "a double-click on the line: a stop"
P=$(cells 3); read -r -a a <<< "$(grep -m1 '^PSTRIPG ' "$VX_DUMP")"
if (( a[8] )); then X=$(( a[1] + a[3] / 2 )); Y=$(( a[2] + 12 * a[4] + a[4] / 2 )); else X=$(( a[1] + 12 * a[3] + a[3] / 2 )); Y=$(( a[2] + a[4] / 2 )); fi
click $X $Y; wait_for 0.8 "chip"; vx_settle; [[ "$(cells 3)" != "$P" && "$(cellv 2 3 | sed "s/\(..\).\(.\)/\1\2/")" == "${P:0:2}${P:3:1}" ]] && pass "a chip colours it: $(cells 3), $(stops)" || fail "chip: $(cells 3) was $P, $(stops)"
screenshot "vector-gradient-textmode"
undo; undo; undo; w "$(cellv 24 3)" "...." "three Ctrl+Z: empty again"
# 3
key m; wait_for 0.5 "Marquee"; md 10 5 29 9; vx_settle; k alt+g; md 10 7 29 7
[[ "$(cellv 12 7)" != "...." && "$(cellv 12 3)" == "...." && "$(cellv 40 7)" == "...." && "$(cellv 12 12)" == "...." ]] && pass "only the selected cells" || fail "selected: $(cellv 12 7) $(cellv 12 3) $(cellv 40 7) $(cellv 12 12)"
undo; k ctrl+d; w "$(cellv 12 7)" "...." "Ctrl+Z: empty"; sleep 0.5; c 324 200
[[ "$(cellv 0 0)" != "$(cellv 79 0)" && "$(cellv 0 0)" != "...." && "$(cellv 79 24)" != "...." ]] && pass "a click: across the grid" || fail "click: $(cellv 0 0) $(cellv 79 0)"
assert_no_crash
vx_done
