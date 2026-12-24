#!/bin/bash
# =============================================================================
# stroke-over-panel.sh - QA test: a stroke that runs over a docked panel hides the panel;
# the canvas keeps its place until the stroke ends (SCRN.shiftHold, INPUT/MOUSE
# MOUSE_handle_ui_autohide_restore + OUTPUT/SCREEN SCREEN_compute_layout_now). It was centred
# again in the wider space at once: the rest of the stroke landed half a column beside the
# pointer (2026-12-24, a TEXTMODE gradient 76 px short).
#   1. a line from the canvas over the Layers panel: the panel hides, CANVR does not move
#   2. back on the canvas and released: the line ends under the pointer
#   3. the panel is back, CANVR as before
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== A stroke over a docked panel ==="
canvr() { grep -m1 '^CANVR ' "$DK_DUMP"; }
layersw() { awk '$1 == "SLOT" && $NF == "layers" { c = $3 } $1 == "COL" { w[$2] = $7; } END { print w[c] + 0 }' "$DK_DUMP"; }   # its column: 0 = not shown
at() { snap_region $(( $1 - 2 )) $(( Y - 3 )) 4 6 "$2"; }

dk_begin
X=$CANVAS_CX; Y=$CANVAS_CY; E1=$(( X - 60 ))
key l; wait_for 0.4 "Line tool"; park_mouse; dk_settle
at $(( E1 + 6 )) on0; A0=$SNAP_RESULT
at $(( E1 - 12 )) off0; B0=$SNAP_RESULT
C0=$(canvr); W0=$(layersw)
(( ${W0:-0} > 0 )) && pass "the Layers panel is docked ($W0 px)" || fail "no Layers panel in the dump"

# --- 1. over the panel ---
mouse_down "$X" "$Y"; hover $(( X - 40 )) "$Y"; qa_frames 3 0.4
hover $(( W0 / 2 )) "$Y"; qa_frames 4 0.6; hover $(( W0 / 2 + 4 )) "$Y"; qa_frames 4 0.6
[[ "$(layersw)" == 0 ]] && pass "the panel hides under the stroke" || fail "the panel stayed: $(layersw) px"
[[ "$(canvr)" == "$C0" ]] && pass "the canvas keeps its place ($C0)" || fail "the canvas moved in the stroke: $C0 -> $(canvr)"

# --- 2. back and released ---
hover "$E1" "$Y"; qa_frames 4 0.6; mouse_up; wait_for 0.5 "released"; park_mouse; dk_settle
at $(( E1 + 6 )) on1; assert_regions_differ "$A0" "$SNAP_RESULT" "the line reaches the pointer"
at $(( E1 - 12 )) off1; assert_regions_same "$B0" "$SNAP_RESULT" "and ends there" 0

# --- 3. all back ---
[[ "$(layersw)" == "$W0" && "$(canvr)" == "$C0" ]] && pass "the panel is back, the canvas as before" || fail "after: panel $(layersw) (was $W0), $(canvr) (was $C0)"
assert_no_crash
info "=== A stroke over a docked panel: done ==="
