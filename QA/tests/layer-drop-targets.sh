#!/bin/bash
# =============================================================================
# layer-drop-targets.sh - QA test: a layer dragged in the Layers panel lands exactly where the panel
# shows it (LAYER_DROP_aim / LAYERS_put): above a group, into it, at its end, below it, a whole
# group moved, a layer out of its group, a closed group; each one undo step (Rick, 2026-12-23:
# "I cannot drag a layer properly above a group or below a group, it slides into the group").
# Dump: LAYER slot z parent type ... (GUI/DOCK).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== where a dragged layer lands ==="
rd() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; }
ord() { grep '^LAYER ' "$DK_DUMP" | sort -k3,3nr | awk '{printf "%s%s%s", s, $2, ($4 > 0 ? "/" $4 : ""); s = " "}'; }   # from the top: slot, /its group
is() { rd; O="$(ord)"; [[ "$O" == "$1" ]] && pass "$2: $O" || fail "$2: '$O', wanted '$1'"; }
row_of() { ord | tr ' ' '\n' | grep -n "^$1\(/\|$\)" | cut -d: -f1; }
ry() { echo $(( LP_Y + 16 + 20 * ($(row_of $1) - 1) + $2 )); }           # y of slot $1's row, $2 px down it (20 px a row)
RX=$(( LP_X + LP_W / 2 ))
dragl() { # slot, onto slot, px down its row
    local a b; a=$(ry $1 10); b=$(ry $2 $3); mouse_down $RX $a; hover $RX $(( (a + b) / 2 )); sleep 0.15; hover $RX $(( b - 1 )); sleep 0.1; hover $RX $b; sleep 0.2
    [[ -n "${4:-}" ]] && screenshot "$4"; mouse_up; wait_for 0.6 "$1 dropped on $2 + $3 px"; }
back() { key ctrl+z; wait_for 0.5 "undo"; is "4 5 3/5 2/5 1" "Ctrl+Z"; }
rd; key ctrl+shift+n; wait_for 0.5 "layer 2"; key ctrl+shift+n; wait_for 0.5 "layer 3"; rd
raw_key down ctrl; sleep 0.1; click $RX $(ry 2 10); sleep 0.1; raw_key up ctrl; wait_for 0.4 "2 + 3"
key ctrl+shift+g; wait_for 0.6 "grouped"; rd
click $RX $(ry 1 10); wait_for 0.3 "layer 1"; key ctrl+shift+n; wait_for 0.5 "one more layer"; rd; info "start: $(ord)"
N=$(ord | tr ' ' '\n' | grep -v / | grep -v '^1$' | sort -n | tail -1); G=$(ord | tr ' ' '\n' | sed -n 's#.*/##p' | head -1)
T="$(ord | tr ' ' '\n' | awk '{print $1}' | paste -sd' ')"
sw() { sed "s#\bN\b#$N#g; s#\bG\b#$G#g" <<< "$1"; }
back() { key ctrl+z; wait_for 0.5 "undo"; is "$BASE" "Ctrl+Z"; }
[[ "$(row_of $N)" == 1 ]] || { dragl $N $G 2; }
BASE="$(sw 'N G 3/G 2/G 1')"; is "$BASE" "a layer, a group of two, a layer"
dragl $N $G 10 "layer-drop-into";  is "$(sw 'G N/G 3/G 2/G 1')" "onto the group's row: into it"; back
dragl $N 2 15 "layer-drop-end";    is "$(sw 'G 3/G 2/G N/G 1')" "the lower half of its last layer: at its end, in it"; back
dragl $N 1 4 "layer-drop-below";   is "$(sw 'G 3/G 2/G N 1')" "the upper half of the layer after it: below the group, not in it"; back
dragl 1 $G 2 "layer-drop-above";   is "$(sw 'N 1 G 3/G 2/G')" "the group's upper edge: above the group, not in it"; back
dragl $G 1 15;                     is "$(sw 'N 1 G 3/G 2/G')" "the group under the last layer, its layers with it"; back
key ctrl+y; wait_for 0.5 "redo";   is "$(sw 'N 1 G 3/G 2/G')" "Ctrl+Y"; back
dragl 3 $N 15;                     is "$(sw 'N 3 G 2/G 1')" "a layer out of the group, above it"; back
dragl 2 3 4;                       is "$(sw 'N G 2/G 3/G 1')" "two layers of the group change places"; back
dragl $G 3 10;                     is "$BASE" "a group onto its own layer: nothing"
dragl $N 1 19;                     is "$(sw 'G 3/G 2/G 1 N')" "under everything"; back
assert_no_crash
