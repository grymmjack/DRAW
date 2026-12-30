#!/bin/bash
# =============================================================================
# shape-shift-arrows.sh - QA test: Shift + arrow keys while a shape is dragged
#
# Shift keeps a shape's sides even, the arrow keys change its sides, slices or
# dividers. Both together moved the view as well: Shift+arrows pan, when nothing is
# being drawn (2026-12-29).
#
# Dump: VIEW zoom% offX offY tool
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Shift + arrows while a shape is dragged ==="
canvas_focus b; wait_for 0.3 "brush"
dk_begin; dk_scr
view() { dk_settle; awk '$1=="VIEW" {print $3, $4; exit}' "$DK_DUMP"; }
CX=$(( (CAN_LX + CAN_RX) / 2 )); CY=$(( (DOCK_TOP + DOCK_BOT) / 2 ))
to() { local x y; read -r x y <<< "$(_abs "$1" "$2")"; raw_move "$x" "$y"; }
draw_focus
for t in r c s; do
    key $t; wait_for 0.7 "tool $t"
    to $CX $CY; wait_for 0.2 "there"
    V0="$(view)"
    raw_button down 1; wait_for 0.2 "pressed"
    to $(( CX + 30 )) $(( CY + 24 )); wait_for 0.2 "dragged"
    raw_key down shift; wait_for 0.2 "shift"
    raw_key down Left; wait_for 0.3 "left held"; raw_key up Left; wait_for 0.2 "left"
    raw_key down Up; wait_for 0.3 "up held"; raw_key up Up; wait_for 0.2 "up"
    raw_key up shift
    raw_button up 1; wait_for 0.3 "let go"
    V1="$(view)"
    [[ -n "$V0" && "$V0" == "$V1" ]] && pass "$t: the view stays ($V0)" || fail "$t: the view moved ($V0 -> $V1)"
    assert_no_crash
done
V0="$(view)"
raw_key down shift; wait_for 0.2 "shift"; raw_key down Left; wait_for 0.4 "left held"; raw_key up Left; raw_key up shift
V1="$(view)"
[[ "$V0" != "$V1" ]] && pass "nothing drawn: Shift+Left pans ($V0 -> $V1)" || fail "Shift+Left does not pan any more"
assert_no_crash
