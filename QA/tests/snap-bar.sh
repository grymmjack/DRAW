#!/bin/bash
# =============================================================================
# snap-bar.sh - QA test: the edit bar's snapping section (TOOLS/SNAP, GUI/BUTTON-LIST)
#   1. the last entries: divider, ALL, divider, grid ... pixels; smart guides snap is not twice there
#   2. a click on each turns its own switch; ALL turns none of them, but nothing is lit then and a
#      line lies under those that are on; ALL again: as before
#   3. ALL off: the grid does not snap (SNAP ANGLES: transform-angle-snap.sh, REACH: snap-objects.sh)
# Dump: SNAP all grid guides smart slices chars objects angles pixels reach; BTN / BTNS (the bars)
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the snapping section ==="
sn() { grep -m1 '^SNAP ' "$VX_DUMP" | cut -d' ' -f2-10; }
lit() { awk '$1 == "BTNS" && $2 == "editbar" && ($4 == 903 || $4 == 911 || $4 == 2054 || $4 == 3514 || $4 == 3749 || $4 == 3750 || ($4 >= 4000 && $4 < 4010)) {printf "%d", -$5}' "$VX_DUMP"; }
place() { awk -v id="$1" '$1 == "BTN" && $2 == "editbar" && $5 == id {print $7 + int($9 / 2), $8 + int($10 / 2), $9; exit}' "$VX_DUMP"; }
press() { # ID: its button (scrolled to)
    local i; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do read -r BX BY BW <<< "$(place $1)"; if (( ${BW:-0} > 0 )); then break; fi
        scroll_${DIR:-up} $BARX 200; vx_settle; (( i % 6 == 0 )) && { if [[ "${DIR:-up}" == up ]]; then DIR=down; else DIR=up; fi; }; done # (up shows the later ones; the bar may stand past it)
    (( ${BW:-0} > 0 )) || { fail "button $1 is not on the bar"; screenshot "snap-bar-fail"; return 0; }
    click $BX $BY; wait_for 0.5 "button $1"; vx_settle; }
vx_settle
BARX=$(awk '$1 == "BTN" && $2 == "editbar" && $9 > 0 {print $7 + 5; exit}' "$VX_DUMP"); BARX=${BARX:-130}
vx_settle
L="$(awk '$1 == "BTN" && $2 == "editbar" {printf "%s ", $5}' "$VX_DUMP")"
[[ "$L" == *" 0 4000 0 903 3749 911 3750 2054 4001 4002 3514 " ]] && pass "the section, last on the bar" || fail "the bar: $L"
w "$(grep -o ' 911 ' <<< "$L" | wc -l)" 1 "smart guides snap once"
w "$(sn)" "1 0 1 0 0 0 0 0 1" "as it comes: guides and pixels"

info "--- the buttons ---"
press 903; press 911; press 3750; press 2054; press 4001; press 4002; press 3749; press 3514; screenshot "snap-bar"
w "$(sn)" "1 1 0 1 1 1 1 1 0" "each turned"; w "$(lit)" "110111110" "lit as they are"
press 4000; w "$(sn)" "0 1 0 1 1 1 1 1 0" "ALL off: they keep their switches"; w "$(lit)" "000000000" "none is lit"; screenshot "snap-bar-all-off"
press 4000; w "$(lit)" "110111110" "ALL on: as before"
for i in 911 3750 2054 4001 4002 3749 3514; do press $i; done; w "$(sn)" "1 1 1 0 0 0 0 0 1" "back, the grid on"

info "--- what they do ---"
sl() { grep '^SLICEB 1 ' "$VX_DUMP" | cut -d' ' -f3-6; }
do_() { vx_cmd "$1"; vx_settle; }
take() { k m; m 13 13 61 45; do_ "Slice from Selection"; A="$(sl)"; do_ "Delete All Slices"; k ctrl+d; }
key ctrl+0; wait_for 0.6 "fit"; vx_settle
take; G="$A"; press 4000; take; O="$A"; press 4000; [[ -n "$G" && "$G" != "$O" ]] && pass "the grid: $G, ALL off: $O" || fail "the grid: '$G', ALL off: '$O'"
press 903
assert_no_crash
vx_done
