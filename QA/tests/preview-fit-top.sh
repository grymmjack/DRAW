#!/bin/bash
# =============================================================================
# preview-fit-top.sh — QA test: a picture the Preview fits sits at the TOP of
# the pane, not in the middle (R4-38, Rick 2026-12-08: "in textmode in the
# preview the preview should be anchored at the top - not in the middle. in fit
# mode, it should anchor at top." + "even for pixels").
#
#   1 FIT on a wide picture (shorter than the pane): pan y 0, its red rows at
#     the pane's top, the pane's bottom half without it
#   2 ZOOM 25% (smaller than the pane both ways): at the top too
#   3 FIT again after the zoom: back at the top
#
# Fixture: a 640 x 80 solid red picture.
# Dump: PVW visible x y w h (viewport px) zoom% aa fill follow mode docked panX panY.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PREVIEW_VISIBLE=1 PREVIEW_FOLLOW=0 PREVIEW_ZOOM=1 PREVIEW_MODE=0 PREVIEW_FILL=1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Preview: a fitted picture sits at the top ==="
FT_DIR="/tmp/draw-qa-pvtop-$$"
mkdir -p "$FT_DIR"
magick -size 640x80 xc:'#ff0000' "PNG32:$FT_DIR/wide.png"

pv_read() { read -r _ PV_VIS PV_X PV_Y PV_W PV_H PV_Z _ _ _ _ _ PV_PX PV_PY _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"; }
modal_row() { local l x y w h; RX=""; RY=""; l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1; read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 )); }
pv_menu() { # VALUE: right-click the Preview's content (near its bottom: black there), pick that row
    rm -f "$DK_DUMP.modal"
    right_click $(( PV_X + 6 )) $(( PV_Y + PV_H - 6 )); wait_for 0.8 "the Preview menu"
    modal_row "$1" || { fail "no row $1 in the Preview menu: $(head -3 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"; key Escape; return 1; }
    click "$RX" "$RY"; wait_for 0.8 "picked $1"; dk_park; dk_settle; pv_read
}
# the red rows down the pane's middle column: RED_FIRST RED_LAST (pane-relative; -1 = none)
red_rows() {
    snap_region $(( PV_X + PV_W / 2 )) "$PV_Y" 1 "$PV_H" "pvcol$1"
    # (txt: "x,y: (r,g,b,a) ..." - rows in screen px, so against the snap's own height)
    read -r RED_FIRST RED_LAST <<< "$(magick "$SNAP_RESULT" -depth 8 txt:- 2>/dev/null | awk -F'[,:() ]+' '/^[0-9]/ { y = $2; if ($3 > 216 && $4 < 50 && $5 < 50) { if (f == "") f = y; l = y } } END { if (f == "") print -1, -1; else print f, l }')"
    SNAP_H=$(magick identify -format '%h' "$SNAP_RESULT" 2>/dev/null)
}
at_top() { # LABEL
    pv_read; red_rows "$1"
    info "$1: pan $PV_PX,$PV_PY zoom $PV_Z% - red rows $RED_FIRST..$RED_LAST of $SNAP_H"
    (( PV_PY == 0 && RED_FIRST >= 0 && RED_FIRST < SNAP_H * 3 / 10 && RED_LAST < SNAP_H / 2 )) && pass "$1: the picture sits at the top (rows $RED_FIRST..$RED_LAST of $SNAP_H, pan y 0)" || fail "$1: pan y $PV_PY, red rows $RED_FIRST..$RED_LAST of $SNAP_H"
}

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$FT_DIR/wide.png"; draw_launch 15; wait_for 1.5 "the picture"; assert_no_crash
dk_begin; dk_park; dk_settle; pv_read
[[ "$PV_VIS" != 0 && "$PV_W" -gt 40 ]] && pass "the Preview is up (${PV_W} x ${PV_H} at $PV_X,$PV_Y)" || fail "no Preview: $(grep -m1 '^PVW ' "$DK_DUMP")"

# 1 FIT
pv_menu 1
at_top "FIT"
screenshot "preview-fit-top"

# 2 ZOOM 25%
pv_menu 25
at_top "ZOOM 25%"

# 3 FIT again
pv_menu 1
at_top "FIT again"

assert_no_crash
assert_window_exists
DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
rm -rf "${FT_DIR:?}"
info "=== Preview fit at the top done ==="
