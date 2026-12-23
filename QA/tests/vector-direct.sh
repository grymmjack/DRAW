#!/bin/bash
# =============================================================================
# vector-direct.sh - QA test: Direct Select, the white arrow (TOOLS/VECTOR-DIRECT, VECTOR-NODES)
#   1. A = the tool; a click on a fill takes the whole object (inside a group too), on a node
#      that node, on a line both its ends; Shift adds, a selecting box takes nodes of several
#   2. a node dragged lands on a pixel's edge / middle, one undo step; the arrow keys
#   3. Ctrl held: the other arrow, from both; a Ctrl+click on a segment adds a node
#   4. the right-click menu; Shift+C with no node = filled ellipse. (Types, handles, insert,
#      delete, break, join: vector-nodes.sh)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: Direct Select ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="40" height="40" fill="#ff0000"/>
<path id="p1" d="M100.5 80.5L120.5 40.5L140.5 80.5" fill="none" stroke="#00ff00"/>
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
c 40 60; w "$(nsel)" "1.1 1.2 1.3 1.4" "a click on a fill: the whole object"; screenshot "vector-direct-object"
c 20 40; w "$(nsel)" "1.1" "a click on a node"
sc 60 80; w "$(nsel)" "1.1 1.3" "Shift+click adds one"
sc 20 40; w "$(nsel)" "1.3" "Shift+click takes one away"
c 40 40; w "$(nsel)" "1.1 1.2" "a click on a side: its two ends"
c 230 50; w "$(nsel)" "5.1 5.2 5.3 5.4" "inside a group: its own object"
m 90 30 210 70; w "$(nsel)" "2.2 4.1 4.2 4.3 4.4" "a selecting box: nodes of two objects"

c 40 60; c 20 40; m 20 40 10 30; w "$(nodes 1)" "10,30 60,40 60,80 20,80" "a node dragged (no stroke: on the pixel edges)"
[[ "$(vx_obj 1)" == *" path "* ]] && pass "the rect is a path now" || fail "kind: $(vx_obj 1)"
undo; w "$(nodes 1)" "20,40 60,40 60,80 20,80" "one Ctrl+Z"; [[ "$(vx_obj 1)" == *" rect "* ]] && pass "a rect again" || fail "kind: $(vx_obj 1)"
c 120 40; m 120 40 123 30; w "$(nodes 2)" "100.5,80.5 123.5,30.5 140.5,80.5" "with a stroke: on a pixel's middle"
undo; k Left; w "$(nodes 2)" "100.5,80.5 119.5,40.5 140.5,80.5" "an arrow key"; undo
c 40 60; m 40 60 50 65; [[ "$(vx_obj 1)" == *" rect "*" 30 45 70 85 "* ]] && pass "the whole object dragged stays a rect" || fail "whole: $(vx_obj 1)"; undo


# Ctrl held: the other arrow. (Xvfb delivers a press with Ctrl held.)
c 120 40; with_mods ctrl click $(at 110 60; echo $AX $AY); wait_for 0.6 "ctrl click"; vx_settle; w "$(nodes 2 | wc -w)" 4 "Ctrl+click on a segment adds a node"; undo
c 40 60; at 230 50; with_mods ctrl click $AX $AY; wait_for 0.6 "ctrl click"; vx_settle
[[ "$(grep '^VECO ' "$VX_DUMP" | awk '$6 == 1 {print $2}')" == 3 ]] && pass "Ctrl held: the black arrow takes the group" || fail "ctrl: $(grep '^VECO ' "$VX_DUMP" | awk '{print $2 $6}' | tr '\n' ' ')"
k Escape; k v; at 230 50; with_mods ctrl click $AX $AY; wait_for 0.6 "ctrl click"; k a
w "$(nsel)" "5.1 5.2 5.3 5.4" "from the Move tool Ctrl is this arrow"

c 40 60; at 20 40; right_click $AX $AY; wait_for 0.6 "menu"; grep -q '^POPUP ' "$VX_DUMP" && pass "right-click: a menu" || { hover $((AX + 5)) $((AY + 5)); wait_for 0.3 "menu"; }
screenshot "vector-direct-menu"; k Escape
k Escape; w "$(nsel)" "" "Esc: no node"; k shift+c
[[ -z "$(grep -m1 '^VECD ' "$VX_DUMP")" ]] && pass "Shift+C with no node: the filled ellipse tool" || fail "Shift+C: $(grep -m1 '^VECD ' "$VX_DUMP")"
assert_no_crash
vx_done
