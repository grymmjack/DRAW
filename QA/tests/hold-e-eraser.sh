#!/bin/bash
# =============================================================================
# hold-e-eraser.sh - HOLD E: held and clicked it is the Eraser for that long, held with
# no click it stays the Eraser (Rick, 2026-12-26: "that's probably what user wanted").
# From the Brush, and from Dot, which keeps its own tool while E is held.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== HOLD E ==="

tool() { # -> TL, the tool in use (a hover makes DRAW write the dump)
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    TL="$(awk '/^VIEW /{print $5; exit}' "$DK_DUMP" | tr -d '\r')"
}
e_hold() { # [click] - E down for longer than a tap
    draw_focus; raw_key down e; sleep 0.5
    [[ -n "${1-}" ]] && { click "$CANVAS_CX" "$CANVAS_CY"; sleep 0.2; }
    raw_key up e; sleep 0.3
}

canvas_focus b; tool; BRUSH=$TL
key e; wait_for 0.3 "tap"; tool; ERASER=$TL
[[ -n "$ERASER" && "$ERASER" != "$BRUSH" ]] && pass "a tap of E: the Eraser ($BRUSH -> $ERASER)" || fail "tap: $BRUSH -> $ERASER"

canvas_focus b; e_hold click; tool
[[ "$TL" == "$BRUSH" ]] && pass "held and clicked: back to the Brush" || fail "held and clicked: tool $TL, wanted $BRUSH"

canvas_focus b; e_hold; tool
[[ "$TL" == "$ERASER" ]] && pass "held, no click: the Eraser stays" || fail "held, no click: tool $TL, wanted $ERASER"

key b; wait_for 0.3 "Brush"; tool
[[ "$TL" == "$BRUSH" ]] && pass "B: the Brush again" || fail "B: tool $TL"
snap_region $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 20 )) 40 40 "he-before"; A="$SNAP_RESULT"
click "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.3 "a dab"; hover 300 250; wait_for 0.2 "off it"
snap_region $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 20 )) 40 40 "he-after"
assert_regions_differ "$A" "$SNAP_RESULT" "it paints with its color, not transparent"

canvas_focus d; tool; DOT=$TL
e_hold click; tool
[[ "$TL" == "$DOT" && "$DOT" != "$BRUSH" ]] && pass "Dot, held and clicked: still Dot" || fail "Dot: tool $TL, wanted $DOT"
e_hold; tool
[[ "$TL" == "$ERASER" ]] && pass "Dot, held, no click: the Eraser" || fail "Dot, no click: tool $TL, wanted $ERASER"
assert_no_crash
assert_window_exists
