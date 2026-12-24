#!/bin/bash
# =============================================================================
# transform-no-undo.sh - QA test: while Edit > Transform is up nothing else changes the picture
#   Ctrl+Z, Ctrl+Y, Delete, Flip and a click on a layer are refused; Enter applies it, then
#   Ctrl+Z takes it back
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE ANGLE_SNAP_PIXEL_ART=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers; vt_helpers
info "=== Transform: nothing else until it is applied ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k b; m 110 70 190 110; m 190 70 110 110; k m; m 100 60 200 120
X1=100; Y1=60
start perspective; kdrag $X1 $Y1 $(( X1 + 3 )) $(( Y1 + 22 )) ctrl; Q1="$(q)"; park_mouse; vx_settle
snap_region $WORK_LEFT $WORK_TOP $WORK_W $(( WORK_H - 40 )) "transform-up"; UP="$SNAP_RESULT"
for x in ctrl+z ctrl+z ctrl+y Delete Home; do k $x; w "$(on)|$(q)" "-1|$Q1" "$x: refused, the transform stays as it is"; done
dk_p layers && { click $(( P_X + P_W / 2 )) $(( P_Y + 60 )); wait_for 0.5 "a click on a layer"; vx_settle; w "$(on)|$(q)" "-1|$Q1" "a click in the Layers panel: refused"; }
park_mouse; snap_region $WORK_LEFT $WORK_TOP $WORK_W $(( WORK_H - 40 )) "transform-up-after"; assert_regions_same "$UP" "$SNAP_RESULT" "the picture is what it was"
park_mouse; key Return; wait_for 0.8 "applied"; vx_settle; w "$(on)" 0 "Enter applies it"
snap_region $WORK_LEFT $WORK_TOP $WORK_W $(( WORK_H - 40 )) "transform-applied"; DONE="$SNAP_RESULT"
k ctrl+z; park_mouse; snap_region $WORK_LEFT $WORK_TOP $WORK_W $(( WORK_H - 40 )) "transform-undone"; assert_regions_differ "$DONE" "$SNAP_RESULT" "now Ctrl+Z takes it back"
assert_no_crash

vx_done
