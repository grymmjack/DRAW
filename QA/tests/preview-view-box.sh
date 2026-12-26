#!/bin/bash
# =============================================================================
# preview-view-box.sh — QA test: the Preview outlines what the canvas view
# shows (R4-36, Rick 2026-12-07: "preview should show a red outline
# (configurable in theme) of what is being viewed in canvas. like photoshop
# navigator - esp. useful in text mode, but in all modes, really").
#
#   1 the whole picture in view: no box
#   2 zoomed in: a red box in the pane, the part of the canvas in view
#   3 dragging the box moves the canvas view (it follows the box)
#   4 right-click > VIEW BOX turns it off (and on again)
#
# Fixture: a 320 x 200 blue / green gradient (no red in it).
# Dump: PVVB drawn x1 y1 x2 y2 (viewport px) cx1 cy1 cx2 cy2 (the view's
# canvas rect, 0s = whole canvas) dragging cfg; PVW visible x y w h zoom% ...;
# CANVR x y w h (the canvas on screen).
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PREVIEW_VISIBLE=1 PREVIEW_FOLLOW=0 PREVIEW_ZOOM=1 PREVIEW_MODE=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Preview: the canvas view's box ==="
VB_DIR="/tmp/draw-qa-pvbox-$$"
mkdir -p "$VB_DIR"
magick -size 320x200 gradient:'#0040ff-#00c060' "PNG32:$VB_DIR/grad.png"

pv_read() { read -r _ PV_VIS PV_X PV_Y PV_W PV_H PV_Z _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"; }
vb_read() { read -r _ VB_ON VB_X1 VB_Y1 VB_X2 VB_Y2 VB_CX1 VB_CY1 VB_CX2 VB_CY2 VB_DRAG VB_CFG <<< "$(grep -m1 '^PVVB ' "$DK_DUMP")"; }
vb_s() { vb_read; echo "drawn $VB_ON at $VB_X1,$VB_Y1-$VB_X2,$VB_Y2 canvas $VB_CX1,$VB_CY1-$VB_CX2,$VB_CY2 drag $VB_DRAG cfg $VB_CFG"; }
modal_row() { local l x y w h; RX=""; RY=""; l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1; read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 )); }
pv_menu() { # VALUE: right-click the Preview's content, pick that row
    rm -f "$DK_DUMP.modal"
    right_click $(( PV_X + 6 )) $(( PV_Y + PV_H - 6 )); wait_for 0.8 "the Preview menu"
    modal_row "$1" || { fail "no row $1 in the Preview menu: $(head -3 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"; key Escape; return 1; }
    click "$RX" "$RY"; wait_for 0.8 "picked $1"
    case "$1" in 2|3|4) key Escape; wait_for 0.3 "the menu closes" ;; esac # (an on / off row leaves it open)
    dk_park; dk_settle; pv_read; vb_read
}
# the red pixels along the box's top edge (a 5 px tall strip across its middle third)
red_on_top() {
    local w=$(( (VB_X2 - VB_X1) / 3 )); (( w < 3 )) && w=3
    snap_region $(( VB_X1 + w )) $(( VB_Y1 - 2 )) "$w" 5 "vbtop$1"
    magick "$SNAP_RESULT" -fx 'r>0.85 && g<0.2 && b<0.2 ? 1 : 0' -format '%[fx:int(mean*w*h+0.5)]' info: 2>/dev/null
}

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$VB_DIR/grad.png"; draw_launch 15; wait_for 1.5 "the gradient"; assert_no_crash
dk_begin; dk_park; dk_settle; pv_read
[[ "$PV_VIS" != 0 && "$PV_W" -gt 40 ]] && pass "the Preview is up (${PV_W} x ${PV_H} at $PV_X,$PV_Y)" || fail "no Preview: $(grep -m1 '^PVW ' "$DK_DUMP")"
pv_menu 1 # FIT: the whole picture in the pane

# 1 the whole picture in view
vb_read
[[ "$VB_ON" == 0 && "$VB_CFG" == 1 ]] && pass "the whole picture in view: no box (on in the cfg)" || fail "whole picture: $(vb_s)"

# 2 zoomed in
for i in 1 2 3 4 5; do key ctrl+equal; sleep 0.15; done
wait_for 0.8 "zoomed in"; dk_park; dk_settle; vb_read
info "zoomed in: $(vb_s)"
(( VB_ON == 1 && VB_CX2 > VB_CX1 && VB_CX2 - VB_CX1 < 320 && VB_CY2 - VB_CY1 <= 200 )) && pass "zoomed in: a box, the view shows ${VB_CX1}..$VB_CX2 x ${VB_CY1}..$VB_CY2 of the canvas" || fail "zoomed in: $(vb_s)"
(( VB_X1 >= PV_X && VB_X2 < PV_X + PV_W && VB_Y1 >= PV_Y && VB_Y2 < PV_Y + PV_H )) && pass "the box lies in the Preview" || fail "box $VB_X1,$VB_Y1-$VB_X2,$VB_Y2 out of the Preview $PV_X,$PV_Y ${PV_W}x$PV_H"
R1=$(red_on_top a)
(( R1 >= 2 )) && pass "the box is red on the screen ($R1 red px on its top edge)" || fail "no red on the box's top edge ($R1)"
screenshot "preview-view-box-zoomed"

# 3 drag the box: the canvas view follows
OCX=$VB_CX1; OCY=$VB_CY1; OCANV=$(grep -m1 '^CANVR ' "$DK_DUMP" | cut -d' ' -f2-3)
MX=$(( (VB_X1 + VB_X2) / 2 )); MY=$(( (VB_Y1 + VB_Y2) / 2 ))
dk_drag "$MX" "$MY" $(( MX + 12 )) $(( MY + 8 )) 6
dk_park; dk_settle; vb_read; NCANV=$(grep -m1 '^CANVR ' "$DK_DUMP" | cut -d' ' -f2-3)
info "after the drag: $(vb_s); canvas at $NCANV (was $OCANV)"
(( VB_CX1 > OCX && VB_CY1 >= OCY )) && pass "dragging the box right / down moved the view right / down (canvas x $OCX -> $VB_CX1, y $OCY -> $VB_CY1)" || fail "drag: view $OCX,$OCY -> $VB_CX1,$VB_CY1"
[[ "$NCANV" != "$OCANV" ]] && pass "the canvas moved on screen ($OCANV -> $NCANV)" || fail "the canvas did not move ($NCANV)"
[[ "$VB_DRAG" == 0 ]] && pass "the drag ended with the button" || fail "still dragging: $(vb_s)"
MX2=$(( (VB_X1 + VB_X2) / 2 ))
(( MX2 > MX )) && pass "the box moved with the pointer ($MX -> $MX2)" || fail "the box stayed: centre $MX -> $MX2"
screenshot "preview-view-box-dragged"

# 4 right-click > VIEW BOX off, then on
pv_menu 4
[[ "$VB_ON" == 0 && "$VB_CFG" == 0 ]] && pass "VIEW BOX off: no box" || fail "off: $(vb_s)"
pv_menu 4
[[ "$VB_ON" == 1 && "$VB_CFG" == 1 ]] && pass "VIEW BOX on again: the box is back" || fail "on: $(vb_s)"
CFGF="$DRAW_ROOT/QA/DRAW.qa.cfg"
grep -q '^PREVIEW_VIEW_BOX=TRUE' "$CFGF" && pass "saved: PREVIEW_VIEW_BOX=TRUE" || fail "cfg: $(grep '^PREVIEW_VIEW_BOX' "$CFGF")"

assert_no_crash
assert_window_exists
DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
rm -rf "${VB_DIR:?}"
info "=== Preview view box done ==="
