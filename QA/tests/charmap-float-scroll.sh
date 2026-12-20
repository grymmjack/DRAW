#!/bin/bash
# =============================================================================
# charmap-float-scroll.sh — QA test: the floating character map resizes like
# a regular window (R4-28, Rick 2026-12-07: "i should be able to resize the
# character map smaller than the columns and height ... scroll on bottom /
# right side, etc. like a regular window").
#
#   1 floated, then its corner dragged out: it stops at its whole grid - no gap
#     right of or under the cells, nothing to scroll
#   2 its corner dragged in: narrower and shorter than the grid - a scrollbar
#     under the grid and one right of it
#   3 Shift+Wheel scrolls sideways; the horizontal thumb dragged to the end
#     shows the last column; the cell under the pointer is the scrolled one
#   4 the wheel scrolls the rows; the vertical thumb dragged to the end shows
#     the last row
#
# Dump: P charmap ... (the window: FX FY FW FH); CMAP scrollY max rows cellH
# step gridY panelY2 barH hover; CMAPC cols cellW pad panelW inRow; CMAPX
# scrollX maxX scrollY maxY gridW gridH fullW fullH (units); CMAPSB axis x y w
# h thumb len (track in viewport px).
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CHARMAP_VISIBLE=1 CHARMAP_ZOOM_LEVEL=2
# QA-DISPLAY-SCALE: 2   (sizes as DRAW draws them at DISPLAY_SCALE 2 - a Retina Mac run pins 1 until QB64-PE #789, and skips it)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Character map: a floating window that scrolls ==="
cm_read() {
    read -r _ CM_SY CM_MY CM_ROWS CM_CH CM_STEP CM_GY CM_Y2 CM_BAR CM_HOV _ <<< "$(grep -m1 '^CMAP ' "$DK_DUMP")"
    read -r _ CM_COLS CM_CW CM_PAD CM_PW _ <<< "$(grep -m1 '^CMAPC ' "$DK_DUMP")"
    read -r _ X_SX X_MX X_SY X_MY X_GW X_GH X_FW X_FH _ <<< "$(grep -m1 '^CMAPX ' "$DK_DUMP")"
    SB1=$(grep -m1 '^CMAPSB 1 ' "$DK_DUMP"); SB2=$(grep -m1 '^CMAPSB 2 ' "$DK_DUMP")
    dk_p charmap
}
corner_drag() { # DX DY: the window's bottom right corner dragged by that much
    local cx=$(( P_FX + P_FW - 2 )) cy=$(( P_FY + P_FH - 2 ))
    dk_drag "$cx" "$cy" $(( cx + $1 )) $(( cy + $2 )); dk_park; dk_settle; cm_read
}

dk_begin
dk_scr
dk_move charmap float $(( (CAN_LX + CAN_RX) / 2 - 60 )) $(( DOCK_TOP + 40 ))
dk_expect_floating charmap
cm_read
info "floating at $P_FX,$P_FY ${P_FW}x$P_FH; grid ${X_GW}x$X_GH units (full ${X_FW}x$X_FH), $CM_COLS cols x $CM_ROWS rows"

# 1 out: no bigger than its grid
corner_drag 400 400
PH=$(( CM_Y2 - (CM_GY - 2) + 1 ))
info "dragged out: ${P_FW}x$P_FH; panel ${CM_PW}x$PH units; scroll max $X_MX / $X_MY"
(( CM_PW <= X_FW + 1 && PH <= X_FH + 1 )) && pass "dragged out it stops at its grid (${CM_PW}x$PH, full ${X_FW}x$X_FH) - no gap" || fail "bigger than its grid: panel ${CM_PW}x$PH, full ${X_FW}x$X_FH"
(( X_MX == 0 )) && [[ -z "$SB2" ]] && pass "... nothing to scroll sideways" || fail "sideways: max $X_MX [$SB2]"
screenshot "charmap-float-full"
FULL_W=$P_FW; FULL_H=$P_FH

# 2 in: smaller than its grid, both scrollbars
corner_drag $(( -P_FW / 2 )) $(( -P_FH / 2 ))
info "dragged in: ${P_FW}x$P_FH; scroll max $X_MX / $X_MY"
(( P_FW < FULL_W - 20 && P_FH < FULL_H - 20 )) && pass "smaller than its grid (${FULL_W}x$FULL_H -> ${P_FW}x$P_FH)" || fail "did not shrink: ${FULL_W}x$FULL_H -> ${P_FW}x$P_FH"
(( X_MX > 0 )) && [[ -n "$SB2" ]] && pass "a scrollbar under the grid (scrolls $X_MX sideways)" || fail "no horizontal scrollbar: max $X_MX [$SB2]"
(( X_MY > 0 )) && [[ -n "$SB1" ]] && pass "a scrollbar right of the grid (scrolls $X_MY down)" || fail "no vertical scrollbar: max $X_MY [$SB1]"
screenshot "charmap-float-small"

# 3 sideways: Shift+Wheel, then the thumb to the end
GX=$(( P_X + 20 )); GY=$(( P_Y + 20 ))
with_mods shift scroll_down "$GX" "$GY"; sleep 0.4; dk_park; dk_settle; cm_read
(( X_SX > 0 && X_SY == 0 )) && pass "Shift+Wheel scrolls sideways ($X_SX)" || fail "Shift+Wheel: scrollX $X_SX scrollY $X_SY"
read -r _ _ TX TY TW TH _ <<< "$SB2"
dk_drag $(( TX + 3 )) $(( TY + TH / 2 )) $(( TX + TW + 40 )) $(( TY + TH / 2 )); dk_park; dk_settle; cm_read
(( X_SX == X_MX )) && pass "the thumb dragged to the end: the last column ($X_SX of $X_MX)" || fail "thumb drag: scrollX $X_SX of $X_MX"
STEP_X=$(( CM_CW + CM_PAD ))
hover $(( P_X + 3 )) $(( P_Y + 3 )); sleep 0.3; hover $(( P_X + 4 )) $(( P_Y + 4 )); sleep 0.3; dk_settle; cm_read
WANT=$(( X_SX / STEP_X ))
(( CM_HOV >= 0 && CM_HOV % CM_COLS == WANT )) && pass "the cell under the pointer is the scrolled one (column $WANT)" || fail "hover cell $CM_HOV (want column $WANT of $CM_COLS)"
screenshot "charmap-float-right"

# 4 down: the wheel, then the thumb to the end
scroll_down "$GX" "$GY"; sleep 0.4; dk_park; dk_settle; cm_read
(( X_SY > 0 && X_SX == X_MX )) && pass "the wheel scrolls the rows ($X_SY), sideways stays" || fail "wheel: scrollY $X_SY scrollX $X_SX"
read -r _ _ TX TY TW TH _ <<< "$SB1"
dk_drag $(( TX + TW / 2 )) $(( TY + 3 )) $(( TX + TW / 2 )) $(( TY + TH + 40 )); dk_park; dk_settle; cm_read
(( X_SY == X_MY )) && pass "the thumb dragged to the end: the last row ($X_SY of $X_MY)" || fail "thumb drag: scrollY $X_SY of $X_MY"
screenshot "charmap-float-bottom-right"
assert_no_crash
assert_window_exists
info "=== Character map floating scroll done ==="
