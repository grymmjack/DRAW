#!/bin/bash
# =============================================================================
# view-shift-wheel-pan.sh — QA test: Shift+Wheel pans the canvas the way a
# scroll goes (Rick 2026-12-07: it was reversed). Wheel up shows what is above:
# the canvas moves DOWN on screen; wheel down moves it up.
# Dump: CANVR x y w h (the canvas on screen, viewport px).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Shift+Wheel pan direction ==="
dk_begin
canvas_focus b; wait_for 0.3 "brush"; dk_park; dk_settle
cr_y() { grep -m1 '^CANVR ' "$DK_DUMP" | awk '{print $3}'; }
Y0=$(cr_y)
with_mods shift scroll_up "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.5 "Shift+wheel up"; dk_park; dk_settle
Y1=$(cr_y)
(( Y1 > Y0 )) && pass "Shift+Wheel up: the canvas moves down (y $Y0 -> $Y1)" || fail "Shift+Wheel up: canvas y $Y0 -> $Y1 (should grow)"
with_mods shift scroll_down "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.5 "Shift+wheel down"; dk_park; dk_settle
Y2=$(cr_y)
(( Y2 < Y1 )) && pass "Shift+Wheel down: the canvas moves up (y $Y1 -> $Y2)" || fail "Shift+Wheel down: canvas y $Y1 -> $Y2 (should shrink)"
key ctrl+0; wait_for 0.3 "view reset"
assert_no_crash
assert_window_exists
info "=== Shift+Wheel pan direction done ==="
