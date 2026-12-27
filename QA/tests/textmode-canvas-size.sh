#!/bin/bash
# =============================================================================
# textmode-canvas-size.sh — QA test: TEXTMODE [CANVAS...] (Rick 2026-12-07):
# any COLUMNS X ROWS (XBIN and the like), resized from the top left.
#
#   1 [CANVAS...] on the Text bar (control 11); "100X40": the grid 100 x 40,
#     the typed cells kept where they were, the canvas sized to it
#   2 "3X2": cells past the new edges go; "10X5" again: the new cells blank
#   3 Ctrl+Z: the size before (3 x 2)
#   4 a bad answer ("BIG") changes nothing
#
# Dump: TMBC id x y w; TMG slot cols rows cw ch ...; TMR row |cells (. blank);
# CANVR x y w h.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE [CANVAS...] ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
csize() { # ANSWER: [CANVAS...], type it, Enter
    tm_ctl 11 || { fail "no [CANVAS...] (TMBC 11)"; return; }
    click "$CX" "$CY"; wait_for 1.0 "the CANVAS dialog"
    key ctrl+a; type_text "$1"; key Return Return; wait_for 1.0 "canvas $1"
    dk_park; dk_settle; tg_read
}

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 4 )) $(( CR_Y + 8 )); wait_for 0.6 "a TEXTMODE layer"
type_text "ABCD"; key Return; type_text "EF"; wait_for 0.5 "typed"; dk_park; dk_settle; tg_read
[[ "$G_COLS $G_ROWS" == "80 25" && "$(tr_row 0 | cut -c1-5)|$(tr_row 1 | cut -c1-3)" == "ABCD.|EF." ]] && pass "an 80 x 25 layer, ABCD / EF typed" || fail "start: $G_COLS x $G_ROWS [$(tr_row 0 | cut -c1-5)] [$(tr_row 1 | cut -c1-3)]"
tm_ctl 11 && pass "[CANVAS...] on the Text bar" || fail "no [CANVAS...] (TMBC 11): $(grep '^TMBC ' "$DK_DUMP" | tr '\n' ' ')"

# 1 grow
csize "100X40"
[[ "$G_COLS $G_ROWS" == "100 40" ]] && pass "100X40: the grid 100 x 40" || fail "grid $G_COLS x $G_ROWS (want 100 x 40)"
[[ "$(tr_row 0 | cut -c1-5)|$(tr_row 1 | cut -c1-3)" == "ABCD.|EF." ]] && pass "... the cells kept from the top left" || fail "cells moved: [$(tr_row 0 | cut -c1-5)] [$(tr_row 1 | cut -c1-3)]"
[[ "$CV_W $CV_H" == "$(( 100 * G_CW )) $(( 40 * G_CH ))" || "$CV_W" -ge $(( 100 * G_CW )) ]] && pass "... the canvas fits it ($CV_W x $CV_H)" || fail "canvas $CV_W x $CV_H for 100 x 40 cells of $G_CW x $G_CH"
screenshot "textmode-canvas-100x40"

# 2 shrink, then grow again: what went stays gone
csize "3X2"
[[ "$G_COLS $G_ROWS $(tr_row 0)|$(tr_row 1)" == "3 2 ABC|EF." ]] && pass "3X2: cells past the new edges go (ABC / EF.)" || fail "3x2: $G_COLS x $G_ROWS [$(tr_row 0)] [$(tr_row 1)]"
csize "10X5"
[[ "$G_COLS $G_ROWS $(tr_row 0)|$(tr_row 4)" == "10 5 ABC.......|.........." ]] && pass "10X5: the new cells are blank (D did not come back)" || fail "10x5: $G_COLS x $G_ROWS [$(tr_row 0)] [$(tr_row 4)]"

# 3 undo
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle; tg_read
[[ "$G_COLS $G_ROWS" == "3 2" ]] && pass "Ctrl+Z: the size before (3 x 2)" || fail "undo: $G_COLS x $G_ROWS"

# 4 a bad answer
csize "BIG"
[[ "$G_COLS $G_ROWS" == "3 2" ]] && pass "a bad answer changes nothing" || fail "after BIG: $G_COLS x $G_ROWS"
assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== TEXTMODE [CANVAS...] done ==="
