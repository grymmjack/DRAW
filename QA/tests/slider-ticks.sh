#!/bin/bash
# =============================================================================
# slider-ticks.sh - sliders: small ticks for their steps, a large one at the default, and the theme says how
# much of each shows: TICKS 0 takes the small ones away, DEFAULT TICK 0 the large one, UNDO brings them back,
# a group has its own word, all of it is saved. Dump: <dump>.smap (QA/style-map-lib.sh).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/style-map-lib.sh"
info "=== Slider ticks ==="
page() { local i; for i in $(seq 1 14); do "scroll_$1" 690 300; done; wait_for 0.6 "the page $1"; }
num() { sm_box "$1" || { fail "the map has no $1"; return 1; }; click $(( BX + BW / 3 )) $(( BY + BH / 2 )); key ctrl+a; type_text "$2"; key Tab; wait_for 0.8 "$1 = $2"; park_mouse; wait_for 0.3 "away"; }
steps() { sm_piece 44 || { fail "no STEPS slider in the map"; return 1; }; snap_region $(( BX + 1 )) $(( BY + 1 )) $(( BW - 2 )) $(( BH - 2 )) "$1"; }

dk_begin; dk_settle; park_mouse
sm_open || return 0
sm_click A_39; sm_is SMAPN "QUESTIONS" "a window's sample"; sm_page CONTROLS; sm_lev 2; park_mouse; wait_for 0.5 "its sample"
screenshot "slider-ticks"
sm_page COLORS; sm_piece 31 && click $(( BX + BW * 6 / 10 )) $(( BY + BH / 2 )); wait_for 0.8 "the knob"
sm_is SMAP "1 39 2 1 31 *" "a click right on the sample's knob picks SLIDER KNOB"
sm_box TAB_1; TOP=$(( BY + BH )); sm_box R1; FOOT=$BY; sm_box C_31 && (( BY >= TOP && BY + BH <= FOOT )) && pass "its row is in view ($TOP <= $BY <= $FOOT)" || fail "its row is at $BY, the column is $TOP to $FOOT"
park_mouse; wait_for 0.3 "away"
page down; steps t0; T0=$SNAP_RESULT
num N_O5 0; sm_changes "SLIDER_TICKS_OPACITY=0" "TICKS 0 for EVERYTHING"
steps t1; T1=$SNAP_RESULT; assert_regions_differ "$T0" "$T1" "the small ticks are gone"
screenshot "slider-ticks-none"
sm_box S_O6 && middle_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.5 "DEFAULT TICK middle-clicked"
sm_changes "SLIDER_TICKS_OPACITY=0" "a middle-click on DEFAULT TICK: as the theme has it, nothing to say"
sm_slide S_O6 0; sm_box S_O6 && { click $(( BX + 2 )) $(( BY + BH / 2 )); wait_for 0.8 "DEFAULT TICK 0"; }
sm_changes "SLIDER_TICKS_OPACITY=0,DEFAULT_TICK_OPACITY=0" "DEFAULT TICK 0"
park_mouse; wait_for 0.4 "away"; steps t2; assert_regions_differ "$T1" "$SNAP_RESULT" "the large one is gone too"
sm_box S_O5 && middle_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.8 "TICKS middle-clicked"
sm_changes "DEFAULT_TICK_OPACITY=0" "a middle-click: the theme's ticks again"
page up; sm_lev 1; page down; num N_O5 40; sm_changes "*ALL_WINDOWS.SLIDER_TICKS_OPACITY=40*" "ALL WINDOWS have their own word"
sm_click OK; sm_is SMAP "0 *" "OK closes it"; wait_for 1.0 "closed"; dk_settle
grep -q '^THEME_COLORS=.*DEFAULT_TICK_OPACITY=0' <(tr -d '\r' < "$QA_CFG") && pass "saved for this theme" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^THEME_COLORS')"
assert_no_crash
info "=== Slider ticks: done ==="
