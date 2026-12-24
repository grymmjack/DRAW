#!/bin/bash
# =============================================================================
# layer-duplicate-multi.sh - QA test: Duplicate Layer copies every selected layer
#   (GUI/COMMAND action 707): by its key and from the right-click menu on a selected row; one undo
#   takes all of them away; the copies are selected and keep the order the originals had
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE NUM_LAYERS=10
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== duplicate the selected layers ==="
dk_begin
count() { grep -c '^LAYERN ' "$DK_DUMP"; }
sel() { awk '$1 == "LPANEL" {print $4}' "$DK_DUMP"; }
names() { grep '^LAYERN ' "$DK_DUMP" | cut -d' ' -f4- | tr '\n' ','; }
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2' [$(names)]"; }
key ctrl+shift+n; wait_for 0.5 "new layer"; key ctrl+shift+n; wait_for 0.5 "new layer"; key ctrl+shift+n; wait_for 0.5 "new layer"
dk_park; dk_settle; dk_p layers; RX=$(( P_X + P_W / 2 )); row() { echo $(( P_Y + 16 + 20 * $1 + 10 )); }
pick() { click $RX $(row 0); wait_for 0.4 "row 1"; ctrl_click $RX $(row 1); wait_for 0.4 "row 2"; ctrl_click $RX $(row 2); wait_for 0.4 "row 3"; dk_park; dk_settle; }
is "$(count)" 4 "four layers"; pick; is "$(sel)" 3 "three picked"
key ctrl+shift+d; wait_for 0.8 "duplicated"; dk_settle; is "$(count)" 7 "Ctrl+Shift+D: three more"; is "$(sel)" 3 "the copies are selected"; screenshot "layer-dup-multi-key"
key ctrl+z; wait_for 0.6 "undo"; dk_settle; is "$(count)" 4 "one undo takes them away"
pick; right_click $RX $(row 1); wait_for 0.5 "menu"; dk_settle; is "$(sel)" 3 "a right-click on a selected row keeps the selection"; screenshot "layer-dup-multi-menu"
MX=$(awk '$1=="LPMENU"{print $4}' "$DK_DUMP"); R=$(awk '$1=="LPMENUR" && $3==707 {print $4 + int($5/2)}' "$DK_DUMP")
click $(( MX + 30 )) $R; wait_for 0.8 "duplicated"; dk_park; dk_settle; is "$(count)" 7 "DUPLICATE in the right-click menu: three more"; is "$(sel)" 3 "the copies are selected"
key ctrl+z; wait_for 0.6 "undo"; dk_settle; is "$(count)" 4 "one undo"
pick; key alt+l; wait_for 0.6 "the Layer menu"; screenshot "layer-dup-multi-bar"; key Escape; key Escape; wait_for 0.3 "closed"
# inside a group: the copies stay in it, in the same order
pick; key ctrl+shift+g; wait_for 0.8 "grouped"; dk_park; dk_settle; is "$(count)" 5 "the three in a group"
GRP=$(awk '$1=="LAYERN" && $4=="Group" {print $2; exit}' "$DK_DUMP"); ing() { awk -v g="$GRP" '$1=="LAYER" && $4==g' "$DK_DUMP" | wc -l; }
order() { awk '$1=="LAYER"{z[$2]=$3} $1=="LAYERN"{n=$0; sub(/^LAYERN [0-9]+ -?[0-9]+ /,"",n); print z[$2] "\t" n}' "$DK_DUMP" | sort -rn | cut -f2 | tr '\n' ','; }
click $RX $(row 1); wait_for 0.4 "child 1"; ctrl_click $RX $(row 2); wait_for 0.4 "child 2"; ctrl_click $RX $(row 3); wait_for 0.4 "child 3"; dk_park; dk_settle; is "$(sel)" 3 "its three layers picked"
key ctrl+shift+d; wait_for 0.8 "duplicated"; dk_settle; is "$(count) $(ing)" "8 6" "three more, all in the group"; is "$(sel)" 3 "the copies are selected"; is "$(order)" "Group 1,Layer 4 copy,Layer 3 copy,Layer 2 copy,Layer 4,Layer 3,Layer 2,Background," "side by side above the topmost, in their order"; screenshot "layer-dup-multi-group"
key ctrl+z; wait_for 0.6 "undo"; dk_settle; is "$(count) $(ing)" "5 3" "one undo"; key ctrl+y; wait_for 0.6 "redo"; dk_settle; is "$(count) $(ing) $(order)" "8 6 Group 1,Layer 4 copy,Layer 3 copy,Layer 2 copy,Layer 4,Layer 3,Layer 2,Background," "one redo"
# 8 of 10 used, three wanted: none is made, and it says so
dk_p layers; RX=$(( P_X + P_W / 2 )); click $RX $(row 1); wait_for 0.4 "one"; ctrl_click $RX $(row 2); wait_for 0.4 "two"; ctrl_click $RX $(row 3); wait_for 0.4 "three"; dk_park; dk_settle; is "$(sel)" 3 "three picked"
key ctrl+shift+d; wait_real 1.0 "the alert"; screenshot "layer-dup-no-room"; key Return; wait_for 0.6 "closed"; dk_settle; is "$(count) $(sel)" "8 3" "no room for all three: none made, the selection stays"
assert_no_crash
