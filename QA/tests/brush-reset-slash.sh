#!/bin/bash
# =============================================================================
# brush-reset-slash.sh - QA test: / with a custom brush resets the brush, and only that.
# It also flipped the grid's alignment (corner / center) behind it (2026-12-29).
# Dump: GRIDM <mode> <snap> <align>
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
info "=== / and the custom brush ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
CX=$(( VIEWPORT_W / 2 )); CY=$(( VIEWPORT_H / 2 ))
align() { awk '$1 == "GRIDM" { print $4; exit }' "$D"; }
stamp() { click "$CX" "$CY"; wait_for 0.3 "stamp"; park_mouse; wait_for 0.4 "$1"; snap_region $(( CX - 40 )) $(( CY - 40 )) 80 80 "$1" >/dev/null; }

canvas_focus b; wait_for 0.5 "dump"
A0=$(align); key slash; wait_for 0.5 "the other alignment"
[[ -n "$A0" && "$(align)" != "$A0" ]] && pass "without a brush / changes the grid's alignment ($A0 -> $(align))" || fail "alignment $A0 -> $(align)"
key slash; wait_for 0.5 "back"; [[ "$(align)" == "$A0" ]] && pass "and back" || fail "and back"

key shift+r; drag "$CX" "$CY" $(( CX + 12 )) $(( CY + 8 )); wait_for 0.4 "a block"
key m; drag $(( CX - 4 )) $(( CY - 4 )) $(( CX + 16 )) $(( CY + 12 )); wait_for 0.3 "round it"; key ctrl+b; wait_for 0.6 "the brush"
key ctrl+z; wait_for 0.3 "block gone"; key b
stamp "one"; ONE="$SNAP_RESULT"; key ctrl+z; wait_for 0.3 "undone"
key Prior; wait_for 0.3 "twice as big"; stamp "big"; assert_regions_differ "$ONE" "$SNAP_RESULT" "PgUp: the brush is bigger"; key ctrl+z; wait_for 0.3 "undone"
key slash; wait_for 0.4 "reset"; stamp "reset"; assert_regions_same "$ONE" "$SNAP_RESULT" "/ : the brush as it was" 8
[[ "$(align)" == "$A0" ]] && pass "/ left the grid's alignment alone" || fail "/ left the grid's alignment alone"
assert_no_crash
