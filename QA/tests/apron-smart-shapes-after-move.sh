#!/bin/bash
# =============================================================================
# apron-smart-shapes-after-move.sh — SMART SHAPES land on the canvas after a Move
# has promoted the layer to an apron-extended buffer (canvas (x, y) is buffer
# (x + apronW, y + apronH)).
#
# Follow-up of apron-outline-after-move.sh / apron-fill-after-move.sh (2026-12-09):
# the smart shapes (TOOLS/SS-*.BM) draw straight into LAYER_current_image&, and
# nothing in them adds the apron - check that each lands where it was dragged.
#   - polygon (KIND 0), rounded rectangle (KIND 2), dice (KIND 6), each dragged on
#     an empty part of the canvas: the region changes
# Dump: SELBAR on ... tool; SELBARC id x y w trackX (GUI/SEL-BAR.BI ids).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Smart shapes land on the canvas after a Move promotes the apron ==="

ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_K0=66 # the KIND chips, 0-9 (GUI/SEL-BAR.BI)
TOOL_SS=100
sb_read() { read -r _ S_ON _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ S_TOOL _ <<< "$(grep -m1 '^SELBAR ' "$DK_DUMP")"; }
sbc() { C_ID=""; read -r _ C_ID C_X C_Y C_W _ <<< "$(grep -m1 "^SELBARC $1 " "$DK_DUMP")"; [[ -n "$C_ID" ]]; }
settle() { wait_for 0.4 "$1"; dk_park; dk_settle; sb_read; }
dk_begin

canvas_focus b
wait_for 0.3 "Brush ready"
key bracketright; key bracketright; key bracketright
wait_for 0.2 "Brush size"

# content across the middle, then Select All + Move it past the right edge (promotes)
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"
wait_for 0.3 "Stroke"
key ctrl+a; wait_for 0.5 "Select all"
key v; wait_for 0.3 "Move tool"
drag "$CANVAS_CX" "$CANVAS_CY" $(( CANVAS_CX + 120 )) "$CANVAS_CY"
wait_for 0.5 "Moved right past the edge"
key b; wait_for 0.3 "Brush (commits the move)"
key ctrl+d; wait_for 0.2 "Deselect"
key bracketleft; key bracketleft; key bracketleft
wait_for 0.2 "Brush size 1"
assert_no_crash

wake_draw; key s; settle "smart shapes"
(( S_TOOL >= TOOL_SS && S_TOOL <= TOOL_SS + 9 )) || { fail "smart shapes: tool $S_TOOL"; assert_no_crash; exit 0; }

shape() { # shape <kind> <name> <cx> <cy>
    if sbc $(( ID_K0 + $1 )); then click $(( C_X + C_W / 2 )) $(( C_Y + ROW_H / 2 )); settle "KIND $2"; fi
    (( S_TOOL == TOOL_SS + $1 )) || { fail "KIND $2: tool $S_TOOL (wanted $(( TOOL_SS + $1 )))"; return; }
    park_mouse
    snap_region $(( $3 - 16 )) $(( $4 - 14 )) 32 28 "apron-ss-$1-before"
    local before="$SNAP_RESULT"
    drag $(( $3 - 11 )) $(( $4 - 9 )) $(( $3 + 11 )) $(( $4 + 9 ))
    wait_for 0.5 "$2 drawn"
    park_mouse
    snap_region $(( $3 - 16 )) $(( $4 - 14 )) 32 28 "apron-ss-$1-after"
    assert_regions_differ "$before" "$SNAP_RESULT" "smart shape $2 lands on the canvas after a Move promotes the apron"
    assert_no_crash
}
shape 0 "POLYGON" $(( CANVAS_CX - 38 )) $(( CANVAS_CY - 28 ))
shape 2 "ROUNDED" $(( CANVAS_CX - 38 )) $(( CANVAS_CY + 26 ))
shape 6 "DICE" $(( CANVAS_CX + 4 )) $(( CANVAS_CY + 26 ))
screenshot "apron-smart-shapes"
info "=== smart shapes on the apron: done ==="
