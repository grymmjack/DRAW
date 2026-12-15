#!/bin/bash
# =============================================================================
# dock-browser-wide.sh — QA test: the Browser docked in a side column widens
# past the old 600 px cap (Rick 2026-11-16: "when docked to left right the
# browser should allow more resizing it's width - it does not") - up to the
# window less a strip for the canvas (DOCK_panel_max_w%: SCRN.w - 200).
# Drag its column's inner edge far out: the column follows past 600 px (or, in a
# window too small for that beside the other columns, until the canvas is at its
# minimum), and stops short of the whole window.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt BROWSER_VISIBLE=1 TOOLTIPS_DISABLED=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Dock: the Browser column widens ==="
dk_begin
dk_move browser edge-left
dk_p browser; dk_slot "$P_SLOT"; dk_col "$S_COL"
(( C_SIDE == 1 )) && pass "the Browser in a left column (${C_W}px)" || fail "the Browser is not in a left column [$(dk_tree)]"
W0=$C_W; EX=$(( C_X + C_W )); EY=$(( C_Y + C_H / 2 ))
dk_drag "$EX" "$EY" $(( EX + 700 )) "$EY" 8; dk_park; dk_settle
dk_p browser; dk_slot "$P_SLOT"; dk_col "$S_COL"
info "column $W0 -> ${C_W}px (dragged its edge from $EX to $(( EX + 700 )))"
# Since 2026-12-12 a widened column gives its width back before the layout hides
# another column (DOCK_row_item&: the TEXTMODE fix), so in a window too small for
# 600+ beside the other columns it widens until the canvas is at its minimum
# (DOCK_MIN_CANVAS_W = 160) - the row is full - instead of hiding them.
dk_scr
if (( C_W > 620 )); then pass "the Browser column widens past 600: ${C_W}px"
elif (( C_W > W0 && CAN_RX - CAN_LX <= 162 )); then pass "the Browser column widens until the canvas is at its minimum: ${C_W}px (canvas $(( CAN_RX - CAN_LX ))px)"
else fail "the Browser column stops at ${C_W}px (was $W0; canvas $(( CAN_RX - CAN_LX ))px)"; fi
(( C_X + C_W < 958 - 150 )) && pass "the canvas keeps a strip (column ends at $(( C_X + C_W )))" || fail "the column reaches $(( C_X + C_W )) of the window"
screenshot "dock-browser-wide"
dk_check "the wide Browser column"
assert_window_exists
info "=== Dock: Browser column done ==="
