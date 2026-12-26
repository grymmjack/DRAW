#!/bin/bash
# =============================================================================
# pixel-analyzer.sh - PIXEL ART ANALYZER (GUI/PIXEL-ANALYZER, PA_): what it finds in a picture
# with a lone pixel and a fat line, a row goes to its place in the picture (zoom, box), the
# kinds by click and by key, SURE, the marks, grey, GO THERE takes the canvas there.
# Dump: <dump>.artw (art-window-lib); ARTWX found listed row top x1 y1 x2 y2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PIXEL_ANALYZER_CONFIDENCE=30
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== PIXEL ART ANALYZER ==="
D="/tmp/draw-qa-pa-$$"; mkdir -p "$D"
magick -size 160x120 xc:'#204060' -fill '#e0a040' -draw 'rectangle 20,20 60,60' -fill '#ffffff' -draw 'point 120,30' -draw 'point 40,40' -fill '#a03030' -draw 'rectangle 90,70 91,100' "PNG32:$D/in.png"
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
pa() { aw_read; read -r _ FOUND LISTED ROW TOP X1 Y1 X2 Y2 <<< "$(grep -m1 '^ARTWX ' <<< "$AW")"; }
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$D/in.png"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "the picture"
rm -f "$AW_DUMPF"; aw_cmd "pixel art analyzer"; aw_wait PIXEL_ART_ANALYZER; pa; screenshot "pixel-analyzer"
(( FOUND > 0 && LISTED > 0 )) && pass "found $FOUND, listed $LISTED: $(aw_v COUNT)" || fail "found $FOUND, listed $LISTED"
is "$ROW $(aw_v PICKED)" "-1 0" "none picked yet"; aw_shot all; A="$SNAP_RESULT"
info "--- a row ---"
key Down; wait_for 0.4 "Down"; pa; is "$ROW $(aw_v PICKED)" "0 1" "Down picks the first"; (( X2 >= X1 && Y2 >= Y1 && X1 >= 0 )) && pass "it is at $X1,$Y1 - $X2,$Y2" || fail "place $X1 $Y1 $X2 $Y2"
[[ -n "$(aw_v WHY)" ]] && pass "it says why: $(aw_v WHY | cut -c1-60)" || fail "no reason"; aw_shot picked; assert_regions_differ "$A" "$SNAP_RESULT" "the picture goes to it"; (( AW_ZOOM > 100 )) && pass "zoom $AW_ZOOM" || fail "zoom $AW_ZOOM"; screenshot "pixel-analyzer-picked"
info "--- the kinds, SURE ---"
L=$LISTED; N3=$(aw_v N3); (( N3 > 0 )) && pass "$N3 times banding" || fail "no banding"
key 3; wait_for 0.4 "key 3"; pa; is "$(aw_v K3) $LISTED" "0 $(( L - N3 ))" "key 3: no banding"; aw_click K3; pa; is "$LISTED" "$L" "a click brings them back"
key 9; wait_for 0.4 "key 9"; pa; is "$LISTED" 0 "9: none"; aw_click RESET; pa; (( LISTED >= L )) && pass "SHOW ALL: $LISTED" || fail "SHOW ALL: $LISTED"
key bracketright; wait_for 0.3 "]"; aw_read; is "$(aw_v SURE)" 35 "] is surer"; aw_type N_SURE 90; pa; (( LISTED <= L )) && pass "90 %: $LISTED" || fail "90 %: $LISTED"; aw_type N_SURE 30
info "--- the marks, grey ---"
aw_shot m; B="$SNAP_RESULT"; key space; wait_for 0.4 "space"; aw_read; is "$(aw_v MARKS)" 0 "space: no marks"; aw_shot n; assert_regions_differ "$B" "$SNAP_RESULT" "they are gone"
C="$SNAP_RESULT"; key g; wait_for 0.4 "g"; aw_read; is "$(aw_v GREY)" -1 "G: grey"; aw_shot g; assert_regions_differ "$C" "$SNAP_RESULT" "the picture is grey"
info "--- GO THERE ---"
aw_read; aw_box LIST; click $(( BX + 60 )) $(( BY + 2 + 11 )); wait_for 0.4 "the first row"; pa; is "$ROW" "$TOP" "a click picks"
snap_region $(( CANVAS_CX - 100 )) $(( CANVAS_CY - 60 )) 20 20 "pa-canvas"; aw_click OK; aw_read; is "$AW_ON $AW_OK" "0 1" "GO THERE closes it"; dk_settle; screenshot "pixel-analyzer-there"
hover $CANVAS_CX $CANVAS_CY; wait_for 0.5 "canvas"
aw_cmd "pixel art analyzer"; aw_wait PIXEL_ART_ANALYZER; key Escape; wait_for 0.4 "Esc"; aw_read; is "$AW_ON" 0 "Esc closes it"
assert_no_crash
assert_window_exists
rm -rf -- "${D:?}"
