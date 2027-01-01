#!/bin/bash
# =============================================================================
# trackpad-twice.sh - QA test: a double-tap with two fingers fits the picture, the next one goes back
# (INPUT/TRACKPAD TRK_twice); the trackpad's tick when a drag snaps and when a pinch comes to 100%
# (TRK_snapped, TRK_feel). The Mac's own part is played by a file: QA_TRACKPAD.
# Dump: VIEW <zoom %> ..., CVORG <canvas x y on the screen>, TICKS <how many so far>
# QA-OPTIONS: DEFAULT_BRUSH_SIZE=1 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt QA_TRACKPAD=QA/.trackpad.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SNAP_OBJECTS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Trackpad: the double-tap, the tick ==="
dk_begin
FEED="$DRAW_ROOT/QA/.trackpad.txt"
fingers() { printf '%s\n' "$@" > "$FEED.new"; mv "$FEED.new" "$FEED"; local n=0; while [[ -f "$FEED" && $n -lt 40 ]]; do sleep 0.1; n=$((n + 1)); done; wait_real 0.5 "gesture"; dk_settle; }
view() { echo "$(awk '$1 == "VIEW" { print $2; exit }' "$DK_DUMP" | tr -d '\r') $(sed -n 's/^CVORG //p' "$DK_DUMP" | tr -d '\r' | cut -d' ' -f1,2)"; }
ticks() { dk_settle; sed -n 's/^TICKS *//p' "$DK_DUMP" | tr -d '\r'; }
CX=$(( VIEWPORT_W / 2 )); CY=$(( VIEWPORT_H / 2 ))
twice() { fingers "TWICE,0,0"; }

info "--- the double-tap ---"
hover "$CX" "$CY"; wait_for 0.5 "over the canvas"; dk_settle
fingers "PINCH,0.9,0"; fingers "PAN,$(( 51 * DISPLAY_SCALE )),$(( 33 * DISPLAY_SCALE ))"; O=$(view); twice; FIT=$(view) # (a place that is never the fit)
[[ "$FIT" != "$O" ]] && pass "the picture fits ($O -> $FIT)" || fail "a double-tap did nothing: $O"
fingers "PINCH,0.9,0"; fingers "PAN,$(( 37 * DISPLAY_SCALE )),$(( 21 * DISPLAY_SCALE ))"; A=$(view)
[[ "$A" != "$FIT" ]] && pass "zoomed in and moved ($A)" || fail "the pinch did nothing: $A"
twice; V=$(view); [[ "$V" == "$FIT" ]] && pass "a double-tap: it fits again" || fail "a double-tap: $V, not $FIT"
twice; V=$(view); [[ "$V" == "$A" ]] && pass "the next: the zoom and place before" || fail "the next: $V, not $A"
twice; fingers "PAN,$(( 30 * DISPLAY_SCALE )),0"; B=$(view); twice; V=$(view); [[ "$V" == "$FIT" ]] && pass "moved meanwhile: it fits" || fail "moved meanwhile: $V"
twice; V=$(view); [[ "$V" == "$B" ]] && pass "and back to that place" || fail "back: $V, not $B"
dk_visible layers; hover $(( S_X + S_W / 2 )) $(( S_Y + S_H / 2 )); wait_for 0.5 "over the Layers"; dk_settle
V=$(view); twice; [[ "$(view)" == "$V" ]] && pass "over the Layers: nothing" || fail "over the Layers: $V -> $(view)"
screenshot "trackpad-twice"

info "--- the tick ---"
hover "$CX" "$CY"; wait_for 0.5 "over the canvas"; dk_settle
T0=$(ticks); drag "$CX" "$CY" $(( CX + 60 )) "$CY"; wait_for 0.5 "a stroke"; T=$(ticks)
[[ -n "$T0" && "$T" == "$T0" ]] && pass "a stroke with no snapping: no tick" || fail "no snapping: $T0 -> $T"
key semicolon; wait_for 0.5 "grid snap"; dk_settle
grep -q "^SNAP 1 1" "$DK_DUMP" && pass "the grid snaps" || fail "grid snap is off: $(grep '^SNAP ' "$DK_DUMP")"
T0=$(ticks); hover "$CX" "$CY"; hover $(( CX + 50 )) $(( CY + 30 )); wait_for 0.4 "hover"; T=$(ticks)
[[ "$T" == "$T0" ]] && pass "no button down: no tick" || fail "hovering ticks: $T0 -> $T"
click "$CX" "$CY"; wait_for 0.4 "a click"; T=$(ticks); [[ "$T" == "$T0" ]] && pass "a press alone: no tick" || fail "a click ticks: $T0 -> $T"
mouse_down "$CX" "$CY"; for i in 1 2 3 4 5 6; do hover $(( CX + i * 15 )) "$CY"; sleep 0.12; done; wait_real 0.5 "resting"; T1=$(ticks); wait_real 0.5 "resting"; T2=$(ticks); mouse_up; wait_for 0.4 "up"
(( T1 > T0 )) && pass "along the grid: $(( T1 - T0 )) ticks" || fail "along the grid: none ($T0 -> $T1)"
[[ "$T2" == "$T1" ]] && pass "resting on a line: no more" || fail "resting ticks on: $T1 -> $T2"
key semicolon; wait_for 0.5 "grid snap off"; dk_settle
key ctrl+0; wait_for 0.5 "100%"; fingers "PINCH,0.9,0"; T0=$(ticks); fingers "PINCH,-0.5,0"; fingers "PINCH,-0.3,0"; T=$(ticks)
(( T == T0 + 1 )) && pass "a pinch past 100%: one tick" || fail "a pinch past 100%: $T0 -> $T ($(view))"
assert_no_crash
