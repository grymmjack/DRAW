#!/bin/bash
# =============================================================================
# vector-corners.sh - QA test: corners per node (TOOLS/VECTOR-DIRECT, VECTOR-NODES)
#   1. a selected corner has a handle; dragged it rounds the corner, and undo is one step
#   2. all four corners of a rect: it stays a rect with a radius
#   3. Shift+K and the commands: round, chamfer, inverted, sharp; the radius asked for
#   4. the black arrow: every corner of the object; the pixels are cut
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: corners ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="20" y="40" width="60" height="60" fill="#ff0000"/>
<path id="p1" d="M120 100L150 40L180 100Z" fill="#00ff00"/>
<path id="c1" d="M200 60C210 40 230 40 240 60" fill="none" stroke="#0000ff"/>
</svg>
S
cr() { grep "^VECN $1 " "$VX_DUMP" | awk '{printf "%s%s:%s", (n++ ? " " : ""), $11, $12}'; }  # type:radius of every node
kind() { vx_obj $1 | awk '{print $2}'; }
rx() { grep -m1 '^VECK ' "$VX_DUMP" | awk '{print $7}'; }
nc() { grep -c '^VECNC ' "$VX_DUMP"; }
pull() { # OBJ NODE DX DY: drag that corner's handle
    local x y; read -r _ _ _ x y <<< "$(grep "^VECNC $1 $2 " "$VX_DUMP")"; [[ -n "$x" ]] || { fail "no corner handle $1 $2"; return; }
    drag $x $y $(( x + $3 )) $(( y + $4 )); wait_for 0.6 "corner"; vx_settle; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 3 ]] || { fail "the SVG's 3 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k a; c 150 40; w "$(nsel) $(nc)" "2.2 1" "a corner selected has a handle"; screenshot "vector-corner-handle"
k h; w "$(nc)" 0 "H hides it"; k h
pull 2 2 0 20; R="$(cr 2 | awk '{print $2}')"; [[ "$R" == 1:9 || "$R" == 1:8 ]] && pass "dragged: a round corner ($R)" || fail "dragged: $(cr 2)"
w "$(cr 2 | awk '{print $1, $3}')" "0:0 0:0" "the others stay sharp"; screenshot "vector-corner-round"
pull 2 2 0 -40; w "$(cr 2)" "0:0 0:0 0:0" "dragged back: sharp"; undo; undo; w "$(cr 2)" "0:0 0:0 0:0" "undone"
c 150 40; k shift+k; w "$(cr 2 | awk '{print $2}' | cut -d: -f1)" 1 "Shift+K: round"; k shift+k; w "$(cr 2 | awk '{print $2}' | cut -d: -f1)" 2 "Shift+K: chamfer"
k shift+k; w "$(cr 2 | awk '{print $2}' | cut -d: -f1)" 3 "Shift+K: inverted"; F="$(grep -m1 '^FLASH ' "$VX_DUMP")"; w "$F" "FLASH CORNERS: INVERTED" "the status names it"; screenshot "vector-corner-inverted"; k shift+k; w "$(cr 2)" "0:0 0:0 0:0" "Shift+K: sharp"
vx_cmd "Corner Radius..."; vx_ask_open; key ctrl+a; type_text "12"; key Return Return; wait_for 0.6 "radius"; vx_settle; w "$(cr 2)" "0:0 1:12 0:0" "CORNER RADIUS... 12"
c 220 45; k shift+k; w "$(kind 3)" path "a curve's ends are no corners"

k v; c 50 70; w "$(kind 1)" rect "a rect"; vx_cmd "Corners Round"; [[ "$(kind 1)" == rect && "$(rx)" == 12 ]] && pass "round, with the last radius, and still a rect" || fail "round: $(kind 1) $(rx)"
vx_cmd "Corners Chamfer"; w "$(kind 1)" path "chamfered: a path"; screenshot "vector-corner-chamfer"
[[ "$(vx_obj 1 | cut -d' ' -f5-8)" == "20 40 80 100" ]] && pass "its box is the same" || info "box: $(vx_obj 1)"
undo; undo; w "$(kind 1) $(rx)" "rect 0" "undone"
vx_cmd "Corners Round"; vx_settle; undo; k a; c 20 40; sc 80 40; sc 80 100; sc 20 100; w "$(nc)" 4 "four corner handles"
pull 1 1 10 10; w "$(kind 1) $(rx)" "rect 10" "all four dragged: a rect with radius 10"
undo; c 80 40; pull 1 2 -10 10; w "$(kind 1) $(cr 1)" "path 0:0 1:10 0:0 0:0" "one of them: a path with one round corner"
assert_no_crash
vx_done
