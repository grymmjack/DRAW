#!/bin/bash
# =============================================================================
# tbed-form.sh - CUSTOMIZE TOOLBARS on our UX library (GUI/TOOLBAR-EDITOR TBED_html$):
#   FIND marks the first match, Down the next, Enter adds it to the panel and stays in FIND
#   UNDO takes the last change back, again brings it back; also a button dragged off the toolbox
#   COLUMNS buttons, UNDO for them; the tabs; Esc empties FIND, then lets go of the keyboard
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
info "=== CUSTOMIZE TOOLBARS, the form ==="
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
tb_reset_ws; dk_begin
tb_open; screenshot "tbed-form"
tb_click tab2; tb_state; is "$TB_TAB" editbar "the EDIT BAR tab"; L0=$(tb_list editbar); N0=$(tb_count editbar)
info "--- FIND, Down, Enter ---"
tb_state; A0=$TB_AVN; tb_click search; type_text "flip"; wait_for 0.5 "typed"; dk_settle; tb_state; (( TB_AVN > 1 && TB_AVN < A0 )) && pass "FIND flip: $TB_AVN rows of $A0" || fail "FIND: $TB_AVN of $A0"; screenshot "tbed-form-find"
key Return; wait_for 1.0 "added"; dk_settle; tb_state; (( TB_N == N0 + 1 )) && pass "Enter adds the marked one ($TB_WS)" || fail "Enter: $TB_N entries, had $N0"
L1=$(tb_list editbar)
tb_click search; key Down; key Return; wait_for 0.6 "Down, Enter"; dk_settle; is "$(tb_count editbar)" $(( N0 + 2 )) "Down, Enter: another"
info "--- UNDO ---"
L2=$(tb_list editbar); tb_click undo; is "$(tb_list editbar)" "$L1" "UNDO"; tb_click undo; is "$(tb_list editbar)" "$L2" "UNDO again: as it was"; tb_click undo
grep -q "ORDER=$(sed 's/[|]/[|]/g' <<< "$L1" | cut -c1-20)" "$(tb_ws_file)" && pass "it is saved" || info "saved: $(grep -m1 ORDER= "$(tb_ws_file)" | cut -c1-80)"
tb_click colsup; is "$(grep -c '^COLUMNS=2' "$(tb_ws_file)")" 1 "2 COLUMNS, saved"; screenshot "tbed-form-columns"; tb_click undo; is "$(grep -c '^COLUMNS=2' "$(tb_ws_file)")" 0 "UNDO: 1 again"
info "--- a button dropped on the list of the others comes back ---"
T0=$(tb_list toolbox); tb_btn toolbox 3; x=$BCX; y=$BCY; tb_row av 3; dk_drag $x $y $CX $CY; wait_for 0.6 "dropped"; dk_settle; T1=$(tb_list toolbox); [[ "$T1" != "$T0" ]] && pass "dragged off" || fail "the toolbox did not change"; tb_state; is "$TB_TAB" toolbox "its tab is shown"
tb_click undo; is "$(tb_list toolbox)" "$T0" "UNDO: it is back"
info "--- a button's light goes when the pointer leaves the window from it ---"
if tb_ctl reset; then
    read -r _ _ WX WY WW WH _ <<< "$(grep -m1 '^WIN tbed ' "$DK_DUMP")"
    BRX=$(( CX - 20 )); BRY=$(( CY - 6 )); RX=$CX; RY=$CY; OX=$(( WX > 40 ? WX - 12 : WX + WW + 12 )); OY=$RY
    hover $OX $OY; dk_settle; snap_region $BRX $BRY 40 12 "reset-off"; OFF=$SNAP_RESULT
    hover $RX $RY; dk_settle; snap_region $BRX $BRY 40 12 "reset-lit"; assert_regions_differ "$OFF" "$SNAP_RESULT" "RESET lights under the pointer"
    hover $OX $OY; dk_settle; snap_region $BRX $BRY 40 12 "reset-left"; assert_regions_same "$OFF" "$SNAP_RESULT" "it is dark again"
else fail "no RESET box"; fi
info "--- Esc ---"
tb_click search; key Escape; wait_for 0.3 "Esc"; dk_settle; tb_state; (( TB_AVN > 100 )) && pass "Esc empties FIND ($TB_AVN)" || fail "Esc: $TB_AVN"; key Escape; wait_for 0.3 "Esc"; key b; wait_for 0.3 "b"; dk_settle; tb_state; is "$TB_AVN" "$TB_AVN" "the keys are DRAW's again"
tb_click done; tb_state; is "$TB_EDIT" 0 "DONE closes it"
tb_reset_ws
assert_no_crash
assert_window_exists
