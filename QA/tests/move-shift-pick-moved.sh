#!/bin/bash
# =============================================================================
# move-shift-pick-moved.sh - QA test: Shift+click with the Move tool picks the topmost layer that has
# something there - also when that layer was moved: its buffer then is larger than the canvas (an
# apron), and the search read the canvas place in it (found while filming the tutorial, 2026-12-29).
# Dump: LAYERN slot current name.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE GRID_SNAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Move: Shift+click picks a moved layer ==="
dk_begin
cur() { dk_settle; awk '$1 == "LAYERN" && $3 == -1 { print $2; exit }' "$DK_DUMP"; }
BG=$(cur)
key b; wait_for 0.3 "brush"; key bracketright bracketright bracketright bracketright; drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 100 )) "$CANVAS_CY"; wait_for 0.5 "a line on the background"
key ctrl+shift+n; wait_for 0.6 "a new layer"; NEW=$(cur)
[[ -n "$NEW" && "$NEW" != "$BG" ]] && pass "two layers ($BG, $NEW)" || fail "layers: '$BG', '$NEW'"
click "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.4 "a dab on it"
key v; wait_for 0.3 "move"; drag "$CANVAS_CX" "$CANVAS_CY" $(( CANVAS_CX + 60 )) "$CANVAS_CY"; wait_for 0.4 "moved"; key Return; wait_for 0.5 "put down"
pick() { key v; wait_for 0.3 "move"; driver_input_key_hold down shift; sleep 0.15; click "$1" "$CANVAS_CY"; driver_input_key_hold up shift; wait_for 0.5 "Shift+click"; }
pick $(( CANVAS_CX - 30 )); [[ "$(cur)" == "$BG" ]] && pass "beside it: the background" || fail "beside it: $(cur), wanted $BG"
key Return; wait_for 0.4 "let go"
pick $(( CANVAS_CX + 60 )); [[ "$(cur)" == "$NEW" ]] && pass "on the moved dab: its layer" || fail "on the moved dab: $(cur), wanted $NEW"
key Return; wait_for 0.4 "let go"
pick "$CANVAS_CX"; [[ "$(cur)" == "$BG" ]] && pass "where the dab was: the background" || fail "where it was: $(cur), wanted $BG"
key Escape; assert_no_crash
