#!/bin/bash
# =============================================================================
# igs-ask.sh - QA test: what an IGS file asks of its caller (the IGS panel's ASK tab, TOOLS/IGS-DRAW), and the PEN tab's pattern
#   1. WAIT FOR: a key, a line, a click, with and without telling the BBS
#   2. a click zone from the selection, its text, ENTER after it; the numbers go up
#   3. zones are shown while the tab is open; the Move tool picks, drags and removes one; END ALL
#   4. PLAY waits for the click and the zone answers
#   5. the PEN tab shows the pattern picked
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1 MODEM_COMPRESSION=FALSE MODEM_BAUD=0
# QA-LAUNCH: self
# =============================================================================
T=igs-ask
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== keys, clicks and zones ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:\r\n'
b TAB4; screenshot "igs-ask-tab"

info "--- 1. wait for ---"
b ASK_KEY; is "$(last)" "<>0,0,0:" "a key"; b ASK_LINE; is "$(last)" "<>1,1,1:" "a line, shown as it is typed"; b ASK_CLICK; is "$(last)" "<>0,3,0:" "a click"
b Q_TELL; b ASK_KEY; is "$(last)" "<>0,0,3:" "a key the BBS does not hear of"; b Q_TELL
t ctrl+z; t ctrl+z; t ctrl+z; t ctrl+z; is "$(last)" "C>2,2:Z>20,20,79,59:" "all undone"

info "--- 2. zones ---"
b ADD_ZONE; is "$(e 14)" 0 "nothing selected: no zone"
t m; d 20 20 79 59; b ADD_ZONE; is "$(e 14)" 0 "nothing to send: no zone"
says() { local X Y W H; lp_see Z_SENDS; click $((X + W / 3)) $((Y + H / 2)); wait_for 0.4 "field"; key ctrl+a; type_text "$1"; wait_for 0.4 "typed"; key Tab; wait_for 0.5 "left"; vx_settle; }
says "A"; b ADD_ZONE; is "$(last)" "X>4,0,20,20,[78]*,[56]*,1,A:" "zone 0 sends A"; is "$(e 14)" 1 "it is there"
t m; d 120 60 200 90; says "go"; b Z_ENTER; b ADD_ZONE; is "$(last)" "X>4,1,120,[56]?,[12]*,[89]*,3,go*:" "zone 1 sends go and ENTER"; is "$(e 14)" 2 "two"; screenshot "igs-ask-zones"

info "--- 3. picked ---"
t v; cl 30 40; is "$(e 13) $(e 8)" "-1 20" "the zone, not the box under it"; is "$(v PICKED)" 2 "the panel: $(v THING)"; screenshot "igs-ask-picked"
d 150 70 170 80; is "$(src)" "*X>4,1,140,[67]?,*" "dragged"; is "$(e 13) $(e 8)" "-1 140" "and still picked"
t Delete; is "$(e 14)" 1 "Del: one left"; t ctrl+z; is "$(e 14)" 2 "undone"
b TAB1; cl 30 40; is "$(e 13) $(e 8)" "0 20" "another tab: what is drawn there is picked"; t Escape; b TAB4

info "--- 4. played ---"
b ASK_CLICK; b TAB1; b PLAY; for i in 1 2 3 4 5 6 7 8; do vx_settle; [[ "$(g 10)" == 3 ]] && break; wait_real 0.5 "not yet"; done; is "$(g 7) $(g 10)" "1 3" "PLAY waits for a click"
cl 250 150; is "$(g 10)" 3 "beside the zones"; cl 30 40; wait_real 0.6 "the end"; vx_settle; is "$(g 7)" 0 "in one: it goes on"
b TAB4; b NO_ZONES; is "$(last)" "*X>4,9999:" "END ALL"; is "$(e 14)" 0 "none is left"

info "--- 5. the pattern ---"
b TAB2; lp_see FILL; snap_region $X $((Y + H + 2)) 80 30 "solid"; A="$SNAP_RESULT"
click $((X + W / 2)) $((Y + H / 2)); wait_for 0.4 "list"; click $((X + W / 4)) $((Y + H * 6)); wait_for 0.6 "picked"; vx_settle; [[ "$(v FILL)" != 101 ]] && pass "another pattern: $(v FILL)" || fail "the pattern did not change"
lp_see FILL; snap_region $X $((Y + H + 2)) 80 30 "pattern"; assert_regions_differ "$A" "$SNAP_RESULT" "its picture is another one"; screenshot "igs-ask-pattern"
assert_no_crash
vx_done
