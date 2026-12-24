#!/bin/bash
# =============================================================================
# move-group-child.sh - QA test: the Move tool on a layer inside a group moves that layer only; the
#   group's own row moves them all; the topmost layer picked after that moves alone again
#   (Rick, 2026-12-23: "moving topmost layer in the stack moves all children of the same parent group")
# Fixture: a 320x200 transparent PNG with a red square, and its duplicate dragged aside, grouped.
# Dump: MSEL current selected ...; LAYERN slot current name
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Move: one layer of a group ==="
MG="$(mktemp -d /tmp/draw-qa-movegrp-XXXXXX)"
magick -size 320x200 xc:none -fill '#c00000' -draw 'rectangle 150,90 169,109' "PNG32:$MG/square.png"
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$MG/square.png"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "square loaded"; assert_no_crash
CX=$CANVAS_CX; CY=$CANVAS_CY; RX=$(( LP_X + LP_W / 2 ))
row_y() { echo $(( LP_Y + 16 + $1 * 20 + 10 )); }
red() { # dx dy: is the 4x4 screen box there red
    snap_region $(( CX + $1 - 2 )) $(( CY + $2 - 2 )) 4 4 "px"
    magick "$SNAP_RESULT" -colorspace HSL -channel G -separate -format '%[fx:minima]' info: 2>/dev/null | awk '{exit !($1 > 0.8)}'; }
at() { # WHAT yes|no dx dy
    if red $3 $4; then [[ $2 == yes ]] && pass "$1" || { fail "$1: red at $3,$4"; screenshot "move-group-fail"; }
    else [[ $2 == no ]] && pass "$1" || { fail "$1: nothing at $3,$4"; screenshot "move-group-fail"; }; fi; }
msel() { dk_park; dk_settle; awk '$1 == "MSEL" {print $3; exit}' "$DK_DUMP"; }
name() { awk '$1 == "LAYERN" && $3 != 0 {print $2; exit}' "$DK_DUMP"; }
dr() { drag $(( CX + $1 )) $(( CY + $2 )) $(( CX + $3 )) $(( CY + $4 )); wait_for 0.6 "dragged"; dk_park; dk_settle; }

key ctrl+shift+d; wait_for 0.6 "duplicated"; key v; wait_for 0.3 "Move"; key grave; wait_for 0.1 "pointer"
dr 0 0 80 0; at "the duplicate, dragged aside" yes 80 0; at "the first square stays" yes 0 0
click $RX $(row_y 0); wait_for 0.3 "the copy"; raw_key down ctrl; sleep 0.1; click $RX $(row_y 1); sleep 0.1; raw_key up ctrl; wait_for 0.3 "both"
key ctrl+shift+g; wait_for 0.8 "grouped"; dk_settle; screenshot "move-group-start"

info "--- the topmost layer ---"
click $RX $(row_y 1); wait_for 0.4 "the topmost layer"; [[ "$(msel)" == 1 ]] && pass "one layer selected" || fail "selected: $(msel)"; L="$(name)"
key v; wait_for 0.4 "Move"; [[ "$(msel)" == 1 ]] && pass "V: still one" || fail "V selected $(msel)"
dr 80 0 80 60; screenshot "move-group-child"
at "it moved" yes 80 60; at "... from where it was" no 80 0; at "the other layer of the group stays" yes 0 0
[[ "$(msel) $(name)" == "1 $L" ]] && pass "it is still the one layer selected" || fail "selected $(msel), current $(name), was $L"
key Return; wait_for 0.4 "done"; key ctrl+z; wait_for 0.6 "undo"; dk_settle; at "Ctrl+Z: back" yes 80 0; at "... and not there" no 80 60

info "--- the group's row, then its topmost layer ---"
click $RX $(row_y 0); wait_for 0.4 "the group"; key v; wait_for 0.4 "Move"
dr 0 0 0 60; at "the group's row: the first moves" yes 0 60; at "... and the other with it" yes 80 60; at "... none left behind" no 0 0
click $RX $(row_y 1); wait_for 0.4 "the topmost layer again"
dr 80 60 80 0; screenshot "move-group-after"; at "the topmost layer alone again" yes 80 0; at "the other stays" yes 0 60
assert_no_crash
rm -rf "${MG:?}"
