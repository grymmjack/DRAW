#!/bin/bash
# =============================================================================
# symbol-instance-pasted.sh - QA test: CREATE INSTANCE of a pasted layer.
# A pasted (or moved) layer has an apron round the canvas. The instance took the place of its
# content with the apron in it, so it was drawn outside of the canvas: an empty layer, and a
# drag with Move moved nothing (SYMBOL_create_child, 2026-12-29).
# Dump: MOVE <active> <transforming> <symbol> <layer> <ox> <oy> <cx> <cy> | MARQ <active> <user> <x> <y> <w> <h>
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== An instance of a pasted layer ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
pcmd() { park_mouse; key question; wait_for 0.8 "palette"; type_text "$1"; wait_for 0.5 "filter"; key Return; wait_for 0.8 "$1"; }
marq() { awk '$1 == "MARQ" { print $4, $5, $6, $7; exit }' "$D"; }
layer() { awk '$1 == "MOVE" { print $5; exit }' "$D"; }
CX=$(( VIEWPORT_W / 2 )); CY=$(( VIEWPORT_H / 2 ))

canvas_focus b
key shift+r; drag "$CX" "$CY" $(( CX + 20 )) $(( CY + 16 )); wait_for 0.4 "a block"
key ctrl+a; wait_for 0.3 "all"; key ctrl+c; wait_for 0.5 "copied"; key ctrl+d; wait_for 0.3 "no selection"
key ctrl+shift+v; wait_for 1.0 "pasted to a new layer"; key Return; wait_for 0.5 "done"
key v; wait_for 0.5 "Move"; drag $(( CX + 10 )) $(( CY + 8 )) $(( CX + 10 )) $(( CY + 48 )); wait_for 0.4 "the pasted block moved: it has an apron"; key Return; wait_for 0.4 "done"; key b
pcmd "convert to symbol"; pcmd "create symbol instance"
key v; wait_for 0.6 "Move holds the instance"; park_mouse; wait_for 0.4 "dump"
read -r BX BY BW BH < <(marq); info "the instance: $BX,$BY ${BW}x$BH"
if (( BW > 0 && BW < 60 && BH > 0 && BH < 60 )); then pass "the instance has the block's pixels ($BW x $BH)"; else fail "the instance is empty or not on the canvas ($BX,$BY $BW x $BH)"; fi

snap_region $(( CX + 60 )) $(( CY - 50 )) 40 40 "target" >/dev/null; T="$SNAP_RESULT"
drag $(( CX + 10 )) $(( CY + 48 )) $(( CX + 80 )) $(( CY - 30 )); wait_for 0.5 "dragged"; key Return; wait_for 0.4 "done"; key b; park_mouse; wait_for 0.4 "shown"
snap_region $(( CX + 60 )) $(( CY - 50 )) 40 40 "target-after" >/dev/null
assert_regions_differ "$T" "$SNAP_RESULT" "the drag put the instance in its new place"
screenshot "symbol-instance"

# --- the original is painted on: the instance follows, and what was there stays in its place -------------
inst() { park_mouse; wait_for 0.4 "$1"; snap_region $(( CX + 50 )) $(( CY - 60 )) 70 60 "$1" >/dev/null; }
inst "one"; ONE="$SNAP_RESULT"
pcmd "select parent"; key b
key x; wait_for 0.3 "the other color: transparent"
drag $(( CX + 6 )) $(( CY + 50 )) $(( CX + 14 )) $(( CY + 50 )); wait_for 0.5 "a line on the original"
inst "two"; assert_regions_differ "$ONE" "$SNAP_RESULT" "a stroke on the original is on the instance too"
key ctrl+z; wait_for 0.5 "undone"; inst "undone"; assert_regions_same "$ONE" "$SNAP_RESULT" "its undo is on the instance too" 8
key x; wait_for 0.3 "white again (the other one is transparent)"
drag $(( CX + 10 )) $(( CY + 36 )) $(( CX + 14 )) $(( CY + 36 )); wait_for 0.5 "a line above the original's block"
inst "grown"; n=$(qa_px_diff "$ONE" "$SNAP_RESULT")
(( n > 0 && n < 600 )) && pass "the original grew upwards: the instance got the line and did not move ($n px)" || fail "the original grew upwards: $n px of the instance changed"
key ctrl+z; wait_for 0.5 "undone"; inst "back"; assert_regions_same "$ONE" "$SNAP_RESULT" "and back" 8
assert_no_crash
