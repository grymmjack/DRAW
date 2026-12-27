#!/bin/bash
# =============================================================================
# transform-origin.sh - QA test: the origin point of Edit > Transform (TOOLS/ORIGIN) on pixels and objects
#   1. Rotate: the ring in the middle, dragged to a corner, a quarter turn round it
#   2. Shear: the origin's line stays; Scale: both sides go out from it; Distort has none
#   3. it is remembered for the layer: after Enter, after undo; Esc forgets a ring that was moved
#   4. on a vector object: the object's own origin, and a ring moved there is the object's
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/origin-lib.sh"
vn_helpers; vt_helpers; og_helpers
info "=== Transform: the origin point ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
own() { org | cut -d' ' -f3; }
near() { local x y a b; read -r _ _ _ x y _ <<< "$(org)"; a=$(awk -v p="$x" -v q="$1" 'BEGIN{d=p-q; print ((d<0?-d:d)<=1.1)}'); b=$(awk -v p="$y" -v q="$2" 'BEGIN{d=p-q; print ((d<0?-d:d)<=1.1)}')
    [[ $a$b == 11 ]] && pass "$3: $x $y" || { fail "$3: $x $y, wanted $1 $2"; screenshot "transform-origin-fail"; }; }
back() { park_mouse; key Escape; wait_for 0.5 "cancelled"; vx_settle; }
k b; m 110 70 190 110; m 190 70 110 110; k v
start rotate; read -r X1 Y1 X2 _ _ Y2 _ <<< "$(q)"; W=$(( X2 - X1 )); H=$(( Y2 - Y1 ))
near $(( (X1 + X2) / 2 )) $(( (Y1 + Y2) / 2 )) "Rotate: the ring in the middle"
ring $(( X1 + 1 )) $(( Y1 + 1 )); near $X1 $Y1 "dragged near a corner: on it"; [[ "$(cell)" == 0 ]] && pass "the pad: top left" || fail "the pad: $(cell)"
screenshot "transform-origin-ring"
kdrag $X2 $Y1 $X1 $(( Y1 + W )) shift
qw "$X1 $Y1 $X1 $((Y1 + W)) $((X1 - H)) $((Y1 + W)) $((X1 - H)) $Y1" "a quarter turn round the corner"
back; start rotate; [[ "$(own)" == 0 ]] && pass "Esc: the ring as it was" || fail "after Esc: $(org)"; back

start shear; pad 3; near $X1 $(( (Y1 + Y2) / 2 )) "Shear: the left's middle"
kdrag $X2 $Y1 $(( X2 + 20 )) $Y1
qw "$((X1 + 20)) $Y1 $((X2 + 20)) $Y1 $((X2 - 20)) $Y2 $((X1 - 20)) $Y2" "the edge across goes the other way"; back
start scale; [[ "$(org | cut -d' ' -f6)" == 1 ]] && pass "Scale: the ring in the middle" || fail "Scale: $(org)"
pad 1; near $(( (X1 + X2) / 2 )) $Y1 "the pad's top"
kdrag $X2 $Y2 $(( X2 + 10 )) $(( Y2 + 10 ))
qw "$((X1 - 10)) $Y1 $((X2 + 10)) $Y1 $((X2 + 10)) $((Y2 + 10)) $((X1 - 10)) $((Y2 + 10))" "both sides go out from it"; back
start distort; [[ -z "$(grep '^SELBARC 252 ' "$VX_DUMP")" ]] && pass "Distort: no pad" || fail "Distort has the pad"; back

start rotate; pad 8; kdrag $X1 $Y2 $X2 $(( Y2 - W )) shift; near $X2 $Y2 "turned round the bottom right"
park_mouse; key Return; wait_for 0.8 "applied"; vx_settle
start rotate; [[ "$(own)" == 1 ]] && near $X2 $Y2 "after Enter it is remembered" || fail "after Enter: $(org)"; back
k ctrl+z; start rotate; [[ "$(own)" == 1 ]] && near $X2 $Y2 "after undo too" || fail "after undo: $(org)"; back
assert_no_crash

info "--- a vector object"
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><rect id="r1" x="100" y="60" width="40" height="40" fill="#ff0000"/></svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k v; c 110 70; pad 2; start rotate; near 140 60 "the object's own origin"
kdrag 100 60 140 20 shift; park_mouse; key Return; wait_for 0.8 "applied"; vx_settle
wbox 1 "100 20 140 60" "a quarter turn round it" ; near 140 60 "it stays"; k ctrl+z; wbox 1 "100 60 140 100" "undo"
start rotate; ring 100 100; park_mouse; key Return; wait_for 0.8 "applied"; vx_settle
near 100 100 "only the ring was moved: the object has it"; wbox 1 "100 60 140 100" "nothing else changed"
assert_no_crash
vx_done
