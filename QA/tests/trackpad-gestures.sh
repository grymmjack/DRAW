#!/bin/bash
# =============================================================================
# trackpad-gestures.sh - QA test: two fingers on a trackpad move the canvas, a pinch zooms at the
# pointer; over a panel, in a window and with a key held they are a wheel (INPUT/TRACKPAD, issue
# #172). The Mac's own part (native/mac_trackpad.h) is played by a file: QA_TRACKPAD.
# Dump: VIEW <zoom %> ..., CVORG <canvas x y on the screen>
# QA-OPTIONS: DEFAULT_BRUSH_SIZE=15 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt QA_TRACKPAD=QA/.trackpad.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Trackpad: two fingers, a pinch ==="
dk_begin
FEED="$DRAW_ROOT/QA/.trackpad.txt"
fingers() { printf '%s\n' "$@" > "$FEED.new"; mv "$FEED.new" "$FEED"; local n=0; while [[ -f "$FEED" && $n -lt 40 ]]; do sleep 0.1; n=$((n + 1)); done; wait_real 0.5 "gesture"; dk_settle; }
zoom() { awk '$1 == "VIEW" { print $2; exit }' "$DK_DUMP" | tr -d '\r'; }
org() { read -r _ OX OY _ <<< "$(grep '^CVORG ' "$DK_DUMP" | tr -d '\r')"; }
CX=$(( VIEWPORT_W / 2 )); CY=$(( VIEWPORT_H / 2 ))

hover "$CX" "$CY"; wait_for 0.5 "over the canvas"; dk_settle
org; X0=$OX; Y0=$OY; Z0=$(zoom)
fingers "PAN,$(( 30 * DISPLAY_SCALE )),$(( 20 * DISPLAY_SCALE ))"
org; (( OX == X0 + 30 && OY == Y0 + 20 )) && pass "two fingers: the canvas went 30 right, 20 down" || fail "two fingers: $X0,$Y0 -> $OX,$OY"
[[ "$(zoom)" == "$Z0" ]] && pass "and the zoom stayed ($Z0%)" || fail "zoom $Z0 -> $(zoom)"
fingers "PAN,$(( -30 * DISPLAY_SCALE )),$(( -20 * DISPLAY_SCALE ))"
org; (( OX == X0 && OY == Y0 )) && pass "and back" || fail "back: $OX,$OY, not $X0,$Y0"
fingers "PAN,1,1"; fingers "PAN,1,1"; fingers "PAN,1,1"; fingers "PAN,1,1"
org; (( OX == X0 + 4 / DISPLAY_SCALE && OY == Y0 + 4 / DISPLAY_SCALE )) && pass "slow fingers add up ($OX,$OY)" || fail "slow fingers: $X0,$Y0 -> $OX,$OY"

fingers "PINCH,0.02,0"
[[ "$(zoom)" == "$Z0" ]] && pass "a tiny pinch does nothing yet" || fail "a tiny pinch: $(zoom)%"
fingers "PINCH,0.9,0"; Z1=$(zoom)
(( ${Z1%.*} > ${Z0%.*} )) && pass "a pinch outwards zooms in ($Z0 -> $Z1%)" || fail "pinch outwards: $Z0 -> $Z1"
screenshot "trackpad-pinch"
fingers "PINCH,-0.45,0"; fingers "PINCH,-0.3,0"; Z2=$(zoom)
(( ${Z2%.*} < ${Z1%.*} )) && pass "a pinch inwards zooms out ($Z1 -> $Z2%)" || fail "pinch inwards: $Z1 -> $Z2"

org; X0=$OX; Y0=$OY; Z0=$(zoom)
driver_input_key_hold down shift; sleep 0.3; fingers "PAN,0,$(( 16 * 2 ))"; driver_input_key_hold up shift; dk_settle
org; (( OY > Y0 )) && [[ "$(zoom)" == "$Z0" ]] && pass "with Shift held: the wheel's own (the canvas went down $(( OY - Y0 )))" || fail "Shift: $Y0 -> $OY, zoom $(zoom)"
org; X0=$OX; Y0=$OY
dk_visible layers; hover $(( S_X + S_W / 2 )) $(( S_Y + S_H / 2 )); wait_for 0.5 "over the Layers"; dk_settle
fingers "PAN,40,60"
org; (( OX == X0 && OY == Y0 )) && [[ "$(zoom)" == "$Z0" ]] && pass "over the Layers the canvas stays" || fail "over the Layers: $X0,$Y0 -> $OX,$OY"
# a glide (the fingers are up) belongs to what they began on, wherever the pointer goes
hover "$CX" "$CY"; wait_for 0.5 "back over the canvas"; dk_settle
org; X0=$OX; Y0=$OY
fingers "GLIDE,0,$(( 20 * DISPLAY_SCALE ))"
org; (( OX == X0 && OY == Y0 )) && [[ "$(zoom)" == "$Z0" ]] && pass "a flick over the Layers does not glide on over the canvas" || fail "the Layers' glide moved the canvas: $X0,$Y0 -> $OX,$OY"
fingers "PAN,0,$(( 10 * DISPLAY_SCALE ))"; fingers "GLIDE,0,$(( 20 * DISPLAY_SCALE ))"
org; (( OY == Y0 + 30 )) && pass "a flick on the canvas glides on" || fail "the canvas' glide: $Y0 -> $OY, not $(( Y0 + 30 ))"
org; X0=$OX; Y0=$OY
driver_input_key_hold down ctrl; sleep 0.3; fingers "GLIDE,0,$(( 20 * DISPLAY_SCALE ))"; driver_input_key_hold up ctrl; dk_settle
org; (( OY == Y0 )) && [[ "$(zoom)" == "$Z0" ]] && pass "a glide is nothing to a key held meanwhile" || fail "Ctrl in a glide: $Y0 -> $OY, zoom $(zoom)"

# over every panel: two fingers never reach the canvas (nothing there to scroll, a gap between buttons)
MOVED=""; N=0
for p in $(awk '$1 == "P" && $3 != 0 && $4 != 0 { print $2 ":" $5 ":" $6 ":" $7 ":" $8 }' "$DK_DUMP" | tr -d '\r'); do
    IFS=: read -r NAME PX PY PW PH <<< "$p"; (( PW > 8 && PH > 8 )) || continue
    for f in 3 5 8; do
        hover $(( PX + PW * f / 10 )) $(( PY + PH * f / 10 )); wait_for 0.3 "over $NAME"; dk_settle
        org; X0=$OX; Y0=$OY; Z0=$(zoom); fingers "PAN,20,60"; org; N=$(( N + 1 ))
        (( OX == X0 && OY == Y0 )) && [[ "$(zoom)" == "$Z0" ]] || MOVED+=" $NAME@$f"
    done
done
[[ -z "$MOVED" && $N -gt 6 ]] && pass "over the panels the canvas stays ($N places)" || fail "the canvas moved ($N places):$MOVED"

# a tap while the fingers are lifted from a pinch is no dab of paint
org; CX=$(( OX + 60 )); CY=$(( OY + 50 )) # (the canvas was moved above)
hover "$CX" "$CY"; wait_for 0.5 "over the canvas"; dk_settle
snap_region $(( CX - 20 )) $(( CY - 20 )) 40 40 "trk-before"; TB="$SNAP_RESULT"
printf 'PINCH,0.01,0\n' > "$FEED.new"; mv "$FEED.new" "$FEED"; for i in $(seq 40); do [[ -f "$FEED" ]] || break; sleep 0.02; done
driver_input_button down 1; sleep 0.1; driver_input_button up 1; wait_real 0.6 "the tap"; dk_settle
snap_region $(( CX - 20 )) $(( CY - 20 )) 40 40 "trk-after"; TA="$SNAP_RESULT"
assert_regions_same "$TB" "$TA" "a tap at the end of a pinch draws nothing"
click "$CX" "$CY"; wait_real 0.6 "a click"; hover $(( CX + 60 )) "$CY"; hover "$CX" "$CY"; dk_settle
snap_region $(( CX - 20 )) $(( CY - 20 )) 40 40 "trk-click"; TC="$SNAP_RESULT"
assert_regions_differ "$TA" "$TC" "a click later does"
assert_no_crash
