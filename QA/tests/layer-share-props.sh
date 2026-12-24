#!/bin/bash
# =============================================================================
# layer-share-props.sh - QA test: one change for every selected layer (LAYERS_shares%): the eye, the
#   lock, the blend mode, the opacity - equal ones take the value, different ones keep their
#   distance (also past 0 / 100 while the slider is held); a layer that is not selected: only itself
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE LAYER_PANEL_BAR=TOP
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== one change, every selected layer ==="
eq() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1', wanted '$2'"; }
col() { awk -v c=$1 '$1 == "LAYER" {printf "%s%s", s, ($c < 0 ? -$c : $c); s = " "}' "$DK_DUMP"; }   # 7 visible, 8 opacity (layers 1 2 3 4)
prop() { awk -v c=$1 '$1 == "LAYERP" {printf "%s%s", s, ($c < 0 ? -$c : $c); s = " "}' "$DK_DUMP"; } # 3 locked, 4 blend
rd() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; }
ry() { echo $(( P_Y + G_TOP + G_ROW * (4 - $1) + $2 )); }                           # layer 4 is the top row
pick() { click $(( P_X + P_W / 2 )) $(ry $1 10); wait_for 0.4 "first"; shift; for i; do ctrl_click $(( P_X + P_W / 2 )) $(ry $i 10); wait_for 0.35 "and $i"; done; rd; }
at() { click $(( P_X + $2 )) $(ry $1 10); wait_for 0.45 "clicked"; rd; }
bar() { read -r _ _ B_Y B_H B_BX B_BW _ _ B_SX B_SW _ <<< "$(grep -m1 '^LPBAR ' "$DK_DUMP")"; }
ops() { col 8; }
diffs() { ops | awk '{print $4 - $3, $4 - $1}'; }
for i in 2 3 4; do key ctrl+shift+n; wait_for 0.4 "layer $i"; done
rd; dk_p layers; read -r _ G_TOP G_ROW _ <<< "$(grep -m1 '^LPGEO ' "$DK_DUMP")"; bar; BYM=$(( B_Y + B_H / 2 )); OX=$(( P_X + P_W - 14 ))

pick 4 3 1
at 3 7; eq "$(col 7)" "0 1 0 0" "an eye clicked: the selected three hide"
at 3 7; eq "$(col 7)" "1 1 1 1" "and show"
at 2 7; eq "$(col 7)" "1 0 1 1" "the eye of a layer that is not selected: that one"; at 2 7
pick 1; at 1 7; pick 4 3 1; eq "$(col 7)" "0 1 1 1" "one of them hidden"; at 4 7; eq "$(col 7)" "0 1 0 0" "mixed: all like the one clicked"; at 4 7; eq "$(col 7)" "1 1 1 1" "all shown"
at 4 18; eq "$(prop 3)" "1 0 1 1" "a lock clicked: the three"; at 4 18; eq "$(prop 3)" "0 0 0 0" "and unlocked"
scroll_down $(( B_BX + B_BW / 2 )) $BYM; wait_for 0.4 "wheel on the blend"; rd; M=$(prop 4); eq "$(awk '{print ($1 && $1 == $3 && $3 == $4), $2}' <<< "$M")" "1 0" "the wheel on the blend dropdown: the three ($M)"

click $(( B_SX + B_SW * 6 / 10 )) $BYM; wait_for 0.5 "opacity"; rd; O=$(ops); eq "$(awk '{print ($1 < 200 && $1 == $3 && $3 == $4), $2}' <<< "$O")" "1 255" "equal: they all take the value ($O)"
pick 3; click $(( B_SX + B_SW * 3 / 10 )) $BYM; wait_for 0.5 "layer 3 alone"; pick 4 3 1; O=$(ops); D=$(diffs); info "different now: $O"
[[ "$D" == "0 0" ]] && fail "layer 3 alone did not change"
click $(( B_SX + B_SW * 7 / 10 )) $BYM; wait_for 0.5 "relative"; rd; P=$(ops); [[ "$P" != "$O" ]] && pass "different: moved ($P)" || fail "nothing moved: $P"; eq "$(diffs)" "$D" "and kept their distance"
eq "$(awk '{print $2}' <<< "$P")" 255 "the one not selected stays"
# held past the end and back: the distance is there again
mouse_down $(( B_SX + B_SW * 7 / 10 )) $BYM; sleep 0.15; hover $(( B_SX + 4 )) $BYM; sleep 0.2; hover $(( B_SX - 6 )) $BYM; wait_for 0.4 "at 0"; dk_settle; screenshot "layer-share-opacity"
eq "$(awk '{print $4, $3}' <<< "$(ops)")" "0 0" "held at 0: the lower one waits at 0"
hover $(( B_SX + B_SW * 7 / 10 )) $BYM; wait_for 0.4 "back"; mouse_up; rd; eq "$(diffs)" "$D" "dragged back: the old distance"
# a row's own slider does the same; the wheel too
scroll_down $OX $(ry 3 9); wait_for 0.4 "the wheel on a row"; rd; eq "$(diffs)" "$D" "the wheel on a row's bar: all of them, same distance"
Q=$(ops); [[ "$Q" != "$P" ]] && pass "changed: $Q" || fail "the wheel on the row did nothing: $Q"
assert_no_crash
