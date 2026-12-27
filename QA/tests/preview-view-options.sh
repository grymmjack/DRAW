#!/bin/bash
# =============================================================================
# preview-view-options.sh — QA test: the Preview window's view options (Rick
# 2026-12-07): its zoom in the title, a right-click menu (ZOOM 25-800% / FIT,
# SMOOTH (AA), FOLLOW POINTER, TRANSPARENCY CHECKS / BLACK / WHITE /
# COLOR...), and SMOOTH = the pixels averaged when zoomed out.
#
# Fixture: a 320 x 200 one-pixel black / white checkerboard. At 50% the
# Preview shows every 2nd pixel - all one colour (nearest-neighbour); SMOOTH
# averages them - grey.
#
# Dump: PVW visible x y w h (viewport px, as drawn) zoom% aa fill follow mode
# docked; the .modal file: MODAL kind x y w h + ROW value x y w h.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PREVIEW_VISIBLE=1 PREVIEW_FOLLOW=0 PREVIEW_ZOOM=1 PREVIEW_MODE=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Preview: view options ==="
PV_DIR="/tmp/draw-qa-pview-$$"
mkdir -p "$PV_DIR"
magick -size 2x2 xc:black -fill white -draw 'point 1,0' -draw 'point 0,1' -write mpr:t +delete -size 320x200 tile:mpr:t "PNG32:$PV_DIR/check.png"

pv_read() { read -r _ PV_VIS PV_X PV_Y PV_W PV_H PV_Z PV_AA PV_FILL PV_FP PV_MODE PV_DOCK _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"; }
modal_row() { local l x y w h; RX=""; RY=""; l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1; read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 )); }
modal_kind() { tr -d '\r' < "$DK_DUMP.modal" 2>/dev/null | awk '/^MODAL /{print $2; exit}'; }
pv_menu() { # VALUE: right-click the Preview's content, pick that row
    rm -f "$DK_DUMP.modal"
    right_click $(( PV_X + PV_W / 2 )) $(( PV_Y + PV_H * 2 / 3 )); wait_for 0.8 "the Preview menu"
    modal_row "$1" || { fail "no row $1 in the Preview menu: $(head -3 "$DK_DUMP.modal" 2>/dev/null | tr '\n' ' ')"; key Escape; return 1; }
    click "$RX" "$RY"; wait_for 0.8 "picked $1"
    case "$1" in 2|3|4) key Escape; wait_for 0.3 "the menu closes" ;; esac # (an on / off row leaves it open)
    dk_park; dk_settle; pv_read
}
pv_px() { # X Y -> the pixel's RRGGBB
    snap_region "$1" "$2" 1 1 "pv$1_$2"
    magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: 2>/dev/null | cut -c1-6
}

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$PV_DIR/check.png"; draw_launch 15; wait_for 1.5 "the checkerboard"; assert_no_crash
dk_begin; dk_park; dk_settle; pv_read
[[ "$PV_VIS" != 0 && "$PV_W" -gt 40 ]] && pass "the Preview is up (${PV_W} x ${PV_H} at $PV_X,$PV_Y)" || fail "no Preview: $(grep -m1 '^PVW ' "$DK_DUMP")"

# the menu
rm -f "$DK_DUMP.modal"
right_click $(( PV_X + PV_W / 2 )) $(( PV_Y + PV_H * 2 / 3 )); wait_for 0.8 "the Preview menu"
ROWS=$(grep -c '^ROW ' "$DK_DUMP.modal" 2>/dev/null)
[[ "$(modal_kind)" == preview ]] && modal_row 25 && modal_row 800 && modal_row 1 && modal_row 2 && modal_row 3 && modal_row 11 && modal_row 13 && pass "right-click: ZOOM 25-800 / FIT / SMOOTH / FP / TRANSPARENCY ($ROWS rows)" || fail "menu: $(tr '\n' ' ' < "$DK_DUMP.modal" 2>/dev/null | cut -c1-300)"
screenshot "preview-menu"
key Escape; wait_for 0.5 "menu closed"

# 50%: nearest-neighbour = one colour of the two
pv_menu 50
[[ "$PV_Z" == 50 ]] && pass "ZOOM 50%: the Preview at 50 (title PREVIEW 50%)" || fail "zoom $PV_Z (want 50)"
CX=$(( PV_X + PV_W / 2 )); CY=$(( PV_Y + PV_H * 2 / 3 ))
P1=$(pv_px "$CX" "$CY"); P1=${P1^^}
[[ "$P1" == 000000 || "$P1" == FFFFFF ]] && pass "nearest-neighbour at 50%: every 2nd pixel, one colour ($P1)" || fail "50% nearest pixel '$P1' (want 000000 / FFFFFF)"
screenshot "preview-50-nearest"

# SMOOTH: averaged - grey
pv_menu 2
P2=$(pv_px "$CX" "$CY"); P2=${P2^^}; G=$(( 16#${P2:0:2} ))
[[ "$PV_AA" == 1 && $G -ge 96 && $G -le 160 ]] && pass "SMOOTH (AA) zoomed out: the pixels averaged - grey ($P2)" || fail "smooth: aa $PV_AA pixel '$P2'"
screenshot "preview-50-smooth"

# TRANSPARENCY: BLACK, seen past the picture's edge at 25%
pv_menu 25
pv_menu 11
P3=$(pv_px $(( PV_X + 4 )) $(( PV_Y + PV_H - 4 ))); P3=${P3^^}
[[ "$PV_Z $PV_FILL" == "25 1" && "$P3" == 000000 ]] && pass "25% + TRANSPARENCY: BLACK - black past the picture ($P3)" || fail "black fill: zoom $PV_Z fill $PV_FILL corner '$P3'"
screenshot "preview-25-black"

# 25%: the picture fits, so it is centred across and sits at the top (R4-38;
# no longer off at the old top left)
snap_region $(( PV_X + PV_W / 2 )) "$PV_Y" 1 "$PV_H" "pv25col"
# picture pixels only: SMOOTH is on, so the checkerboard is grey ~128 (white at its
# edge) - the window's own title bar and bottom frame are grey 80 / 60 / 30, and
# counting any pixel brighter than 120 in sum took them for the picture (rows 0..199)
# (raw bytes, not txt: - an all-grey capture prints one number a pixel there; a Mac's was all grey)
read -r PT_FIRST PT_LAST <<< "$(magick "$SNAP_RESULT" -crop 1x0+0+0 +repage -alpha off -type TrueColor -depth 8 rgb:- 2>/dev/null | od -An -v -tu1 | tr -s ' \n' '\n' | sed '/^$/d' | paste - - - | awk '{ y = NR - 1; if ($1 == $2 && $2 == $3 && (($1 >= 100 && $1 <= 160) || $1 == 255)) { if (f == "") f = y; l = y } } END { print (f == "" ? -1 : f), (l == "" ? -1 : l) }')"
read -r _ _ _ _ _ _ _ _ _ _ _ _ PV_PX PV_PY _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"
SNAP_H=$(magick identify -format '%h' "$SNAP_RESULT" 2>/dev/null)
(( PV_PY == 0 && PT_FIRST >= 0 && PT_FIRST < SNAP_H * 3 / 10 && PT_LAST < SNAP_H * 9 / 10 )) && pass "25%: the picture across the pane's middle, at its top (rows $PT_FIRST..$PT_LAST of $SNAP_H)" || fail "25%: pan y $PV_PY, picture rows $PT_FIRST..$PT_LAST of $SNAP_H down the middle column"

# FIT
pv_menu 1
[[ "$PV_Z" -gt 25 ]] && pass "FIT: the whole picture fills the pane ($PV_Z%)" || fail "fit: zoom $PV_Z"

# the choices were saved (DRAW.cfg)
CFGF="$DRAW_ROOT/QA/DRAW.qa.cfg"
grep -q '^PREVIEW_AA=TRUE' "$CFGF" && grep -q '^PREVIEW_FILL=1' "$CFGF" && pass "SMOOTH + BLACK saved to the cfg" || fail "cfg: $(grep '^PREVIEW_AA\|^PREVIEW_FILL' "$CFGF" | tr '\n' ' ')"
assert_no_crash
assert_window_exists

DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
rm -rf "${PV_DIR:?}"
info "=== Preview view options done ==="
