#!/bin/bash
# =============================================================================
# transform-angle-snap.sh - QA test: Edit > Transform by angle, and nothing else while it is up
#   1. Perspective: Ctrl = the corner's edge lands on the angle snap's angle, Ctrl+Shift = both corners,
#      sideways the side edge; Distort the same; Shear; Rotate by its middle
#   3. SNAP ANGLES (edit bar): a turn snaps without a key
#   2. the angles are the ones in Settings (Pixel Art Angles, or Snap Degrees)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE ANGLE_SNAP_PIXEL_ART=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers; vt_helpers
info "=== Transform: angles ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k b; m 110 70 190 110; m 190 70 110 110
k m; m 100 60 200 120
start perspective; Q0="$(q)"; info "the box: $Q0"
read -r X1 Y1 X2 _ _ Y2 _ <<< "$Q0"; W=$(( X2 - X1 )); H=$(( Y2 - Y1 ))
A=$(( (W + 2) / 5 )); B=$(( W / 2 ))   # 11.31 degrees: 1 in 5; 26.57: 1 in 2
SHOT="transform-angle-wall" kdrag $X1 $Y1 $(( X1 + 3 )) $(( Y1 + 22 )) ctrl
qw "$X1 $((Y1 + A)) $X2 $Y1 $X2 $Y2 $X1 $Y2" "Ctrl: the top edge falls 1 in 5, the corner on its side"; esc
start perspective; kdrag $X1 $Y1 $(( X1 + 3 )) $(( Y1 + 22 )) ctrl shift
qw "$X1 $((Y1 + A)) $X2 $Y1 $X2 $Y2 $X1 $((Y2 - A))" "Ctrl+Shift: a wall, both corners"; esc
start perspective; kdrag $X1 $Y1 $(( X1 + 28 )) $(( Y1 + 4 )) ctrl shift
C=$(( H / 2 )); qw "$((X1 + C)) $Y1 $((X2 - C)) $Y1 $X2 $Y2 $X1 $Y2" "... sideways: a floor, its sides 2 up 1 across"; esc
start distort; kdrag $X2 $Y1 $(( X2 - 2 )) $(( Y1 - 47 )) ctrl
qw "$X1 $Y1 $X2 $((Y1 - B)) $X2 $Y2 $X1 $Y2" "Distort: up, the edge 1 in 2"; esc
start shear; kdrag $X1 $Y1 $(( X1 + 28 )) $(( Y1 + 5 )) ctrl
qw "$((X1 + C)) $Y1 $((X2 + C)) $Y1 $X2 $Y2 $X1 $Y2" "Shear: the sides lean 2 up 1 across"; esc

assert_no_crash

info "--- the angles in Settings"
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --option ANGLE_SNAP_PIXEL_ART=FALSE --option ANGLE_SNAP_DEGREES=45"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k b; m 110 70 190 110; k m; m 100 60 160 120
start perspective; read -r X1 Y1 X2 _ _ Y2 _ <<< "$(q)"
kdrag $X1 $Y1 $(( X1 - 5 )) $(( Y1 - 50 )) ctrl
qw "$X1 $((Y1 - X2 + X1)) $X2 $Y1 $X2 $Y2 $X1 $Y2" "Snap Degrees 45: the edge at 45"; esc
start rotate; kdrag $(( X1 + 45 )) $(( Y1 + 30 )) $(( X1 + 48 )) $(( Y1 + 52 )) ctrl
MX=$(( (X1 + X2) / 2 )); MY=$(( (Y1 + Y2) / 2 )); R=$(( (X2 - X1) * 7071 / 10000 ))
qw "$MX $((MY - R)) $((MX + R)) $MY $MX $((MY + R)) $((MX - R)) $MY" "Rotate by its middle: 45 degrees"; esc
vx_cmd "Snap Angles"; vx_settle
start rotate; kdrag $(( X1 + 45 )) $(( Y1 + 30 )) $(( X1 + 48 )) $(( Y1 + 52 ))
qw "$MX $((MY - R)) $((MX + R)) $MY $MX $((MY + R)) $((MX - R)) $MY" "SNAP ANGLES on: 45 degrees without a key"; esc
assert_no_crash
vx_done
