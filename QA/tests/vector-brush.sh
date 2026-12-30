#!/bin/bash
# =============================================================================
# vector-brush.sh - QA test: the Brush tool on a vector layer (TOOLS/VECTOR-BRUSH)
#   1. a stroke is one path of a few nodes, one undo step; a straight one two nodes
#   2. a closed loop is closed and filled; a click a dot; Shift+click a line from the last end
#   3. the right button paints in BG; Esc takes a stroke back
#   4. more smoothing, fewer nodes (the bar's slider value from the dialog)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: the Brush ==="
echo '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"></svg>' > "$VX/a.svg"
# stroke BUTTON x,y x,y ...: canvas places
HOLD=""
stroke() { local b=$1 p n=0; shift; for p in "$@"; do vn_at ${p%,*} ${p#*,}
    if (( n++ == 0 )); then mouse_down $AX $AY $b; else hover $AX $AY; fi; sleep 0.03; done; [[ -n "$HOLD" ]] || mouse_up $b; wait_for 0.6 "stroke"; [[ -n "$HOLD" ]] || vx_settle; }
chip() { local a; read -r -a a <<< "$(grep -m1 '^PSTRIPG ' "$VX_DUMP")"
    if (( a[8] )); then CHX=$(( a[1] + a[3] / 2 )); CHY=$(( a[2] + $1 * a[4] + a[4] / 2 )); else CHX=$(( a[1] + $1 * a[3] + a[3] / 2 )); CHY=$(( a[2] + a[4] / 2 )); fi; }
nn() { vx_objs; }
count() { k a; c $2 $3; grep -c "^VECN $1 " "$VX_DUMP"; }
wave() { awk -v y=$1 'BEGIN{for (x = 20; x <= 220; x += 4) printf "%d,%d ", x, y + 25 * sin(x / 16)}'; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
chip 4; right_click $CHX $CHY; wait_for 0.5 "BG"; vx_settle
k b; grep -q '^SELBARC 238 ' "$VX_DUMP" && pass "the bar has SMOOTHING" || fail "no SMOOTHING on the bar"
stroke 1 $(wave 60); w "$(nn)" 1 "a stroke: one object"; info "$(vx_obj 1)"; screenshot "vector-brush-wave"
stroke 1 20,120 60,120 100,120 140,120; w "$(nn)" 2 "a straight stroke"
stroke 1 $(awk 'BEGIN{for (a = 0; a < 6.3; a += .15) printf "%d,%d ", 260 + 25 * cos(a), 120 + 25 * sin(a)}'); w "$(nn)" 3 "a loop"
[[ "$(vx_obj 3 | awk '{print $9}')" != - ]] && pass "the loop is filled ($(vx_obj 3 | awk '{print $9}'))" || fail "the loop: $(vx_obj 3)"
c 40 170; w "$(nn) $(vx_obj 4 | cut -d' ' -f5-8)" "4 40.5 170.5 40.51 170.5" "a click: a dot"
vn_at 120 170; shift_click $AX $AY; wait_for 0.6 "line"; vx_settle; w "$(nn) $(vx_obj 5 | cut -d' ' -f5-8)" "5 40.5 170.5 120.5 170.5" "Shift+click: a line from there"
stroke 3 160,170 180,175 200,170 220,175; w "$(nn)" 6 "the right button"; [[ "$(vx_obj 6 | awk '{print $(NF-1)}')" != "$(vx_obj 1 | awk '{print $(NF-1)}')" ]] && pass "in the other color" || fail "$(vx_obj 6)"
vn_at 159 181; LX=$AX; LY=$AY; snap_region $LX $LY 40 8 live0; L0=$SNAP_RESULT
HOLD=1; stroke 1 160,185 180,185 200,185; HOLD=""; w "$(vx_obj 7 | cut -d' ' -f5-8 | sed 's/\.[0-9]*//g')" "160 185 200 185" "the stroke in the making (the smoothing is somewhere on its way: whole pixels)"; snap_region $LX $LY 40 8 live1; assert_regions_differ "$L0" "$SNAP_RESULT" "it shows while it is drawn"; key Escape; wait_for 0.4 "esc"; mouse_up 1; wait_for 0.4 "up"; vx_settle; w "$(nn)" 6 "Esc: no object"
screenshot "vector-brush-all"
undo; undo; w "$(nn)" 4 "two undos"; k ctrl+y; w "$(nn)" 5 "redo"
N1=$(count 2 60 120 | tail -1); w "$N1" 2 "the straight one has two nodes"
N1=$(count 1 21 84 | tail -1); (( N1 >= 4 && N1 <= 14 )) && pass "the wave has $N1 nodes" || fail "the wave: $N1 nodes"
k b; vx_cmd "Brush Smoothing"; vx_ask_open; key ctrl+a; type_text 100; key Return Return; wait_for 0.6 "smooth"; vx_settle
stroke 1 $(wave 70); w "$(nn)" 6 "a second wave"; N2=$(count 6 20 94 | tail -1); (( N2 >= 2 && N2 < N1 )) && pass "with smoothing 100: $N2 nodes" || fail "smoothing 100: $N2 nodes (25: $N1)"
assert_no_crash
vx_done
