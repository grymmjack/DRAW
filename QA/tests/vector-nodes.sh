#!/bin/bash
# =============================================================================
# vector-nodes.sh - QA test: what Direct Select does to nodes (TOOLS/VECTOR-DIRECT, VECTOR-NODES)
#   1. types (Shift+S / Y / A / C), H hides the handles, a handle dragged turns the other
#   2. Alt: a drag pulls handles out, a click takes them away
#   3. Ins, Backspace / Del with the refit, Shift+B breaks, Shift+J joins, Shift+U / Shift+L
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: nodes ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="40" fill="#ff0000"/>
<path id="p1" d="M100 80L120 40L140 80" fill="none" stroke="#00ff00"/>
<g id="g1"><rect id="r4" x="180" y="40" width="20" height="20" fill="#ffff00"/><rect id="r5" x="220" y="40" width="20" height="20" fill="#00ffff"/></g>
<path id="q1" d="M20.5 150.5L60.5 150.5" fill="none" stroke="#0000ff"/>
<path id="q2" d="M100.5 150.5L140.5 170.5" fill="none" stroke="#0000ff"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 7 ]] || { fail "the SVG's 7 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k a; [[ "$(grep -m1 '^VECD ' "$VX_DUMP")" == "VECD 0 0 1 46 "* ]] && pass "A: Direct Select" || fail "A: $(grep -m1 '^VECD ' "$VX_DUMP")"
c 120 40; k shift+s; w "$(types 2)" "010" "Shift+S: smooth"; w "$(hs)" 2 "its two handles show"; screenshot "vector-direct-smooth"
k h; w "$(hs)" 0 "H hides them"; k h; w "$(hs)" 2 "H again"
read -r _ _ _ _ X1 Y1 <<< "$(grep '^VECNH 2 2 2 ' "$VX_DUMP")"; at 135 25; drag $X1 $Y1 $AX $AY; wait_for 0.6 "handle"; vx_settle
read -r _ _ _ _ X2 Y2 <<< "$(grep '^VECNH 2 2 2 ' "$VX_DUMP")"; read -r _ _ _ _ X3 Y3 <<< "$(grep '^VECNH 2 2 1 ' "$VX_DUMP")"; read -r _ _ _ NX NY _ <<< "$(grep '^VECN 2 2 ' "$VX_DUMP")"
(( Y2 < NY && Y3 > NY && X2 > NX && X3 < NX )) && pass "a smooth node's other handle turns with it" || fail "handles $X2,$Y2 / $X3,$Y3 about $NX,$NY"
k shift+y; w "$(types 2)" "020" "Shift+Y: symmetric"; k shift+a; w "$(types 2)" "030" "Shift+A: auto"; k shift+c; w "$(types 2)" "000" "Shift+C: cusp"
for i in 1 2 3 4 5; do undo; done; w "$(nodes 2) $(hs)" "100,80 120,40 140,80 0" "undone"

# Alt goes down after the button: the harness's window manager keeps a press made with Alt held
altnode() { mouse_down $1 $2; sleep 0.1; raw_key down alt; sleep 0.2; [[ -n "${3:-}" ]] && { hover $(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 )); sleep 0.1; hover $3 $4; sleep 0.1; }; mouse_up; sleep 0.1; raw_key up alt; wait_for 0.6 "alt"; vx_settle; }
at 120 40; A=$AX; B=$AY; at 135 40; altnode $A $B $AX $AY; w "$(types 2) $(hs) $(nodes 2)" "020 2 100,80 120,40 140,80" "Alt + a drag from a node pulls both handles out"
altnode $A $B; w "$(types 2) $(hs)" "000 0" "Alt+click: a corner again"; undo; undo

c 40 40; k Insert; w "$(nodes 1)" "20,40 40,40 60,40 60,80 20,80" "Ins: a node in the middle of the side"
c 40 40; k BackSpace; w "$(nodes 1)" "20,40 60,40 60,80 20,80" "Backspace takes it out"
c 120 40; k Delete; w "$(nodes 2)" "100,80 140,80" "Del: a line is left"; undo
c 60 40; k shift+b; w "$(nodes 1)" "60,40 60,80 20,80 20,40 60,40" "Shift+B opens the path"
m 60 40 70 30; [[ "$(nodes 1)" == "70,30 "* ]] && pass "its ends come apart" || fail "apart: $(nodes 1)"
undo; m 50 30 68 50; k shift+j; w "$(nodes 1)" "60,40 60,80 20,80 20,40" "Shift+J closes it"
c 60.5 150.5; sc 100.5 150.5; w "$(nsel)" "6.2 7.1" "the ends of two paths"
k shift+j; w "$(nodes 6)" "20.5,150.5 60.5,150.5 100.5,150.5 140.5,170.5" "Shift+J: one path"; [[ "$(vx_objs)" == 6 ]] && pass "one object less" || fail "objects $(vx_objs)"
c 80 150.5; k shift+u; w "$(hs)" 2 "Shift+U: a curve with handles"
m 80 150.5 80 120; grep -q '^VECNH 6 2 2 ' "$VX_DUMP" && read -r X1 Y1 X2 Y2 _ <<< "$(vx_obj 6 | cut -d' ' -f5-)" && awk -v y="$Y1" 'BEGIN{exit !(y < 128)}' && pass "a curve dragged bends (top at $Y1)" || fail "bend: $(vx_obj 6)"
screenshot "vector-direct-bend"
k shift+l; w "$(hs)" 0 "Shift+L: a line again"

assert_no_crash
vx_done
