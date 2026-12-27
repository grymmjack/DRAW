#!/bin/bash
# =============================================================================
# anim-textmode-layer-order.sh — QA test: with frames, the top TEXTMODE layer
# stays on top (Rick 2026-12-27: "animating textmode reverses the layer z-index
# the top layer is actually on the bottom").
#
#   art.ans: a wall of blue full blocks (40 x 12) on the lower layer
#   - NEW TEXTMODE LAYER, yellow Ms typed at row 2: they show
#   - ANIM > ADD FRAME (2 frames, the X-sheet and the lightbox as they open):
#     they still show, in the lightbox, with a third layer and
#     after an undo
#
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE ANTIALIAS=FALSE ONION_SKIN=0 LIGHTBOX=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE layers keep their order with frames ==="
LO_DIR="/tmp/draw-qa-tmorder-$$"
mkdir -p "$LO_DIR"
python3 - "$LO_DIR/art.ans" <<'PY'
import sys
open(sys.argv[1], "wb").write((b"\x1b[0;34m" + bytes([219]) * 40 + b"\x1b[0m\r\n") * 12)
PY

settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { key Escape; wait_for 0.4 "editing done"; park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; settle "$1"; }
cv_read() {
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
}
reds() { # NAME -> pixels of the @ glyphs' yellow over the working area
    snap_region 60 30 700 420 "$1"
    convert "$SNAP_RESULT" -fuzz 12% -fill white -opaque '#ffff55' -fill black +opaque white -format '%[fx:int(mean*w*h)]' info: 2>/dev/null
}
shown() { # WHAT NAME
    local n; n=$(reds "$2")
    (( ${n:-0} > 100 )) && pass "$1: the top layer's text shows ($n pixels)" || fail "$1: the top layer's text is hidden ($n pixels)"
}

draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$LO_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
grep -q '^TMG ' "$DK_DUMP" || { key t; settle "the Text tool"; }
pal_cmd "new textmode layer"
cv_read
click $(( CV_X + 20 * CV_W / CAN_W )) $(( CV_Y + 40 * CV_H / CAN_H )); settle "typing at 2, 2"
for _ in 1 2 3 4 5 6 7; do key alt+Up; wait_for 0.2 "FG up"; done # (light grey 7 -> yellow 14)
type_text "MMMMMMMMMMMMMMMM"; settle "typed"
grep '^TMG\|^TMR 2\|^LAYER' "$DK_DUMP" | cut -c1-150 || true
key Escape; settle "typing done"
shown "one frame" "order-plain"
screenshot "anim-textmode-order-plain"

key b; settle "Brush"
park_mouse; key KP_Add; wait_for 1.2 "Add Frame"; settle "2 frames"
grep '^ANIM \|^LAYER' "$DK_DUMP" | cut -c1-150 || true
shown "2 frames" "order-frames"
screenshot "anim-textmode-order-frames"
park_mouse; key KP_0; wait_for 1.0 "the lightbox"; settle "lightbox"
shown "2 frames in the lightbox" "order-lb"
screenshot "anim-textmode-order-lb"
key t; settle "the Text tool"
pal_cmd "new textmode layer"
shown "... with a third, empty layer being edited" "order-third"
screenshot "anim-textmode-order-third"
key Escape; settle "editing done"
key b; settle "Brush"
key ctrl+z; settle "undo"; key ctrl+z; settle "undo"
shown "after two undos" "order-undo"
assert_no_crash

draw_quit; draw_settle
rm -rf -- "${LO_DIR:?}"
