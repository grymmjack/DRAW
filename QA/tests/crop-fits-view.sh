#!/bin/bash
# =============================================================================
# crop-fits-view.sh - after a crop or a canvas resize the picture lies between the bars, all of it in view
#   (2026-12-30: it was fitted to the whole window, so a cropped capture went under the palette strip)
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== crop: the picture is fitted between the bars ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --new-set WIDTH=1200 --new-set HEIGHT=900"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; vx_settle
size() { grep -m1 '^CANVAS ' "$VX_DUMP" | cut -d' ' -f2,3; }
inside() { local x y w h; dk_scr; read -r _ x y w h _ <<< "$(grep -m1 '^CANVR ' "$VX_DUMP")"
    (( w > 0 && x >= CAN_LX && y >= DOCK_TOP && x + w - 1 <= CAN_RX && y + h - 1 <= DOCK_BOT )) \
        && pass "$1: all of it in view ($x,$y ${w}x$h)" || { fail "$1: $x,$y ${w}x$h is not inside $CAN_LX..$CAN_RX, $DOCK_TOP..$DOCK_BOT"; screenshot "crop-fits"; }; }
w "$(size)" "1200 900" "the document"
k m; m 100 100 900 700; vx_cmd "Crop Canvas"; wait_for 1.0 "cropped"; vx_settle
read -r CW CH <<< "$(size)"; (( CW > 780 && CW < 820 && CH > 580 && CH < 620 )) && pass "cropped to ${CW}x$CH" || fail "the crop made ${CW}x$CH"
inside "after the crop"
k ctrl+z; w "$(size)" "1200 900" "Ctrl+Z: its size again"; inside "after the undo"
assert_no_crash
