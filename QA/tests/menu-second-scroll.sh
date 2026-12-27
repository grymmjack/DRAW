#!/bin/bash
# =============================================================================
# menu-second-scroll.sh - QA test: a second menu taller than there is room for scrolls
#   (GUI/MENUBAR, MENU_FLY scroll): the wheel, the arrow rows at its ends (rest on one, or click
#   it) and the keys reach its last rows, and a click there runs the row under the mouse.
#   DRAW_TEST_MENU_H = 110 stands for the small screen. EFFECTS > SHAPE, the code effects of ASSETS/EFFECTS/SHAPE.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== A second menu taller than its room ==="
export DRAW_TEST_MENU_H=110
draw_launch 15; wait_for 1.5 "launched"; assert_no_crash; dk_begin; dk_settle

last() { awk '$1=="MROW" && $2==1 {l=$0} END {split(l,a," "); print a[5], a[6], a[7]}' "$DK_DUMP"; }
first() { awk '$1=="MROW" && $2==1 {print $6; exit}' "$DK_DUMP"; }
open_it() { mn_open effects; mn_hover 0 "SHAPE"; }

open_it
read -r X Y0 W <<< "$(last)"; TOP=$(first); TOP=$(( TOP - 2 )); BOT=$(( TOP + 110 ))
(( Y0 > BOT )) && pass "its last row is below its end (y $Y0, it ends at $BOT)" || fail "not taller than 110: last row y $Y0, end $BOT"
MX=$(( X + W / 2 ))
screenshot "second-menu-top"

for i in $(seq 1 14); do scroll_down $MX $(( TOP + 55 )); done; wait_for 0.4 "the wheel"; dk_settle
read -r _ Y1 _ <<< "$(last)"
(( Y1 + 11 <= BOT )) && pass "the wheel brings the last row in (y $Y1)" || fail "after the wheel the last row is at $Y1, end $BOT"
(( $(first) < TOP )) && pass "the first rows went out at the top" || fail "the first row is still at $(first)"
mn_isopen && [[ $(mn_level) == 1 ]] && pass "the menus stay open" || fail "the wheel closed a menu"
screenshot "second-menu-end"

click $MX $(( TOP + 6 )); wait_for 0.4 "the upper arrow"; dk_settle
read -r _ Y2 _ <<< "$(last)"
(( Y2 > Y1 )) && pass "a click on the upper arrow scrolls back (y $Y2) and runs nothing" || fail "the upper arrow did nothing (y $Y2)"
for i in $(seq 1 40); do hover $(( MX + i % 2 )) $(( BOT - 5 )); done; wait_for 0.4 "the lower arrow"; dk_settle
read -r _ Y3 _ <<< "$(last)"
(( Y3 < Y2 )) && pass "resting on the lower arrow scrolls on (y $Y3)" || fail "the lower arrow did nothing (y $Y3)"
key Escape Escape Escape; wait_for 0.4 "closed"; dk_settle; dk_park

open_it; key Right; wait_for 0.3 "into it"; dk_settle
[[ "$(mn_lit)" == "1 "* ]] && pass "Right goes into the second menu the pointer opened: $(mn_lit)" || fail "Right: lit $(mn_lit)"
key Up; wait_for 0.3 "round to its end"; dk_settle
Y4=$(awk '$1=="MROW" && $2==1 && $12==-1 {print $6}' "$DK_DUMP"); read -r _ Y5 _ <<< "$(last)"
[[ -n "$Y4" && "$Y4" == "$Y5" ]] && (( Y4 >= TOP && Y4 + 11 <= BOT )) && pass "Up from its first row lights the last, in view: $(mn_lit) (y $Y4)" || fail "lit $(mn_lit) at '$Y4', last at '$Y5', $TOP - $BOT"
screenshot "second-menu-keys"
key Down; wait_for 0.3 "round to its top"; dk_settle
Y6=$(awk '$1=="MROW" && $2==1 && $12==-1 {print $6}' "$DK_DUMP")
[[ -n "$Y6" ]] && (( Y6 >= TOP && Y6 < TOP + 30 )) && pass "Down from the last lights the first, in view: $(mn_lit)" || fail "lit $(mn_lit) at '$Y6'"
key Up; wait_for 0.3 "the last again"; dk_settle
N="$(mn_lit)"; N="${N#1 }"; N="${N%...}"; rm -f "$DK_DUMP.codefx"
mn_click 1 "$N"; for i in $(seq 1 20); do [[ -s "$DK_DUMP.codefx" ]] && break; wait_for 0.3 "its window"; done
grep -q "$N" "$DK_DUMP.codefx" 2>/dev/null && pass "a click on the last row opens $N" || fail "$N did not open: $(head -2 "$DK_DUMP.codefx" 2>/dev/null)"
key Escape; wait_for 0.5 "closed"; assert_no_crash
