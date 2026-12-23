#!/bin/bash
# =============================================================================
# vector-gradient.sh - QA test: the Gradient tool on a vector layer (TOOLS/VECTOR-GRAD)
#   1. Alt+G; a drag over an object that is not selected lays FG > BG on it, one undo step;
#      Shift holds it level
#   2. handles: an end dragged, the line dragged whole; Esc takes a drag back
#   3. stops: double-click on the line adds one, a drag moves it, off the line removes it, Del;
#      a click = FG, a right-click = BG, a palette chip while it is picked, a chip dropped on it
#      and on the line; the midpoint, and its double-click
#   4. radial: a circle, its second radius, Shift+drag = the focus; conical; repeat; reverse
#   5. on the stroke; two objects with one drag
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,COLORS=FGBG DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: the Gradient tool ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#00ff00"/>
<rect x="180" y="30" width="100" height="60" fill="#ffff00" stroke="#0000ff" stroke-width="4"/>
</svg>
S
v() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f4-; }                  # kind spread n stops
stops() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f7-; }
hc() { grep -m1 "^VGRH $1 " "$VX_DUMP" | awk '{printf "%.4g,%.4g\n", $5, $6}'; }    # handle -> its place on the canvas
hp() { read -r _ _ PX PY _ <<< "$(grep -m1 "^$1 $2 " "$VX_DUMP")"; }   # VGRS k -> PX PY on the screen
clk() { hp "$1" "$2"; click $PX $PY; wait_for 0.6 "clicked"; vx_settle; }
near() { (( $1 >= 485 && $1 <= 515 )) && pass "$2: $1" || fail "$2: '$1', wanted about 500"; }
fillk() { vx_obj $1 | awk '{print $9}'; }
wn() { # places, within a pixel (the pointer stands on half pixels at zoom 1)
    if awk -v a="$1" -v b="$2" 'BEGIN{n = split(a, p, /[ ,]/); m = split(b, q, /[ ,]/); if (n != m) exit 1; for (i = 1; i <= n; i++) if (p[i] - q[i] > 1.01 || q[i] - p[i] > 1.01) exit 1}'; then pass "$3: $1"; else w "$1" "$2" "$3"; fi; }
chip() { local a; read -r -a a <<< "$(grep -m1 '^PSTRIPG ' "$VX_DUMP")"
    if (( a[8] )); then CHX=$(( a[1] + a[3] / 2 )); CHY=$(( a[2] + $1 * a[4] + a[4] / 2 )); else CHX=$(( a[1] + $1 * a[3] + a[3] / 2 )); CHY=$(( a[2] + a[4] / 2 )); fi; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 2 ]] || { fail "the SVG's 2 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
chip 4; click $CHX $CHY; wait_for 0.5 "FG"; chip 1; right_click $CHX $CHY; wait_for 0.5 "BG"; vx_settle

# 1
k alt+g
w "$(grep -m1 '^VGR ' "$VX_DUMP")" "VGR 0 -1 0" "Alt+G: the Gradient tool, no gradient yet"
m 50 60 130 60
S0=$(stops); A=${S0:2:6}; B=${S0: -6}
w "$(v)" "1 0 2 0:$A;1000:$B" "a drag over the object: linear, two stops"
wn "$(hc 1) $(hc 2)" "50,60 130,60" "along the drag"
w "$(fillk 1)" "$(fillk 1)" "the fill"; [[ "$(fillk 1)" != "FF00FF00" ]] && pass "it is the fill now" || fail "the fill is still flat"
undo; w "$(fillk 1)" "FF00FF00" "Ctrl+Z: the flat fill again"
vn_at 50 50; a=$AX; b=$AY; vn_at 120 58; shift_drag $a $b $AX $AY; wait_for 0.6 "drag"; vx_settle
wn "$(hc 1) $(hc 2)" "50,50 120,50" "Shift: level"

# 2
m 120 50 130 80; wn "$(hc 1) $(hc 2)" "50,50 130,80" "its end dragged"
m 70 57.5 80 47.5; wn "$(hc 1) $(hc 2)" "60,40 140,70" "the line dragged: both ends"
vn_at 60 40; mouse_down $AX $AY; sleep 0.1; vn_at 80 80; hover $AX $AY; sleep 0.2; key Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle
wn "$(hc 1) $(hc 2)" "60,40 140,70" "Esc in a drag: as it was"
m 60 40 60 60; m 140 70 140 60; wn "$(hc 1) $(hc 2)" "60,60 140,60" "a level line"

# 3
vn_at 80 60; double_click $AX $AY; wait_for 0.8 "add"; vx_settle
w "$(v | cut -d' ' -f3)" "3" "a double-click on the line: a third stop"
hp VGRS 1; vn_at 100 60; drag $PX $PY $AX $AY; wait_for 0.6 "drag"; vx_settle
near "$(stops | tr ';' '\n' | sed -n 2p | cut -d: -f1)" "dragged along to the middle"
sleep 0.5; clk VGRS 1; w "$(stops | tr ';' '\n' | sed -n 2p | cut -d: -f2)" "$A" "a click on it: FG"
hp VGRS 1; right_click $PX $PY; wait_for 0.6 "right"; vx_settle; w "$(stops | tr ';' '\n' | sed -n 2p | cut -d: -f2)" "$B" "a right-click: BG"
chip 10; click $CHX $CHY; wait_for 0.6 "chip"; vx_settle; C=$(stops | tr ';' '\n' | sed -n 2p | cut -d: -f2)
[[ "$C" != "$A" && "$C" != "$B" ]] && pass "a palette chip while it is picked: $C" || fail "the chip did not reach the stop ($C)"
chip 4; hp VGRS 1; drag $CHX $CHY $PX $PY; wait_for 0.6 "drop"; vx_settle; w "$(stops | tr ';' '\n' | sed -n 2p | cut -d: -f2)" "$A" "a chip dropped on it"
chip 10; vn_at 120 60; drag $CHX $CHY $AX $AY; wait_for 0.6 "drop"; vx_settle
w "$(v | cut -d' ' -f3) $(stops | tr ';' '\n' | sed -n 3p | cut -d: -f2)" "4 $C" "a chip dropped on the line: a new stop of it"
k Delete; w "$(v | cut -d' ' -f3) $(vx_objs)" "3 2" "Del: the picked stop, not the object"
hp VGRS 1; vn_at 100 95; drag $PX $PY $AX $AY; wait_for 0.6 "off"; vx_settle; w "$(v)" "1 0 2 0:$A;1000:$B" "dragged off the line: gone"
hp VGRM 0; vn_at 80 60; drag $PX $PY $AX $AY; wait_for 0.6 "mid"; vx_settle; M=$(stops | cut -d';' -f1 | cut -d: -f3)
(( M >= 240 && M <= 260 )) && pass "the midpoint at a quarter: $M" || fail "midpoint: '$M' ($(stops))"
sleep 0.5; hp VGRM 0; double_click $PX $PY; wait_for 0.8 "mid"; vx_settle; w "$(stops)" "0:$A;1000:$B" "a double-click on it: the middle again"
screenshot "vector-gradient-linear"

# 4
vx_cmd "Gradient Tool: Radial"; vx_settle; wn "$(v | cut -d' ' -f1) $(hc 1) $(hc 2) $(hc 3)" "2 60,60 140,60 60,140" "RADIAL: from the start, a circle"
m 140 60 120 60; wn "$(hc 2) $(hc 3)" "120,60 60,120" "the radius: a circle still"
m 60 120 60 90; wn "$(hc 2) $(hc 3)" "120,60 60,90" "the second radius: an ellipse"
m 120 60 60 30; wn "$(hc 1) $(hc 2) $(hc 3)" "60,60 60,30 90,60" "turned"
vn_at 60 60; a=$AX; b=$AY; vn_at 70 50; shift_drag $a $b $AX $AY; wait_for 0.6 "focus"; vx_settle
wn "$(hc 4) $(hc 1)" "70,50 60,60" "Shift+drag from the middle: the focus"
m 70 50 60 60; wn "$(hc 4)" "" "dropped on the middle: gone"
undo; wn "$(hc 4)" "70,50" "Ctrl+Z: the focus is back"
screenshot "vector-gradient-radial"
vx_cmd "Gradient Tool: Conical"; vx_settle; w "$(v | cut -d' ' -f1)" "3" "CONICAL"
vx_cmd "Gradient Tool: Repeat"; vx_settle; w "$(v | cut -d' ' -f2)" "2" "REPEAT"
vx_cmd "Gradient Tool: Reverse"; vx_settle; w "$(stops)" "0:$B;1000:$A" "REVERSE"
screenshot "vector-gradient-conical"

# 5
c 230 60; w "$(vx_vec | awk '{print $3}')" "1" "a click selects the other object"
vx_cmd "Gradient Tool: On the Stroke"; m 180 60 280 60
[[ "$(vx_obj 2 | awk '{print $9}')" == FFFFFF00 && "$(vx_obj 2 | awk '{print $10}')" != FF0000FF ]] && pass "ON THE STROKE: the stroke, not the fill" || fail "stroke: $(vx_obj 2)"
vx_cmd "Gradient Tool: On the Fill"; vx_cmd "Gradient Tool: Linear"; k ctrl+a; w "$(vx_vec | awk '{print $3}')" "2" "Ctrl+A"
m 45 40 275 80; F1=$(fillk 1); F2=$(fillk 2); [[ -n "$F1" && "$F1" != FF* && "$F1" == "$F2" ]] && pass "one drag, both objects ($F1)" || fail "two objects: '$F1' '$F2'"
screenshot "vector-gradient-both"
assert_no_crash
vx_done
