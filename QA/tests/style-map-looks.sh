#!/bin/bash
# =============================================================================
# style-map-looks.sh - the STYLE MAP: SAMPLE (what is not on the screen: windows, menus), an OK button's
# color picked by a click on it, the pipette, a part in the LOOK of another theme, MY LOOKS, COPY / PASTE
# LOOK, another theme for all, RESET ALL, and the button in SETTINGS > APPEARANCE.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/style-map-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== STYLE MAP: samples and looks ==="
P_QUESTIONS=39; P_EDITBAR=8; P_TOOLBOX=1
dk_begin; dk_settle
# ----- from SETTINGS > APPEARANCE -----
su_init APPEARANCE 6; su_open
su_show STYLE_MAP && click $(( BX + BW / 2 )) $(( BY + BH / 2 )); sm_is SMAP "1 *" "SETTINGS > APPEARANCE: STYLE MAP opens it"
wait_for 0.8 "the map"
# ----- a window's sample -----
sm_click A_$P_QUESTIONS; sm_is SMAPN "QUESTIONS" "QUESTIONS, a window that is not open"
sm_is SMAP "1 $P_QUESTIONS 0 1 *" "it is shown as a sample"
wait_for 0.8 "the sample"; screenshot "style-map-sample"
sm_piece 21 && sm_mid "the sample's OK"; sm_is SMAP "1 $P_QUESTIONS 0 1 21 *" "a click on its OK button picks OK BUTTON"
sm_box C_21 && pass "the CONTROLS page has its row" || fail "no row C_21"
# ----- the pipette: the color of the CANCEL button on the sample -----
sm_piece 25 && { X=$(( BX + 3 )); Y=$(( BY + BH / 2 )); }
sm_click P_21; sm_is SMAP "1 $P_QUESTIONS 0 1 21 21 *" "the pipette is out"
click $X $Y; wait_for 0.6 "picked"
sm_changes "QUESTIONS.OK_BUTTON=??????" "OK BUTTON has the color that was clicked"
OKC="$(sm_v SMAPC)"
sm_click UNDO; sm_is SMAPC "" "UNDO"
# ----- LOOK of another theme -----
sm_click A_$P_EDITBAR; sm_page LOOKS; wait_for 0.4 "LOOKS"; screenshot "style-map-looks"
sm_click L_3; sm_changes "EDIT_BAR.LOOK=*" "the EDIT BAR in another theme's look"
sm_box LNAME && sm_mid "the name"; type_text "mine"; wait_for 0.5 "typed"; sm_click LSAVE
sm_is SMAPL "MINE:LOOK=*" "kept as MY LOOK"
sm_click LCOPY; sm_click A_$P_TOOLBOX; sm_click LPASTE; sm_changes "*TOOLBOX.LOOK=*" "PASTE LOOK: the TOOLBOX has it"
sm_click L_0; sm_changes "EDIT_BAR.LOOK=*" "THE THEME'S OWN: let go"
sm_click M_1; sm_changes "*TOOLBOX.LOOK=*" "MY LOOKS: on again"
# ----- all of DRAW in another theme -----
T="$(sm_v SMAPT)"; sm_lev 2; wait_for 0.4 "THE THEME";
# ----- the sample of EVERYTHING has the pictures as they will be -----
sm_click VIEW_1; sm_page PICTURES; park_mouse; wait_for 0.5 "the sample"; sm_piece 1 && snap_region $BX $BY $BW $BH pics0; P0=$SNAP_RESULT
sm_slide S_Q2 60; park_mouse; wait_for 0.8 "away"; sm_piece 1 && snap_region $BX $BY $BW $BH pics1
assert_regions_differ "$P0" "$SNAP_RESULT" "EVERYTHING: its sample shows the pictures with more color"
sm_click R1; sm_page LOOKS; wait_for 0.4 "LOOKS"
look6() { sm_box L_6 && snap_region $BX $BY $BW $BH "$1"; }
park_mouse; wait_for 0.4 "no hint"; look6 look0; L0=$SNAP_RESULT
sm_click L_9; sm_is SMAPT "PAPER" "a light theme"; park_mouse; wait_for 0.4 "no hint"; look6 look1
assert_regions_same "$L0" "$SNAP_RESULT" "the names of the looks can be read as before"
sm_click UNDO; sm_is SMAPT "$T" "UNDO: the first theme"
sm_click L_4; wait_for 1.0 "the theme"
[[ "$(sm_v SMAPT)" != "$T" ]] && pass "another theme ($(sm_v SMAPT))" || fail "the theme is still $T"
sm_is SMAPC "" "it has no changes yet"
sm_click UNDO; sm_is SMAPT "$T" "UNDO: the first theme"
sm_click RA; sm_is SMAPC "" "RESET ALL"; sm_click UNDO
sm_click OK; sm_is SMAP "0 *" "OK"; wait_for 1.0 "back in SETTINGS"
key Escape; wait_for 1.0 "SETTINGS closed"
grep -q '^THEME_LOOKS=MINE:LOOK=' <(tr -d '\r' < "$QA_CFG") && pass "MY LOOKS are saved" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^THEME_LOOKS')"
grep -q '^THEME_COLORS=.*TOOLBOX.LOOK=' <(tr -d '\r' < "$QA_CFG") && pass "SETTINGS' CANCEL keeps what the map kept" || fail "$(tr -d '\r' < "$QA_CFG" | grep '^THEME_COLORS')"
assert_no_crash
info "=== STYLE MAP: samples and looks: done ==="
