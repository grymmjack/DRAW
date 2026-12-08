#!/bin/bash
# =============================================================================
# textmode-stamp-mouse.sh — QA test: the mouse paints with a TEXTMODE stamp
# (R4-34, Rick 2026-12-07: "when i have paste as stamp enabled, i'd like to use
# the mouse as a textmode brush basically - so keep existing keyboard stuff but
# let the mouse paint with the stamp like a custom brush in pixel mode ...
# then hit esc/enter to be done with that").
#
#   1 Alt+S with the mouse resting on the grid: the float stays put (keys rule)
#   2 the float follows the pointer, centred on its cell
#   3 a click stamps; the stamp floats on
#   4 a drag stamps at every cell it enters
#   5 Ctrl+Z takes one press's stamps away, the stamp still floats; Ctrl+Y
#   6 Enter ends it - no stamp left where the pointer was
#
# Dump: TMFL active stamp blend c r; TMR row |cells (. = empty); TMG ...;
# CANVAS w h; CANVR x y w h.
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the mouse paints with the stamp ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
cell_xy() { cv_read; VX=$(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )); VY=$(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H )); }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_settle; tg_read; }
tfl() { grep -m1 '^TMFL ' "$DK_DUMP" | cut -d' ' -f2-; }
row() { tr_row "$1" | cut -c"$2"-"$3"; } # ROW FROM TO (1-based columns of the row text)
to_cell() { cell_xy "$1" "$2"; hover "$VX" "$VY"; wait_for 0.4 "pointer at cell $1,$2"; dk_settle; }

dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle; tg_read
[[ -n "$G_SLOT" ]] && pass "a TEXTMODE layer (${G_COLS}x$G_ROWS)" || { fail "no TEXTMODE layer"; exit 0; }
# "XY" on row 2 at column 1, marked
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"; type_text "XY"; wait_for 0.4 "XY"
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"; tkey shift+Right

# 1 Alt+S, the mouse resting on the grid (on the block)
tkey alt+s
[[ "$(tfl)" == "-1 -1 0 1 2" ]] && pass "Alt+S: a stamp float, left where the block is (the mouse did not move)" || fail "alt+s: TMFL $(tfl)"

# 2 it follows the pointer, centred on its cell (2 wide: the pointer on its left cell)
to_cell 10 5
[[ "$(tfl)" == "-1 -1 0 10 5" && "$(row 5 11 12)" == "XY" ]] && pass "the stamp follows the pointer (cell 10,5)" || fail "follow: TMFL $(tfl) row 5 [$(row 5 9 14)]"
to_cell 30 6
[[ "$(tfl)" == "-1 -1 0 30 6" && "$(row 5 11 12)" == ".." ]] && pass "... and on (30,6), nothing left behind" || fail "follow 2: TMFL $(tfl) row 5 [$(row 5 9 14)]"
screenshot "textmode-stamp-mouse-follow"

# 3 a click stamps; the stamp floats on
cell_xy 10 5; click "$VX" "$VY"; wait_for 0.5 "stamp"; dk_settle
to_cell 20 5
[[ "$(row 5 11 12)|$(row 5 21 22)|$(tfl | cut -d' ' -f1-2)" == "XY|XY|-1 -1" ]] && pass "a click stamps at 10,5 and the stamp floats on (now at 20,5)" || fail "click: row 5 [$(row 5 9 24)] TMFL $(tfl)"

# 4 a drag stamps at every cell it enters
cell_xy 4 8; A_X=$VX; A_Y=$VY; cell_xy 12 8
dk_drag "$A_X" "$A_Y" "$VX" "$VY" 16
dk_settle
R8=$(row 8 1 16); info "row 8 after the drag: [$R8]"
NX=$(tr -cd 'X' <<< "$R8" | wc -c)
[[ "${R8:4:1}" == X && "${R8:12:2}" == XY && $NX -ge 4 ]] && pass "a drag stamps along its way ($NX stamps from 4 to 12: [$R8])" || fail "drag: row 8 [$R8]"
screenshot "textmode-stamp-mouse-drag"

# 5 one undo a press: the drag's stamps go, the click's stay; the stamp still floats
to_cell 30 12
tkey ctrl+z
[[ "$(row 8 1 16)" == "................" && "$(row 5 11 12)" == "XY" && "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "Ctrl+Z: the drag's stamps go (one step), the click's stays, still stamping" || fail "undo: row 8 [$(row 8 1 16)] row 5 [$(row 5 9 14)] TMFL $(tfl)"
tkey ctrl+z
[[ "$(row 5 11 12)" == ".." && "$(row 2 2 3)" == "XY" ]] && pass "Ctrl+Z again: the click's stamp goes, the block it came from stays" || fail "undo 2: row 5 [$(row 5 9 14)] row 2 [$(row 2 1 6)]"
tkey ctrl+y
[[ "$(row 5 11 12)" == "XY" && "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "Ctrl+Y: the click's stamp is back, still stamping" || fail "redo: row 5 [$(row 5 9 14)] TMFL $(tfl)"

# 6 Enter: done, nothing stamped where the pointer is
to_cell 40 14
[[ "$(row 14 41 42)" == "XY" ]] || fail "the float at 40,14 before Enter: [$(row 14 39 44)]"
tkey Return
[[ "$(tfl | cut -d' ' -f1)" == 0 && "$(row 14 41 42)" == ".." && "$(row 5 11 12)" == "XY" ]] && pass "Enter: done - no stamp where the pointer was, the stamps stay" || fail "enter: TMFL $(tfl) row 14 [$(row 14 39 44)] row 5 [$(row 5 9 14)]"
to_cell 50 15
[[ "$(row 15 51 52)" == ".." ]] && pass "after Enter the pointer moves nothing" || fail "after enter: row 15 [$(row 15 49 54)]"

assert_no_crash
assert_window_exists
key Escape; key Escape
draw_quit; draw_settle
info "=== TEXTMODE stamp with the mouse done ==="
