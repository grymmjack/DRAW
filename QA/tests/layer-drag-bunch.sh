#!/bin/bash
# =============================================================================
# layer-drag-bunch.sh - QA test: several selected layers dragged in the Layers panel
#   (LAYERS_put_bunch): they land as neighbours in the order they had, into a group too, one undo;
#   a click without a drag leaves only that one selected; dropped on + they are duplicated, on the
#   folder grouped, on X deleted
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== a bunch of layers dragged ==="
rd() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; }
ord() { grep '^LAYER ' "$DK_DUMP" | sort -k3,3nr | awk '{printf "%s%s%s", s, $2, ($4 > 0 ? "/" $4 : ""); s = " "}'; }
sel() { awk '$1 == "LPANEL" {print $4}' "$DK_DUMP"; }
is() { rd; O="$(ord)"; [[ "$O" == "$1" ]] && pass "$2: $O" || fail "$2: '$O', wanted '$1'"; }
eq() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
row_of() { ord | tr ' ' '\n' | grep -n "^$1\(/\|$\)" | cut -d: -f1; }
ry() { echo $(( P_Y + 16 + 20 * ($(row_of $1) - 1) + $2 )); }
go() { local a; a=$(ry $1 10); mouse_down $RX $a; hover $RX $(( a + 14 )); sleep 0.12; hover $2 $(( $3 - 2 )); sleep 0.12; hover $2 $3; sleep 0.25; [[ -n "${4:-}" ]] && screenshot "$4"; mouse_up; wait_for 0.7 "dropped"; }
on() { go $1 $RX $(ry $2 $3) "${4:-}"; }
pick() { click $RX $(ry $1 10); wait_for 0.35 "first"; shift; for i; do ctrl_click $RX $(ry $i 10); wait_for 0.35 "and $i"; done; rd; }
for i in 2 3 4 5 6; do key ctrl+shift+n; wait_for 0.4 "layer $i"; done
rd; dk_p layers; RX=$(( P_X + P_W / 2 )); BASE="6 5 4 3 2 1"; is "$BASE" "six layers"
back() { key ctrl+z; wait_for 0.5 "undo"; is "$BASE" "one Ctrl+Z"; }

pick 6 4 2; eq "$(sel)" 3 "three picked, no two of them neighbours"
on 4 1 15 "layer-bunch-drag"; is "5 3 1 6 4 2" "dragged under the last: side by side, in their order"; eq "$(sel)" 3 "still selected"
back; key ctrl+y; wait_for 0.5 "redo"; is "5 3 1 6 4 2" "one Ctrl+Y"; back
pick 5 3 1; on 1 6 4; is "5 3 1 6 4 2" "to the top"; back
pick 6 4 2; on 6 4 4; is "5 6 4 2 3 1" "dropped on one of themselves: gathered there"; back
pick 6 4 2; click $RX $(ry 4 10); wait_for 0.4 "a click"; rd; eq "$(sel)" 1 "a click on one of them, no drag: that one only"

BTN=$(( P_Y + P_H - 11 )); bx() { echo $(( P_X + P_W * (2 * $1 - 1) / 12 )); }   # bottom buttons 1 - 6
pick 6 4 2; go 4 $(bx 5) $BTN "layer-bunch-plus"; rd; eq "$(ord | wc -w) $(sel)" "9 3" "on +: three copies, selected"; O="$(ord)"; eq "$(cut -d' ' -f4- <<< "$O")" "$BASE" "side by side above the topmost"; back
pick 6 4 2; go 4 $(bx 6) $BTN "layer-bunch-folder"; rd; O="$(ord)"; G=$(tr ' ' '\n' <<< "$O" | sed -n 's#.*/##p' | head -1); eq "$O" "$G 6/$G 4/$G 2/$G 5 3 1" "on the folder: a group of the three"
pick 5 3; on 3 4 4; is "$G 6/$G 5/$G 3/$G 4/$G 2/$G 1" "two into the group, where the line was"
key ctrl+z; wait_for 0.5 "undo"; key ctrl+z; wait_for 0.5 "undo"; is "$BASE" "two undos: as it was"
pick 6 4 2; go 4 $(bx 4) $BTN "layer-bunch-x"; is "5 3 1" "on X: the three deleted"; back
assert_no_crash
