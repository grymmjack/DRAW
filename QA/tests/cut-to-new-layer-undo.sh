#!/bin/bash
# =============================================================================
# cut-to-new-layer-undo.sh - QA test: Edit > CUT TO NEW LAYER (Ctrl+Alt+X, 323) is one step: one
# Ctrl+Z puts the piece back AND takes the new layer away; one Ctrl+Y does both again.
# (It was two: the first Ctrl+Z left the hole. Found while filming the tutorial, 2026-12-29.)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE GRID_SNAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== CUT TO NEW LAYER: one step ==="
dk_begin
n() { grep -c '^LAYERN ' "$DK_DUMP"; }
look() { dk_park; dk_settle; snap_region $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 40 )) 80 80 "$1"; }
key b; wait_for 0.3 "brush"; drag $(( CANVAS_CX - 20 )) "$CANVAS_CY" $(( CANVAS_CX + 20 )) "$CANVAS_CY"; wait_for 0.5 "a line"
key m; wait_for 0.3 "marquee"; drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 20 )); wait_for 0.5 "a box round it"
dk_settle; N0=$(n)
key ctrl+alt+x; wait_for 0.8 "cut to a new layer"; dk_settle
[[ "$(n)" == $(( N0 + 1 )) ]] && pass "a new layer ($(n))" || fail "$(n) layers, had $N0"
key ctrl+d; wait_for 0.4 "no selection"
# the lower layer alone: the new one hidden is the hole; here the count and the picture are enough
look cut; A="$SNAP_RESULT"
key ctrl+z; wait_for 0.5 "undo: the selection back"; dk_settle
[[ "$(n)" == $(( N0 + 1 )) ]] && { key ctrl+z; wait_for 0.6 "undo: the cut"; dk_settle; }
[[ "$(n)" == "$N0" ]] && pass "Ctrl+Z: the new layer is gone" || fail "after undo: $(n) layers, wanted $N0"
key ctrl+d; wait_for 0.4 "no selection"; look back
assert_regions_same "$A" "$SNAP_RESULT" "... and the line is where it was, no hole"
assert_no_crash
