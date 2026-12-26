#!/bin/bash
# =============================================================================
# menu-bar-keys.sh - QA test: the menus of the menu bar (Rick, 2026-12-26: dark, as
# the new windows; more rows in a second menu; a row that is on or off has a box
# with a mark and leaves the menu open; arrows, Enter, Esc and a row's first letter)
#
#  - EDIT > SNAPPING: hovered, its rows show beside it; boxes, and round marks for
#    the angles (one of two); a click on a box changes it and nothing closes
#  - a plain row runs and closes the menus
#  - keys: Down / Up light a row, a letter goes to the next row that starts with it,
#    Right / Enter opens the second menu, Esc and Left go back one step
#  - a greyed row does nothing; LAYER ends with DELETE
#
# Dump: MROW (QA/menu-lib.sh); MROOT; SNAP (ALL SNAPPING ...).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== The menu bar: second menus, boxes, keys ==="
dk_begin
is() { [[ "$2" == "$3" ]] && pass "$1: $3" || fail "$1: '$2', want '$3'"; }

# -- the mouse --
mn_open edit
is "one menu" "$(mn_level)" 0
mn_hover 0 SNAPPING; is "hovering SNAPPING opens its menu" "$(mn_level)" 1
screenshot menu-snapping
mn_row 1 "ALL SNAPPING" && is "ALL SNAPPING has a box" "$R_MARK" 1; A0=$R_ON
mn_row 1 "ANGLE SNAP: 45" && is "the angles have a round mark" "$R_MARK" 2
mn_row 1 "ANGLES" && is "ANGLES is a caption" "$R_KIND" 2
mn_click 1 "ALL SNAPPING"; mn_row 1 "ALL SNAPPING"
[[ -n "$R_X" ]] && pass "a click on a box leaves both menus open" || fail "the menus closed after a click on a box"
[[ -n "$R_ON" && "$R_ON" != "$A0" ]] && pass "... and changes it ($A0 -> $R_ON)" || fail "the box did not change ($A0 -> $R_ON)"
mn_click 1 "ALL SNAPPING"; mn_row 1 "ALL SNAPPING"; is "a second click puts it back" "$R_ON" "$A0"
mn_row 0 UNDO; is "UNDO is greyed" "$R_USE" 0
mn_click 0 UNDO; mn_isopen && pass "a click on a greyed row does nothing" || fail "a click on a greyed row closed the menu"
mn_click 0 "SELECT ALL"; mn_isopen && fail "SELECT ALL left the menu open" || pass "a plain row runs and closes the menu"
key ctrl+d; dk_settle

# -- the keys --
mn_open edit; dk_park; mn_isopen || { fail "the menu closed when the pointer left"; }
key S; dk_settle; is "S: the first row with S" "$(mn_lit)" "0 SELECT ALL"
key S; key S; dk_settle; is "S twice more (STROKE is greyed): on to the next ones" "$(mn_lit)" "0 SCALE -50%"
key Down; dk_settle; L1=$(mn_lit); key Up; dk_settle
[[ "$L1" != "$(mn_lit)" ]] && pass "Down and Up move the lit row" || fail "Down / Up: '$L1' and '$(mn_lit)'"
for i in 1 2 3 4 5 6; do [[ "$(mn_lit)" == "0 SNAPPING" ]] && break; key S; dk_settle; done
is "S goes round to SNAPPING" "$(mn_lit)" "0 SNAPPING"
key Right; dk_settle; is "Right goes into it" "$(mn_lit)" "1 ALL SNAPPING"
key Down; dk_settle; is "Down: past the line" "$(mn_lit)" "1 SNAP TO GRID"
mn_row 1 "SNAP TO GRID"; G0=$R_ON
key Return; dk_settle; mn_row 1 "SNAP TO GRID"
[[ -n "$R_ON" && "$R_ON" != "$G0" ]] && pass "Enter changes the box and the menu stays ($G0 -> $R_ON)" || fail "Enter on a box: '$G0' -> '$R_ON'"
key Return; dk_settle
key Escape; dk_settle; is "Esc closes the second menu only" "$(mn_level) $(mn_lit)" "0 0 SNAPPING"
key Escape; dk_settle; mn_isopen && fail "Esc left the menu open" || pass "Esc again closes the menu"

# -- DELETE last --
mn_open layer
is "LAYER ends with DELETE" "$(awk '$1=="MROW" && $2==0 && $8==0 {s=$14} END {print s}' "$DK_DUMP")" DELETE
key Left; dk_settle; mn_isopen && pass "Left: the menu before it" || fail "Left closed the menu"
key Escape; dk_settle
assert_no_crash
