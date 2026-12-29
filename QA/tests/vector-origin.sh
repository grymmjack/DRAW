#!/bin/bash
# =============================================================================
# vector-origin.sh - QA test: the origin point of the Move tool's handles (TOOLS/ORIGIN)
#   1. the ring: with rotate + skew, with scale in the middle too; it snaps to a corner
#   2. rotate, skew and scale go round it; the object remembers it, undo, another object
#   3. the middle resets it (dragged, or the pad's middle button); the pad's nine
#   4. Flip and Rotate 90 go round it; several objects have one of their own
#   5. a click on the ring is a click on the object; Esc puts the ring back
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/origin-lib.sh"
vn_helpers; og_helpers
info "=== the origin point ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="100" y="60" width="40" height="40" fill="#ff0000"/>
<rect id="r2" x="200" y="60" width="40" height="40" fill="#00ff00"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
key v; wait_for 0.5 "the Move tool"

c 110 70; ow "0 120 80 1" "selected: the ring in the middle, with the scale handles too"
c 110 70; ow "0 120 80 1" "rotate + skew: the ring in the middle"
screenshot "vector-origin-middle"
ring 101 99; ow "1 100 100 1" "dragged near a corner: on it"
[[ "$(cell)" == 6 ]] && pass "the pad lights BOTTOM LEFT" || fail "the pad: $(cell)"
screenshot "vector-origin-corner"
grep -q '^VECS 1 ' "$VX_DUMP" && pass "the handles stay rotate + skew" || fail "$(grep '^VECS' "$VX_DUMP")"

hd 2; vn_at 100 100; CX=$AX; CY=$AY   # the top right handle a quarter turn clockwise round the corner
vn_at 200 200; ZX=$(( AX - CX )); ZY=$(( AY - CY )) # (--new vga: its pixels are shown taller than wide, so a quarter turn of the canvas is none on the screen)
with_mods shift drag $HX $HY $(( CX - (HY - CY) * ZX / ZY )) $(( CY + (HX - CX) * ZY / ZX )); wait_for 0.6 "turned"; vx_settle
wbox 1 "100 100 140 140" "a quarter turn round the corner"; ow "1 100 100 1" "the origin stays there"
undo; wbox 1 "100 60 140 100" "undo"; ow "1 100 100 1" "... the origin too"
hd 1; vn_at 100 60; A=$AX; vn_at 120 60; drag $HX $HY $(( HX + AX - A )) $HY; wait_for 0.6 "skewed"; vx_settle
wbox 1 "100 60 160 100" "the top skews, the origin's line stays"; undo

c 220 80; ow "0 220 80 1" "another object: its own middle"
c 110 70; ow "1 100 100 1" "the first one remembers its origin"
ring 120 100; ow "1 120 100 1" "on the bottom's middle"
hd 2; vn_at 140 60; A=$AX; B=$AY; vn_at 150 50; drag $HX $HY $(( HX + AX - A )) $(( HY + AY - B )); wait_for 0.6 "scaled"; vx_settle
wbox 1 "90 50 150 100" "scale: both sides go out from it"; undo
hd 5; vn_at 120 100; B=$AY; vn_at 120 110; drag $HX $HY $HX $(( HY + AY - B )); wait_for 0.6 "scaled"; vx_settle
wbox 1 "100 60 140 110" "the side it is on: the one across holds"; undo

ring 121 81; ow "0 120 80 1" "back in the middle: no origin of its own"
[[ "$(cell)" == 4 ]] && pass "the pad: the middle" || fail "the pad: $(cell)"
pad 8; ow "1 140 100 1" "the pad's bottom right (under the bar's resize edge)"
k Home; wbox 1 "140 60 180 100" "Flip H goes round it"; ow "1 140 100 1" "... and leaves it"
undo; pad 0; ow "1 100 60 1" "the pad's top left"
bar 158; wbox 1 "60 60 100 100" "Rotate 90 goes round it"; undo; wbox 1 "100 60 140 100" "undo"
pad 4; ow "0 120 80 1" "the pad's middle resets it"
undo; ow "1 100 60 1" "one undo step"
c 110 70; ring 90 40; ow "1 90 40 1" "outside the object, free"
[[ "$(cell)" == 9 ]] && pass "the pad: on none of the nine" || fail "the pad: $(cell)"
m 110 70 120 80; ow "1 100 50 1" "it goes along when the object is moved"; undo

pad 4; read -r _ _ _ _ _ _ RX RY _ <<< "$(org)"
[[ "$(grep '^VECS' "$VX_DUMP" | cut -d' ' -f2)" == 1 ]] || c 110 70
read -r _ _ _ _ _ _ RX RY _ <<< "$(org)"; click $RX $RY; wait_for 0.8 "clicked"; vx_settle
grep -q '^VECS 0 ' "$VX_DUMP" && pass "a click on the ring: the scale handles, as on the object" || fail "$(grep '^VECS' "$VX_DUMP")"
c 110 70; read -r _ _ _ _ _ _ RX RY _ <<< "$(org)"; mouse_down $RX $RY; sleep 0.1; hover $(( RX + 30 )) $(( RY + 20 )); sleep 0.2; key Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle
ow "0 120 80 1" "Esc while it is dragged: where it was"

k ctrl+a; ow "0 170 80 1" "two objects: the middle of both"
pad 3; ow "1 100 80 1" "one origin for the two"
k Home; wbox 2 "-40 60 0 100" "Flip H takes both round it"; ow "1 100 80 1" "it stays"
undo; ow "1 100 80 1" "after undo it is still theirs"
c 220 80; ow "0 220 80 1" "one alone: its own"
k ctrl+a; ow "1 100 80 1" "the two again: remembered"
assert_no_crash
vx_done
