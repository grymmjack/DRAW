#!/bin/bash
# =============================================================================
# layer-solo-group.sh - QA test: Alt+click an eye shows only that layer, the same
# again brings ALL back - the layers in a group too. They stayed away: the way
# back stored 1 for "visible", and NOT 1 is true (the group counted as hidden).
# A layer in a group shows alone too (its group was hidden with the rest), and Alt+click works
# without moving the pointer in between (Alt's eyedropper took the second click).
# Found filming tutorial 4.07, 2026-12-29.
# Dump: LAYER slot z parent type ... (GUI/DOCK).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
info "=== Layers: solo and back with a group ==="
sg_snap() { park_mouse; wait_for 0.4 "render"; snap_region $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 30 )) 60 60 "$1"; cp "$SNAP_RESULT" "/tmp/draw-qa-solo-$$-$1.png"; }
key b; wait_for 0.3 "Brush"
key bracketright; key bracketright; key bracketright
drag $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 15 )) $(( CANVAS_CY + 15 )); wait_for 0.5 "a stroke"
park_mouse; key ctrl+shift+g; wait_for 0.8 "Group from the layer"
click $(( LP_X + 60 )) $(( LP_Y + 16 + 20 + 10 )); wait_for 0.6 "the group's layer"
park_mouse; key ctrl+shift+n; wait_for 0.8 "a layer more"
sg_snap shown
# rows from the top: find the painted layer's row by its place in the dump
sg_vis() { awk '$1 == "LAYER" { printf "%s ", $7 }' "$DRAW_ROOT/QA/.dock-dump.txt"; }
info "layers: $(grep '^LAYER' "$DRAW_ROOT/QA/.dock-dump.txt" | tr '\n' ';')"
SG_ROW=2; EY=$(( LP_Y + 16 + SG_ROW * 20 + 10 ))
for EX in $(( LP_X + 19 )) $(( LP_X + 22 )) $(( LP_X + 14 )) $(( LP_X + 10 )); do
    V0=$(sg_vis); alt_click "$EX" "$EY"; wait_for 0.6 "solo"; V1=$(sg_vis)
    [[ "$V0" != "$V1" ]] && break
done
info "visible: before '$V0' solo '$V1' (x $EX)"
[[ "$V1" == *"0 "* ]] && pass "Alt+click the eye hides the others" || fail "Alt+click the eye did not solo ('$V1')"
sg_snap solo
assert_regions_same "/tmp/draw-qa-solo-$$-shown.png" "/tmp/draw-qa-solo-$$-solo.png" "alone it still shows: the group it is in stays" 8
hover "$EX" "$EY"; wait_for 0.4 "over the eye"
alt_click "$EX" "$EY"; wait_for 0.6 "back"
[[ "$(sg_vis)" == "$V0" ]] && pass "Alt+click again, the pointer not moved: back" || fail "the second click did nothing: '$(sg_vis)'"
alt_click "$EX" "$EY"; wait_for 0.6 "solo"; [[ "$(sg_vis)" == "$V1" ]] && pass "and a third time: solo" || fail "third click: '$(sg_vis)'"
alt_click "$EX" "$EY"; wait_for 0.6 "back"
[[ "$(sg_vis)" == "$V0" ]] && pass "again: all eyes are open" || fail "again: '$(sg_vis)', not '$V0'"
sg_snap again
assert_regions_same "/tmp/draw-qa-solo-$$-shown.png" "/tmp/draw-qa-solo-$$-again.png" "the picture is back, the group with it" 8
rm "/tmp/draw-qa-solo-$$-solo.png" "/tmp/draw-qa-solo-$$-shown.png" "/tmp/draw-qa-solo-$$-again.png"
assert_no_crash
