#!/bin/bash
# =============================================================================
# vector-fill-stroke.sh - QA test: the FILL AND STROKE panel (GUI/FILL-STROKE in the LAYER
#   PROPERTIES panel, on a vector layer)
#   1. nothing selected says so; an object's values show; another object's follow
#   2. a value turned goes to the object, one undo step; undo shows in the form
#   3. fill NONE > LINEAR makes a gradient with a row a stop; + STOP / X / REVERSE
#   4. two objects selected: one change goes to both, the other values stay
#   5. right-click on the Direct Select button shows / hides it
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: FILL AND STROKE ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="40" fill="#ff0000" stroke="#0000ff" stroke-width="2"/>
<path id="p1" d="M100 80L120 40L140 80" fill="none" stroke="#00ff00" stroke-width="4"/>
</svg>
S
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BW" ]] || { fail "no box for $1"; return 1; }; }
press() { box $1 || return; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "$1"; vx_settle; }
turn() { box $1 || return; hover $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "over $1"; $2 $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.5 "$1 $2"; vx_settle; }
wid() { vx_obj $1 | awk '{print $NF}'; }
fill() { vx_obj $1 | awk '{print $(NF-2)}'; }
rx() { grep -m1 '^VECK ' "$VX_DUMP" | cut -d' ' -f7; }
hist() { grep -m1 '^HIST ' "$VX_DUMP" | awk '{print $2}'; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
w "$(sed -n 's/^LPPM //p' "$VX_DUMP")" "SELECT AN OBJECT" "nothing selected"
k v; c 40 60
w "$(v F_KIND) $(v F_COLOR) $(v S_KIND) $(v WIDTH)" "FLAT #FF0000 FLAT 2" "the rect's values"
screenshot "vector-fill-stroke-rect"
H0=$(hist)
c 100 79; w "$(v F_KIND) $(v S_COLOR) $(v WIDTH)" "NONE #00FF00 4" "the line's values"
c 40 60
press TAB3; w "$(v TAB)" STYLE "the STYLE tab"
turn WIDTH scroll_up; w "$(wid 1) $(v WIDTH)" "2.5 2.5" "the wheel over WIDTH: 2.5, on the object"
turn CAP scroll_down; w "$(v CAP)" ROUND "the wheel over ENDS: ROUND"
turn CORNER scroll_down; w "$(v CORNER) $(rx)" "ROUND 4" "CORNERS: ROUND, radius 4"
screenshot "vector-fill-stroke-style"
w "$(hist)" $((H0 + 3)) "three undo steps"
undo; undo; undo; w "$(wid 1) $(v WIDTH) $(v CAP) $(v CORNER)" "2 2 BUTT SHARP" "three undos show in the form"
box OPACITY && drag $((BX + BW - 4)) $((BY + BH / 2)) $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.6 "opacity"; vx_settle
O=$(v OPACITY); (( O > 20 && O < 80 )) && pass "the OPACITY slider dragged: $O" || fail "opacity '$O'"
w "$(hist)" $((H0 + 1)) "the drag is one undo step"; undo; w "$(v OPACITY)" 100 "undone"

press TAB1; w "$(v TAB)" FILL "the FILL tab"
turn F_KIND scroll_down
w "$(v F_KIND) $(v F2_P)" "LINEAR 100" "the wheel over PAINT: LINEAR, a row for each stop"
w "$(v TAB)" FILL "the tab stays"
screenshot "vector-fill-stroke-linear"
C1=$(v F1_C); C2=$(v F2_C)
press F_FLIP; w "$(v F1_C) $(v F2_C)" "$C2 $C1" "REVERSE"
press F_ADD; w "$(v F2_P) $(v F3_P)" "50 100" "+ STOP: one in the middle"
turn F2_P scroll_up; w "$(v F2_P)" 51 "its place turned: 51"
screenshot "vector-fill-stroke-stops"
press F2_X; w "$(v F2_P) $(v F3_P)" "100 " "X: it is gone"
press F_TOOL; [[ "$(grep -m1 '^VGR ' "$VX_DUMP")" == "VGR 0 "* ]] && pass "EDIT: the Gradient tool" || fail "EDIT: $(grep -m1 '^VGR ' "$VX_DUMP")"
for i in 1 2 3 4 5; do undo; done; w "$(v F_KIND) $(v F_COLOR)" "FLAT #FF0000" "five undos: the flat red"

# the custom brush in tiles: Ctrl+B takes it, BRUSH lays it, FLIP X / Y turn its tiles over
pt() { grep -m1 '^VECP 1 0 ' "$VX_DUMP" | cut -d' ' -f7-10; }
# (made on the picture layer: on a vector layer the marquee picks objects)
row() { click $(( LP_X + LP_W / 2 )) $(( LP_Y + 26 + 20 * $1 )); wait_for 0.4 "layer row $1"; vx_settle; }
row 1; k b; c 200 100; k m; vn_at 194 94; X0=$AX; Y0=$AY; vn_at 210 110; drag $X0 $Y0 $AX $AY; wait_for 0.4 "marquee"; k ctrl+b; row 0; k v; c 40 60
press TAB1; press F_BRUSH; P="$(pt)"; w "$(v F_KIND) $P" "BRUSH 1 0 0 1" "FROM BRUSH: the custom brush in tiles"; screenshot "vector-fill-stroke-brush"
# the two buttons of the FROM row: whole, one beside or under the other, inside the panel
box F_TAKE && { X1=$BX Y1=$BY W1=$BW H1=$BH; }; box F_BRUSH; dk_p layerprops
(( W1 >= 38 && BW >= 34 && (BY >= Y1 + H1 || BX >= X1 + W1) && X1 + W1 <= P_X + P_W && BX + BW <= P_X + P_W )) && pass "DRAWER and BRUSH are whole and beside or under each other" || fail "FROM's buttons: $X1 $Y1 $W1 $H1 / $BX $BY $BW $BH in $P_X $P_W"
press F_PFLIPX; w "$(pt)" "-1 0 0 1" "FLIP X"
press F_PFLIPY; w "$(pt)" "-1 0 0 -1" "FLIP Y"
undo; undo; undo; w "$(v F_KIND) $(v F_COLOR)" "FLAT #FF0000" "three undos: the flat red"

k v; c 40 60; sc 100 79; w "$(v WIDTH)" 4 "both selected: the top one's values"
press TAB3; turn WIDTH scroll_up; w "$(wid 1) $(wid 2)" "4.5 4.5" "a width goes to both"
w "$(fill 1) $(fill 2)" "FFFF0000 -" "their fills stay"
undo; w "$(wid 1) $(wid 2)" "2 4" "one undo for both"
screenshot "vector-fill-stroke-two"
# the Direct Select button, right-clicked: the panel away and back, the tool as it was
rc() { read -r BX BY BW BH <<< "$(awk '$1=="BTN" && $2=="toolbox" && $4==30 || $1=="BTN" && $2=="toolbox" && $5==30 {print $7, $8, $9, $10}' "$VX_DUMP" | head -1)"; [[ -n "$BW" ]] || { fail "no Direct Select button"; return; }; right_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "right-click"; vx_settle; }
vis() { dk_p layerprops; echo "$P_SHOWN" | tr -d -; }
w "$(vis)" 1 "the panel shows"; rc; w "$(vis)" 0 "right-click on the Direct Select button: it goes"; rc; w "$(vis)" 1 "again: it is back"
assert_no_crash
vx_done
