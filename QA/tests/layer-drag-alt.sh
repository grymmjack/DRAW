#!/bin/bash
# =============================================================================
# layer-drag-alt.sh - QA test: Alt held while layers are dragged in the Layers panel: copies land at
#   the drop line (LAYERS_duplicate_to), the layers stay; the line is yellow with a + and the count;
#   one undo; one layer or several, in a group too; Alt let go before the drop: a move
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Alt + drag: duplicate at the drop line ==="
rd() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; }
ord() { grep '^LAYER ' "$DK_DUMP" | sort -k3,3nr | awk '{printf "%s%s%s", s, $2, ($4 > 0 ? "/" $4 : ""); s = " "}'; }
sel() { awk '$1 == "LAYER" && $9 {printf "%s%s", s, $2; s = " "}' "$DK_DUMP"; }
fg() { awk '$1 == "STCHIP" {print substr($5, length($5) - 5); exit}' "$DK_DUMP"; } # FG RRGGBB
is() { rd; O="$(ord)"; [[ "$O" == "$1" ]] && pass "$2: $O" || fail "$2: '$O', wanted '$1'"; }
eq() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
row_of() { ord | tr ' ' '\n' | grep -n "^$1\(/\|$\)" | cut -d: -f1; }
ry() { echo $(( P_Y + 16 + 20 * ($(row_of $1) - 1) + $2 )); }
alt() { raw_key "$1" alt; sleep 0.15; }
yellow() { magick "$1" -fill black +opaque '#ffff80' -fill white -opaque '#ffff80' -format '%[fx:int(w*h*mean+.5)]' info:; }
# go LAYER ROW-LAYER PX-DOWN-IT [keep]: Alt goes down after the drag has begun (keep: let go of it first)
go() { local a b; a=$(ry $1 10); b=$(ry $2 $3); mouse_down $RX $a; hover $RX $(( a + 14 )); sleep 0.12; hover $RX $(( b - 2 )); sleep 0.12; hover $RX $b; sleep 0.2
    alt down; wait_for 0.4 "Alt held, nothing moved"; snap_region $P_X $(( b - 14 )) $P_W 28 "alt-line"; Y1=$(yellow "$SNAP_RESULT"); [[ -n "${5:-}" ]] && screenshot "$5"
    [[ "${4:-}" == keep ]] && { alt up; wait_for 0.4 "Alt let go"; snap_region $P_X $(( b - 14 )) $P_W 28 "plain-line"; Y2=$(yellow "$SNAP_RESULT"); }
    mouse_up; sleep 0.15; alt up; wait_for 0.7 "dropped"; }
pick() { click $RX $(ry $1 10); wait_for 0.35 "first"; shift; for i; do ctrl_click $RX $(ry $i 10); wait_for 0.35 "and $i"; done; rd; }
back() { key ctrl+z; wait_for 0.5 "undo"; is "$1" "one Ctrl+Z"; }
for i in 2 3 4 5; do key ctrl+shift+n; wait_for 0.4 "layer $i"; done
rd; dk_p layers; RX=$(( P_X + P_W / 2 )); BASE="5 4 3 2 1"; is "$BASE" "five layers"

pick 5 3; go 3 1 15 "" "layer-alt-line"; rd; O=$(ord); eq "${O% * *}" "$BASE" "two copied to the bottom, the originals where they were"
(( Y1 > 100 )) && pass "the line is yellow ($Y1 px)" || fail "yellow px on the line: $Y1"
eq "$(sel)" "6 7" "the two copies are selected"; eq "${O#$BASE }" "6 7" "side by side, in their order"; back "$BASE"
key ctrl+y; wait_for 0.5 "redo"; is "$BASE 6 7" "one Ctrl+Y"; back "$BASE"
pick 5 3; go 3 1 15 keep; is "4 2 1 5 3" "Alt let go before the drop: a move"; (( Y2 == 0 )) && pass "the line is blue again" || fail "yellow px without Alt: $Y2"; back "$BASE"
pick 2; go 2 5 4; is "6 5 4 3 2 1" "one layer: a copy at the top"; back "$BASE"
pick 2; go 2 2 4; is "5 4 3 6 2 1" "dropped on itself: a copy right above"; back "$BASE"
# Alt pressed first: a drag copies all the same; a click still takes the colour and leaves the layers alone
pick 5 3; a=$(ry 3 10); b=$(ry 1 15); alt down; mouse_down $RX $a; sleep 0.1; hover $RX $(( a + 14 )); sleep 0.12; hover $RX $(( b - 2 )); sleep 0.12; hover $RX $b; wait_for 0.4 "dragged"; screenshot "layer-alt-first"
mouse_up; sleep 0.15; alt up; wait_for 0.7 "dropped"; is "$BASE 6 7" "Alt held before the press"; back "$BASE"
pick 5 3; W="$(sel)"; hover $RX $(ry 4 17); FG=$(fg); alt_click $RX $(ry 4 17); wait_for 0.5 "Alt + click"; rd; eq "$(sel)" "$W" "Alt + click: the same layers selected"; [[ "$(fg)" != "$FG" ]] && pass "and the colour taken: $(fg)" || fail "no colour taken: $FG"
pick 4 3; key ctrl+shift+g; wait_for 0.6 "grouped"; rd; G="$(ord)"; eq "$(tr " " "\n" <<< "$G" | grep -c /)" 2 "a group of two"
pick 5 1; go 5 3 15; rd; eq "$(ord | tr ' ' '\n' | grep -c '/')" 4 "two copies into the group"; O=$(ord); eq "$(awk '{print $1, $2, $3}' <<< "$O")" "$(awk '{print $1, $2, $3}' <<< "$G")" "under the row they were dropped on"; back "$G"
assert_no_crash
