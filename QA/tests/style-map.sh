#!/bin/bash
# =============================================================================
# style-map.sh - the STYLE MAP: a click on DRAW's picture picks the part and its color, a color of a
# part leaves the others alone, a group takes its parts along, a part's own color wins over its group's,
# pictures have sliders of their own, UNDO, HOLD: BEFORE, CANCEL puts all back, OK keeps it.
# Dump: <dump>.smap (QA/style-map-lib.sh), .clw (the color window).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/style-map-lib.sh"
info "=== STYLE MAP ==="
c_v() { tr -d '\r' < "$DK_DUMP.clw" 2>/dev/null | sed -n "s/^$1 \{0,1\}//p" | head -1; }
c_until() { local i; for i in $(seq 1 40); do [[ "$(c_v CLW)" == $1* ]] && return 0; sleep 0.1; done; fail "the color window: not $1"; return 1; }
hex() { # SLOT RRGGBB [live]: that row's color window, the color typed, OK
    sm_click "C_$1"; c_until 1 || return 1
    local x y w h; read -r x y w h <<< "$(c_v "CLWB HEX")"
    click $(( x + w / 2 )) $(( y + h / 2 )); key ctrl+a; type_text "$2"; wait_for 0.8 "typed"
    [[ -n "${3:-}" ]] && { sm_part MENU_BAR && snap_region $(( BX + BW * 3 / 4 )) $(( BY + 2 )) 60 2 live; assert_regions_differ "$BAR0" "$SNAP_RESULT" "tried in the color window: DRAW in the map has it already"; }
    key Return; wait_for 0.3 "Enter"; [[ "$(c_v CLW)" == 1* ]] && key Return; c_until 0; wait_for 0.6 "back in the map"
}
pic() { local e=3; sm_part "$1" || { fail "no $1 in the picture"; return; }; (( BH < 14 )) && e=2; snap_region $(( BX + 3 )) $(( BY + e )) $(( BW - 6 )) $(( BH - 2 * e )) "$2"; } # inside the frame

dk_begin; dk_settle; park_mouse
snap_region 300 2 60 8 menu0; M0=$SNAP_RESULT
sm_open || return 0
screenshot "style-map"
sm_is SMAPC "" "a fresh DRAW: nothing is changed"
# ----- a click on the picture -----
sm_part MENU_BAR && click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.6 "MENU BAR"
sm_is SMAPN "MENU BAR" "a click on the menu bar picks it"
sm_is SMAP "1 5 0 0 1 *" "... and its BACKGROUND"
park_mouse; wait_for 0.4 "no name on it"
pic TOOLBOX box0; T0=$SNAP_RESULT; pic STATUS_BAR st0; S0=$SNAP_RESULT
# ----- a part's own color -----
sm_part MENU_BAR && snap_region $(( BX + BW * 3 / 4 )) $(( BY + 2 )) 60 2 bar0; BAR0=$SNAP_RESULT
hex 1 802040 live
sm_changes "MENU_BAR.BACKGROUND=802040" "only the MENU BAR has it"
sm_is "SMAPV BACKGROUND" "#802040 OWN COLOR" "its row says so"
park_mouse; pic TOOLBOX box1; assert_regions_same "$T0" "$SNAP_RESULT" "the toolbox is as it was"
pic STATUS_BAR st1; assert_regions_same "$S0" "$SNAP_RESULT" "the status bar is as it was"
# ----- its group -----
sm_lev 1; sm_is SMAPN "ALL BARS" "ALL BARS"
hex 1 206040
sm_changes "*ALL_BARS.BACKGROUND=206040*" "the group has a color"
park_mouse; pic STATUS_BAR st2; assert_regions_differ "$S0" "$SNAP_RESULT" "the status bar goes along"
sm_lev 0; sm_is "SMAPV BACKGROUND" "#802040 OWN COLOR" "the MENU BAR keeps its own"
sm_click X_1; sm_is "SMAPV BACKGROUND" "#206040 AS ALL BARS" "let go: as its group"
screenshot "style-map-group"
sm_click UNDO; sm_is "SMAPV BACKGROUND" "#802040 OWN COLOR" "UNDO: its own again"
# ----- pictures -----
sm_part TOOLBOX && click $(( BX + BW / 2 )) $(( BY + BH - 4 )); wait_for 0.6 "TOOLBOX"
sm_is SMAPN "TOOLBOX" "the toolbox"
sm_page PICTURES
for q in S_Q1 S_Q2 S_Q3; do sm_box $q && middle_click $(( BX + BW / 4 )) $(( BY + BH / 2 )); wait_for 0.6 "$q middle-clicked"; done
[[ "$(sm_v SMAPC)" != *TOOLBOX* ]] && pass "a middle-click on a slider: 0, not its lowest value" || fail "a middle-click changed it: $(sm_v SMAPC)"
sm_page COLORS; sm_box S_K1 && middle_click $(( BX + BW / 4 )) $(( BY + BH / 2 )); wait_for 0.6 "HUE middle-clicked"
[[ "$(sm_v SMAPC)" != *TOOLBOX* ]] && pass "... the colors' sliders too" || fail "a middle-click changed it: $(sm_v SMAPC)"
sm_page PICTURES; sm_slide S_Q1 5; sm_box S_Q2 || fail "no SATURATION slider"; click $(( BX + BW * 4 / 5 )) $(( BY + BH / 2 )); wait_for 0.8 "SATURATION"
sm_changes "*TOOLBOX.P_HUE=*,TOOLBOX.P_SATURATION=*" "its pictures have a hue and more color"
park_mouse; pic TOOLBOX box2; assert_regions_differ "$T0" "$SNAP_RESULT" "they are turned in the map"
screenshot "style-map-pictures"
# ----- HOLD: BEFORE -----
sm_box BEFORE && { mouse_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 1.2 "held"; pic TOOLBOX box3; B3=$SNAP_RESULT; sm_is SMAPC "" "HOLD: BEFORE: as it was"; mouse_up 1; wait_for 1.0 "let go"; }
sm_changes "*TOOLBOX.P_HUE=*" "let go: the changes are back"
# ----- CANCEL -----
key Escape; sm_is SMAP "0 *" "Esc closes it"; wait_for 0.8 "closed"; dk_settle; park_mouse
snap_region 300 2 60 8 menu1; assert_regions_same "$M0" "$SNAP_RESULT" "CANCEL: DRAW as it was"
# ----- OK -----
sm_open; sm_part MENU_BAR && click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.6 "MENU BAR"
hex 1 802040; sm_click OK; sm_is SMAP "0 *" "OK closes it"; wait_for 1.0 "closed"; dk_settle; park_mouse
snap_region 300 2 60 8 menu2; assert_regions_differ "$M0" "$SNAP_RESULT" "OK: the menu bar has its color"
grep -q '^THEME_COLORS=[A-Z]*:MENU_BAR.BACKGROUND=802040' <(tr -d '\r' < "$QA_CFG") && pass "saved for this theme" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^THEME_COLORS')"
assert_no_crash
info "=== STYLE MAP: done ==="
