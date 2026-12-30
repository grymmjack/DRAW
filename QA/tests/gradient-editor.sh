#!/bin/bash
# =============================================================================
# gradient-editor.sh - GRADIENT EDITOR (GUI/GRADIENT-WINDOW, on GUI/ART-WINDOW; Rick 2026-12-25)
#   1. the drawer's gradient bin > right-click > EDIT GRADIENT: opens on its colors
#   2. a click on the bar adds a color; a mark drags; AT and ALPHA are typed (0 to 100 %)
#   3. FG / BG / OWN, FLIP, SPACE EVENLY, DELETE and the Del key, a shape, a dither + STRENGTH
#   4. RESET is as it opened, CANCEL leaves the bin, OK keeps it
# Dump: <dump>.artw; ARTWX = picked count shape dither strength place%:RRGGBBAA:type ...
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== GRADIENT EDITOR ==="
gx() { sed -n 's/^ARTWX //p' <<< "$AW"; }   # sel count shape dither strength stops...
gn() { gx | cut -d' ' -f2; }
gs() { gx | cut -d' ' -f$(( 5 + $1 )); }    # stop N
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
bar_x() { aw_box STRIP; echo $(( BX + 6 + (BW - 13) * $1 / 100 )); }
ge_open() { # right-click the first bin > EDIT GRADIENT...
    local x y w h; read -r _ x y w h <<< "$(grep -m1 '^DRWB ' "$DK_DUMP")"; right_click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.6 "the bin's menu"; dk_settle
    read -r _ _ x y w h <<< "$(grep -m1 '^POPUP' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 8 )); aw_wait GRADIENT_EDITOR; }

dk_begin
key F2; wait_for 0.5 "the gradient bins"; dk_settle
ge_open || exit 0
G0="$(gx)"; N0=$(gn)
[[ "$N0" -ge 2 ]] && pass "it opens on the bin's colors: $G0" || fail "open: $G0"
screenshot "gradient-editor"
aw_box STRIP; click "$(bar_x 30)" $(( BY + 6 )); wait_for 0.4 "a new color"; aw_read
is "$(gn)" $(( N0 + 1 )) "a click on the bar adds a color"
K=$(gx | cut -d' ' -f1); A=$(aw_v AT)
[[ "$A" -ge 29 && "$A" -le 31 ]] && pass "it is where the click was: $A %, picked ($K)" || fail "place: $A"
aw_box STRIP; drag "$(bar_x 30)" $(( BY + 26 )) "$(bar_x 60)" $(( BY + 26 )); wait_for 0.4 "dragged"; aw_read
A=$(aw_v AT); [[ "$A" -ge 58 && "$A" -le 62 ]] && pass "its mark drags: $A %" || fail "drag: $A ($(gx))"
aw_type N_AT 45; is "$(aw_v AT)" 45 "AT typed"
aw_type N_ALPHA 50; [[ "$(gs "$(aw_v SELN)")" == 45:*80:* || "$(gs "$(aw_v SELN)")" == 45:*7F:* ]] && pass "ALPHA 50 %: $(gs "$(aw_v SELN)")" || fail "alpha: $(gx)"
aw_type N_ALPHA 100
aw_click IS_BG; is "$(gs "$(aw_v SELN)" | cut -d: -f3)" 2 "BG: always the background color"
aw_click IS_OWN; is "$(gs "$(aw_v SELN)" | cut -d: -f3)" 0 "OWN again"
# a color typed at any speed is taken digit for digit (a half-typed one was written back into the box)
BAD=""
for c in b83058 201040 aabbcc 112233 e07010 ffb050; do
  aw_box COL; click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.3 "the hex box"; key ctrl+a; type_text "#$c"; key Tab; wait_for 0.6 "typed"; aw_read
  G="$(gs "$(aw_v SELN)" | cut -d: -f2)"; [[ "${G,,}" == "${c}ff" ]] || BAD="$BAD $c=$G"
done
[[ -z "$BAD" ]] && pass "six colors typed into the hex box" || fail "typed colors:$BAD"
screenshot "gradient-editor-three"
F="$(gs 1 | cut -d: -f2)"; aw_click FLIP; is "$(gs $(( N0 + 1 )) | cut -d: -f2)" "$F" "FLIP: the first color is the last"
aw_click EVEN; [[ $N0 -eq 2 ]] && is "$(gs 2 | cut -d: -f1)" 50 "SPACE EVENLY"
aw_shot "g0"; P0="$SNAP_RESULT"
aw_click SHAPE_5; is "$(gx | cut -d' ' -f3)" 5 "RADIAL"; park_mouse; aw_shot "g1"; assert_regions_differ "$P0" "$SNAP_RESULT" "the picture is radial"
aw_click DITHER; key Down; wait_for 0.2 "the next"; key Return; wait_for 0.5 "picked"; aw_read
[[ "$(aw_v DITHER)" == D0 ]] && pass "DITHER: the first pattern" || fail "dither: $(aw_v DITHER)"
aw_type N_STR 40; is "$(gx | cut -d' ' -f5)" 40 "STRENGTH typed"
screenshot "gradient-editor-dither"
aw_click DELC; is "$(gn)" "$N0" "DELETE takes the picked color away"
aw_click RESET; is "$(gx)" "$G0" "RESET: as it opened"
aw_click SHAPE_2; aw_click CANCEL; wait_for 0.5 "closed"; dk_park
ge_open; is "$(gx)" "$G0" "CANCEL left the bin alone"
aw_box STRIP; click "$(bar_x 70)" $(( BY + 6 )); wait_for 0.4 "a new color"; key Delete; wait_for 0.4 "Del"; aw_read; is "$(gn)" "$N0" "the Del key too"
aw_click SHAPE_8; aw_click OK; wait_for 0.5 "closed"; dk_park
ge_open; is "$(gx | cut -d' ' -f3)" 8 "OK kept it: DIAMOND"
key Escape; wait_for 0.5 "Esc"; aw_read; is "$AW_ON" 0 "Esc closes it"
assert_no_crash
