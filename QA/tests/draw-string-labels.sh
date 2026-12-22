#!/bin/bash
# =============================================================================
# draw-string-labels.sh — QA test: the DRAW STRING panel's LABELS (button 12, action 2959;
# GUI/DRAW-STR-PANEL DSP_labels_render; PLANS/DRAW-STRING.md extra EX1): each drawing
# command's text on the canvas beside its stroke, for screenshots and tutorials.
#   1. "C15 R40 D30 BU3 L30 R=VARPTR$(N)" typed (N is 0): the LABELS button (DSPB 12) turns
#      them on - 4 labels (R40 D30 L30 R0: the B move draws nothing, the VARPTR$ shows its
#      value), the first R40 near the middle of its stroke; the canvas shows them
#   2. the command palette's DRAW STRING: LABELS turns them off: the canvas as before
# Dump: DSPN on n first-text x y w h, DSPB, DSPT, CANVR, VIEW, CLAY.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING labels ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}

ds_cmd "new draw string layer"; st
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r CX CY CW CH <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
type_text 'C15 R40 D30 BU3 L30 R=VARPTR$(N)'; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == 'C15 R40 D30 BU3 L30 R=VARPTR$(N)' ]] && pass "typed the string" || fail "DSPT '$(dl DSPT)'"
SX=$(( CX + (X0 - 2) * ZM / 100 )); SY=$(( CY + (Y0 - 14) * ZM / 100 )); SW=$(( 44 * ZM / 100 + 60 )); SH=$(( 48 * ZM / 100 + 40 ))
snap_region "$SX" "$SY" "$SW" "$SH" "labels-off"; S_OFF=$SNAP_RESULT

read -r _ _ BX BY BW BH <<< "$(grep '^DSPB 12 ' "$D")"
[[ -n "$BW" ]] && pass "the LABELS button is there (DSPB 12)" || fail "no DSPB 12"
click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "LABELS"; st; st
read -r ON N T LX LY LW LH <<< "$(dl DSPN)"
[[ "$ON" == 1 && "$N" == 4 && "$T" == "R40" ]] && pass "LABELS on: 4 labels (R40 D30 L30 R0 - the B move has none), the first R40" || fail "DSPN '$(dl DSPN)'"
MX=$(( CX + (X0 * 2 + 40) * ZM / 200 )); MY=$(( CY + Y0 * ZM / 100 ))
[[ -n "$LX" ]] && (( LX < MX && LX + LW > MX && (LY + LH < MY + 2 || LY > MY - 2) && LY > MY - 40 && LY < MY + 40 )) \
    && pass "the R40 label sits beside the middle of its stroke ($LX,$LY ${LW}x$LH, the middle $MX,$MY)" || fail "R40 label at $LX,$LY ${LW}x$LH, the middle $MX,$MY"
snap_region "$SX" "$SY" "$SW" "$SH" "labels-on"; S_ON=$SNAP_RESULT
assert_regions_differ "$S_OFF" "$S_ON" "the canvas shows the labels"
screenshot "draw-string-labels"

ds_cmd "draw string: labels"; st; st
[[ "$(dl DSPN)" == "0 0 " || "$(dl DSPN)" == "0 0" ]] && pass "the palette's DRAW STRING: LABELS turns them off" || fail "off: DSPN '$(dl DSPN)'"
snap_region "$SX" "$SY" "$SW" "$SH" "labels-off2"; S_OFF2=$SNAP_RESULT
assert_regions_same "$S_OFF" "$S_OFF2" "the canvas as before"
assert_no_crash
info "=== DRAW STRING labels PASSED ==="
