#!/bin/bash
# =============================================================================
# reselect.sh - QA test: Select > RESELECT (Ctrl+Alt+D, RESEL_run): the last selection that went
#   away comes back whole (added / taken away parts too); again: the one before; after a click
#   outside, a new selection, a paste, all of it subtracted; one undo; the menu row; a new document
#   forgets it
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_FEATHER=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Select > Reselect ==="
eq() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
s() { dk_settle; awk '$1 == "LPSEL" {print ($2 ? $3 " " $4 " " $5 " " $6 " " $7 : "none")}' "$DK_DUMP"; }
k() { key "$1"; wait_for 0.45 "$1"; }
CX=$(( VIEWPORT_W / 2 - 60 )); CY=$(( VIEWPORT_H / 2 - 40 ))
box() { drag $(( CX + $1 )) $(( CY + $2 )) $(( CX + $3 )) $(( CY + $4 )); wait_for 0.45 "box"; }
add() { shift_drag $(( CX + $1 )) $(( CY + $2 )) $(( CX + $3 )) $(( CY + $4 )); wait_for 0.45 "added"; }
take() { alt_drag $(( CX + $1 )) $(( CY + $2 )) $(( CX + $3 )) $(( CY + $4 )); wait_for 0.45 "taken away"; }
k m; k ctrl+alt+d; eq "$(s)" none "nothing to bring back yet"
box 0 0 20 20; add 30 10 50 30; take 5 5 10 10; A=$(s); info "a selection made of three: $A"
k ctrl+d; eq "$(s)" none "deselected"; k ctrl+alt+d; eq "$(s)" "$A" "Reselect: the whole of it"; screenshot "reselect"
k ctrl+z; eq "$(s)" none "one undo"; k ctrl+alt+d; eq "$(s)" "$A" "and again"
click $(( CX + 90 )) $(( CY + 60 )); wait_for 0.45 "a click outside"; eq "$(s)" none "a click outside"; k ctrl+alt+d; eq "$(s)" "$A" "comes back"
box 60 40 80 60; B=$(s); [[ "$B" != "$A" ]] && pass "a new one: $B" || fail "no new selection: $B"
k ctrl+alt+d; eq "$(s)" "$A" "the one before it"; k ctrl+alt+d; eq "$(s)" "$B" "again: swapped back"; k ctrl+alt+d; eq "$(s)" "$A" "and again"
k Escape; eq "$(s)" none "Esc"; k ctrl+alt+d; eq "$(s)" "$A" "after Esc"
k ctrl+a; ALL=$(s); k ctrl+alt+d; eq "$(s)" "$A" "after Select All ($ALL)"
take -20 -20 70 50; eq "$(s)" none "all of it taken away"; k ctrl+alt+d; eq "$(s)" "$A" "as it was before"
# a paste, dragged off: the spot it was copied from is still there
k ctrl+d; box 0 0 20 20; C=$(s); k ctrl+c; k ctrl+v; drag $(( CX + 10 )) $(( CY + 10 )) $(( CX + 40 )) $(( CY + 30 )); wait_for 0.5 "moved"; k ctrl+d; k ctrl+alt+d; M=$(s); k ctrl+alt+d; eq "$(s)" "$C" "after a paste that was dragged off: then the spot it came from (moved: $M)"
k ctrl+d; k ctrl+n; wait_real 0.8 "New"; key Return; wait_real 1.2 "a new document"; screenshot "reselect-new"
k m; k ctrl+alt+d; eq "$(s)" none "a new document has nothing to reselect"
assert_no_crash
