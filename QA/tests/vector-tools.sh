#!/bin/bash
# =============================================================================
# vector-tools.sh - QA test: the drawing tools on a vector layer (TOOLS/VECTOR-TOOLS)
#   1. Rectangle: an object from pixel centre to pixel centre, FG stroke 1 px, no fill (BG is
#      the transparent colour); Ctrl+Z takes it away
#   2. Filled rectangle: FG fill, no stroke, along the pixels' outer edges
#   3. FG / BG swapped (X): stroke none, fill white
#   4. a Rectangle with a divider (Right arrow in the drag) = a path
#   5. Ellipse, Line (two nodes), Polygon (3 clicks + right-click: open; the filled one:
#      closed), Bezier (click, drag, Enter)
#   6. symmetry on: a mirrored copy, one undo step for both
#   7. the drawn pixels: the stroke's colour is on the canvas where the object says
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: the drawing tools ==="
vd() { # X1 Y1 X2 Y2: a drag in canvas pixels
    local ax ay bx by; read -r ax ay <<< "$(vx_xy $1 $2)"; read -r bx by <<< "$(vx_xy $3 $4)"
    drag $ax $ay $bx $by; wait_for 0.6 "drawn"; vx_settle; }
last() { vx_obj "$(vx_objs)"; }
is() { [[ "$(last)" == *" $1" ]] && pass "$2: $(last)" || fail "$2: wanted '$1', have '$(last)' (VEC $(vx_vec))"; }

vx_settle
vx_cmd "new vector layer"; vx_settle
[[ -n "$(vx_vec)" ]] || { fail "no vector layer"; vx_done; return 0 2>/dev/null || exit 0; }
key r; wait_for 0.4 "rectangle"; vd 20 30 60 50
is "rect 0 0 20.5 30.5 60.5 50.5 - FFFFFFFF 1" "Rectangle"
read -r X Y <<< "$(vx_xy 40 30)"; snap_region $X $Y 1 1 "edge"; E=$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)
[[ "$E" == FFFFFF ]] && pass "its top edge is drawn white" || fail "top edge pixel: $E"
park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle
[[ "$(vx_objs)" == 0 && -n "$(vx_vec)" ]] && pass "Ctrl+Z: no object, the layer stays" || fail "after Ctrl+Z: $(vx_vec)"
key shift+r; wait_for 0.4 "filled rectangle"; vd 20 30 60 50
is "rect 0 0 20 30 61 51 FFFFFFFF - 1" "Filled rectangle"
key x; wait_for 0.4 "swap"; key r; wait_for 0.4 "rectangle"; vd 80 30 100 50
is "rect 0 0 80 30 101 51 FFFFFFFF - 1" "FG none, BG white: a fill without a stroke"
key x; wait_for 0.4 "swap back"
read -r AX AY <<< "$(vx_xy 120 30)"; read -r BX BY <<< "$(vx_xy 160 50)"
mouse_down $AX $AY; hover $BX $BY; wait_for 0.3 "dragging"; key Right; wait_for 0.3 "a divider"; mouse_up; wait_for 0.6 "drawn"; vx_settle
[[ "$(last)" == *" path 0 0 "* ]] && pass "Rectangle with a divider: $(last)" || fail "divider: $(last)"
key c; wait_for 0.4 "ellipse"; vd 20 70 60 90
is "ellipse 0 0 20.5 70.5 60.5 90.5 - FFFFFFFF 1" "Ellipse"
key l; wait_for 0.4 "line"; vd 80 70 110 90
is "path 0 0 80.5 70.5 110.5 90.5 - FFFFFFFF 1" "Line"
pt() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; click $a $b; wait_for 0.6 "point"; }
N=$(vx_objs)
key p; wait_for 0.4 "polygon"; pt 120 70; pt 150 70; pt 150 90; read -r A B <<< "$(vx_xy 150 92)"; right_click $A $B; wait_for 0.6 "finish"; vx_settle
[[ "$(vx_objs)" == $(( N + 1 )) ]] && is "path 0 0 120.5 70.5 150.5 90.5 - FFFFFFFF 1" "Polygon, open" || fail "polygon: $N -> $(vx_objs)"
key shift+p; wait_for 0.4 "filled polygon"; pt 170 70; pt 200 70; pt 200 90; key Return; wait_for 0.6 "finish"; vx_settle
is "path 0 0 170.5 70.5 200.5 90.5 FFFFFFFF - 1" "Filled polygon, Enter"
key q; wait_for 0.4 "bezier"; pt 20 110; read -r AX AY <<< "$(vx_xy 60 130)"; read -r BX BY <<< "$(vx_xy 75 130)"; drag $AX $AY $BX $BY; wait_for 0.6 "a curve"; key Return; wait_for 0.6 "finish"; vx_settle
[[ "$(last)" == *" path 0 0 20.5 110.5 "*" - FFFFFFFF 1" ]] && pass "Bezier: $(last)" || fail "Bezier: $(last)"
screenshot "vector-tools"
N=$(vx_objs)
key F7; wait_for 0.5 "symmetry"; key r; wait_for 0.3 "rectangle"; vd 230 110 250 130; key F8; wait_for 0.4 "symmetry off"
M=$(vx_objs); (( M == N + 2 )) && pass "symmetry |: two objects ($(vx_obj $(( M - 1 ))) + $(vx_obj $M))" || fail "symmetry: $N -> $M objects"
park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle; [[ "$(vx_objs)" == "$N" ]] && pass "one undo step for both" || fail "after Ctrl+Z: $(vx_objs), wanted $N"
screenshot "vector-tools-end"
assert_no_crash
vx_done
