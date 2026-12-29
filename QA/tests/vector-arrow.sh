#!/bin/bash
# =============================================================================
# vector-arrow.sh - QA test: the black arrow (the Move tool on a vector layer; TOOLS/VECTOR-ARROW)
#   1. click selects, Shift+click adds / takes away, a click on nothing selects nothing
#   2. a selecting box, also from off the canvas; Ctrl+A
#   3. drag = whole pixels, one undo step; the arrow keys, Shift+arrow; Alt+drag = a copy
#   4. the box's corner handle scales; a second click: rotate / skew handles; H flips
#   5. Delete; Ctrl+C / Ctrl+V
#   6. a group (from an SVG): one click = the group, double-click enters it, Esc leaves it
#   7. Edit > Transform > Distort: the overlay's corner moved, Enter; Esc puts it back
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: the black arrow ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="20" fill="#ff0000"/>
<rect id="r2" x="100" y="40" width="40" height="20" fill="#00ff00"/>
<rect id="r3" x="110" y="45" width="40" height="30" fill="#0000ff"/>
<g id="g1"><rect id="r4" x="180" y="100" width="20" height="20" fill="#ffff00"/><rect id="r5" x="220" y="100" width="20" height="20" fill="#00ffff"/></g>
</svg>
S
at() { read -r AX AY <<< "$(vx_xy $1 $2)"; }
c() { at $1 $2; click $AX $AY; wait_for 0.6 "clicked"; vx_settle; }
m() { local mods=$1 a b; at $2 $3; a=$AX; b=$AY; at $4 $5; if [[ $mods == - ]]; then drag $a $b $AX $AY; else with_mods $mods drag $a $b $AX $AY; fi; wait_for 0.6 "dragged"; vx_settle; }
sel() { grep '^VECO ' "$VX_DUMP" | awk '$6 == 1 {printf "%s%s", (n++ ? "," : ""), $2}'; } # the numbers of the selected
wsel() { local h; h=$(sel); [[ "$h" == "$1" ]] && pass "$2: object ${h:-none}" || { fail "$2: selected '$h', wanted '$1' (VEC $(vx_vec) / $(grep -m1 '^VECS' "$VX_DUMP"))"; screenshot "vector-arrow-fail"; }; }
box() { vx_obj $1 | awk '{print $5, $6, $7, $8}'; }
wbox() { local h; h=$(box $1); [[ "$h" == "$2" ]] && pass "$3: $h" || { fail "$3: $h, wanted $2"; screenshot "vector-arrow-fail"; }; }
hnd() { grep -m1 "^$1 $2 " "$VX_DUMP" | cut -d' ' -f3-; }
undo() { park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle; }

draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 6 ]] || { fail "the SVG's 6 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
key v; wait_for 0.5 "the Move tool"
c 30 50; wsel 1 "a click selects"
at 105 42; shift_click $AX $AY; wait_for 0.6 "shift"; vx_settle; wsel 1,2 "Shift+click adds"
at 30 50; shift_click $AX $AY; wait_for 0.6 "shift"; vx_settle; wsel 2 "Shift+click takes away"
c 130 50; wsel 3 "the top one of two"
c 10 150; wsel "" "a click on nothing"
m - 90 30 160 90; wsel 2,3 "a selecting box"
R=($(grep -m1 '^CANVR ' "$VX_DUMP")); at 65 65; X=$(( R[1] - 12 )); Y=$(( R[2] + 20 ))
drag $X $Y $AX $AY; wait_for 0.6 "box"; vx_settle; wsel 1 "a selecting box from off the canvas"
key ctrl+a; wait_for 0.6 "all"; vx_settle; wsel 1,2,3,4 "Ctrl+A"

c 10 150; c 30 50
m - 30 50 37 61; wbox 1 "27 51 67 71" "a drag moves by whole pixels"
undo; wbox 1 "20 40 60 60" "one Ctrl+Z puts it back"
wsel 1 "still selected"
key Right; wait_for 0.4 "nudge"; key shift+Down; wait_for 0.4 "nudge"; vx_settle
N=($(box 1)); [[ ${N[0]} == 21 ]] && (( N[1] > 41 )) && pass "Right, Shift+Down: ${N[*]}" || fail "nudge: ${N[*]}"
undo; undo; wbox 1 "20 40 60 60" "two undos"
at 30 50; A=$AX; B=$AY; at 30 70; C=$AX; D=$AY; at 30 90 # (under Xvfb a press with Alt held never reaches DRAW: Alt goes down in the drag)
mouse_down $A $B; sleep 0.1; hover $C $D; raw_key down alt; sleep 0.2; hover $AX $AY; sleep 0.1; mouse_up; sleep 0.1; raw_key up alt; wait_for 0.6 "a copy"; vx_settle
[[ "$(vx_objs)" == 7 ]] && wbox 2 "20 80 60 100" "Alt+drag: a copy" || fail "Alt+drag: $(vx_objs) objects"
undo; [[ "$(vx_objs)" == 6 ]] && pass "one undo takes the copy away" || fail "undo of the copy: $(vx_objs)"

c 10 150; c 30 50
read -r HX HY <<< "$(hnd VECH 4)"; at 0 0; A=$AX; at 20 10; D=$(( AX - A )); at 0 0; B=$AY; at 20 10; E=$(( AY - B ))
drag $HX $HY $(( HX + D )) $(( HY + E )); wait_for 0.6 "scaled"; vx_settle; wbox 1 "20 40 80 70" "the corner handle scales"
undo
at 30 50; click $AX $AY; wait_for 0.6 "again"; vx_settle
grep -q '^VECS 1 ' "$VX_DUMP" && pass "a second click: rotate + skew handles" || fail "second click: $(grep '^VECS' "$VX_DUMP")"
screenshot "vector-arrow-turn"
read -r HX HY <<< "$(hnd VECH 1)"; drag $HX $HY $(( HX + D )) $HY; wait_for 0.6 "skewed"; vx_settle; wbox 1 "20 40 80 60" "the top handle skews"
undo; at 40 50; CX=$AX; CY=$AY; read -r HX HY <<< "$(hnd VECH 2)"
at 140 150; ZX=$(( AX - CX )); ZY=$(( AY - CY )) # (100 canvas pixels each way: --new vga shows them taller than wide)
with_mods shift drag $HX $HY $(( CX - (HY - CY) * ZX / ZY )) $(( CY + (HX - CX) * ZY / ZX )); wait_for 0.6 "turned"; vx_settle; wbox 1 "30 30 50 70" "a corner turns it (Shift: 15 degree steps)"
undo
key ctrl+c; wait_for 0.5 "copy"; at 100 120; hover $AX $AY; key ctrl+v; wait_for 0.8 "paste"; vx_settle
[[ "$(vx_objs)" == 7 ]] && wbox 7 "80 110 120 130" "Ctrl+C, Ctrl+V: at the pointer" || fail "paste: $(vx_objs) objects"
key Delete; wait_for 0.6 "delete"; vx_settle; [[ "$(vx_objs)" == 6 ]] && pass "Delete" || fail "Delete: $(vx_objs)"

c 190 110; wsel 4 "a click in a group = the group"; wbox 4 "180 100 240 120" "its box"
at 190 110; double_click $AX $AY; wait_for 0.8 "enter"; vx_settle; wsel 5 "a double-click enters it"
[[ "$(vx_vec)" == *" $(vx_obj 4 | cut -d' ' -f1)" ]] && pass "the entered group" || fail "entered: $(vx_vec)"
key Escape; wait_for 0.5 "leave"; vx_settle; wsel 4 "Esc: out of it, the group selected"
key Escape; wait_for 0.5 "none"; vx_settle; wsel "" "Esc again: nothing"

c 30 50; vx_cmd "distort"; vx_settle
if [[ -n "$(hnd VECT 2)" ]]; then
    read -r HX HY <<< "$(hnd VECT 2)"; drag $HX $HY $(( HX + D )) $(( HY + E )); wait_for 0.6 "corner"; screenshot "vector-arrow-distort"
    key Return; wait_for 0.8 "commit"; vx_settle; wbox 1 "20 40 80 70" "Distort: a corner of the overlay moved"
    [[ "$(vx_obj 1)" == *" path "* ]] && pass "a path now" || fail "kind: $(vx_obj 1)"
    undo; wbox 1 "20 40 60 60" "undo"
    vx_cmd "distort"; vx_settle; read -r HX HY <<< "$(hnd VECT 2)"; drag $HX $HY $(( HX + D )) $HY; wait_for 0.5 "corner"; key Escape; wait_for 0.6 "cancel"; vx_settle; wbox 1 "20 40 60 60" "Esc: as it was"
    at 30 50; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "red"; P=$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6); [[ "$P" == FF0000 ]] && pass "and drawn" || fail "pixel $P"
else fail "no Transform overlay: $(vx_vec)"; fi
screenshot "vector-arrow-end"
assert_no_crash
vx_done
