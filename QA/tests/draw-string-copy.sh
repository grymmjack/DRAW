#!/bin/bash
# =============================================================================
# draw-string-copy.sh — QA test: Layer > COPY DRAW STRING AS QB64 (action 2954; PLANS/
# DRAW-STRING.md phase 5; TOOLS/DRAW-STR-RUN DSTRX_copy_qb64 -> TOOLS/DRAW-STR DSTR_qb64$,
# unit tested in QA/unit/draw-str-unit.bas, compiled + pixel-checked by QA/unit/draw-str-qb64.sh)
#   1. "R20 D10 BL5 E3" typed; COPY AS QB64 from the command palette
#   2. the code (DSQB): a comment naming the layer, the start (BM x,y C S4 TA0) as one DRAW,
#      the string as typed in a second; the status bar says so
#   3. the same text is on the X clipboard (xclip, when there is one)
#   4. the current layer a picture layer: nothing copied, the status says why
# Dump: DSQB code, CLAY, FLASH.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING copy as QB64 ==="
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

# -- 1. the string, copied --
ds_cmd "new draw string layer"; st
XY=$(grep '^CLAY ' "$D" | grep -o '(DRAW@[-0-9.]*,[-0-9.]*' | head -1 | sed 's/(DRAW@//')
X0=${XY%,*}; Y0=${XY#*,}; X0=${X0%.*}; Y0=${Y0%.*}
read -r EX EY EW EH <<< "$(dl DSPE)"
click $(( EX + EW - 20 )) $(( EY + EH - 6 )); wait_for 0.3 "focus"
key ctrl+a; wait_for 0.2 "select all"
type_text "R20 D10 BL5 E3"; wait_for 0.8 "typing"; key Escape; wait_for 1.8 "the burst ends"; st
[[ "$(dl DSPT)" == "R20 D10 BL5 E3" ]] && pass "typed 'R20 D10 BL5 E3'" || fail "DSPT '$(dl DSPT)'"
ds_cmd "copy draw string as qb64"; st
CODE=$(dl DSQB)
info "DSQB: $CODE"
# -- 2. the code --
[[ "$CODE" == "' DRAW STRING layer \""*"\" - made with DRAW "*'\n'"' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)"* ]] && pass "a comment names the layer and the screen it wants" || fail "header: '$CODE'"
[[ "$CODE" =~ \\nDRAW\ \"BM$X0,$Y0\ C[0-9]+\ S4\ TA0\"\ \'\ where\ it\ starts ]] && pass "the start as one DRAW (BM$X0,$Y0 C.. S4 TA0)" || fail "start: '$CODE'"
[[ "$CODE" == *'\nDRAW "R20 D10 BL5 E3"\n' ]] && pass "the string as typed in a second DRAW" || fail "string: '$CODE'"
[[ "$(dl FLASH)" == "COPIED AS QB64: 4 LINES FOR A 32-BIT SCREEN" ]] && pass "the status says it was copied (4 lines)" || fail "FLASH '$(dl FLASH)'"
# -- 3. the clipboard --
if command -v xclip >/dev/null 2>&1; then
    CB=$(timeout 3 xclip -o -selection clipboard 2>/dev/null | awk 'BEGIN{ORS="\\n"} {print}')
    if [[ -n "$CB" ]]; then
        [[ "$CB" == "$CODE" ]] && pass "the X clipboard holds the same code" || fail "clipboard '$CB'"
    else
        info "xclip read nothing (no clipboard owner on this display) - not checked"
    fi
fi
# -- 4. a picture layer --
key ctrl+shift+n; wait_for 0.8 "new layer"; st
BEFORE=$CODE
ds_cmd "copy draw string as qb64"; st
[[ "$(dl DSQB)" == "$BEFORE" ]] && pass "a picture layer current: nothing new copied" || fail "DSQB changed: '$(dl DSQB)'"
[[ "$(dl FLASH)" == "COPY AS QB64: THE CURRENT LAYER IS NO DRAW STRING LAYER" ]] && pass "... and the status says why" || fail "FLASH '$(dl FLASH)'"
assert_no_crash
