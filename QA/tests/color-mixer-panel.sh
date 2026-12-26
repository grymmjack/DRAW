#!/usr/bin/env bash
# =============================================================================
# color-mixer-panel.sh - the COLOR MIXER panel's parts, the color window's own
# (GUI/COLOR-MIXER): sliders, number boxes with sums, HSL / HSV, LEVELS, WAS,
# USE THE NEAREST, FG TO BG (click = FG, right-click = BG), COPY, the wheel.
# Dump: CMIX ... FG BG; CMXN the six numbers; CMXB id x y w h; CMXE what is wrong.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt COLOR_MIXER_VISIBLE=1 COLOR_MIXER_X=560 COLOR_MIXER_Y=30 COLOR_MIXER_MORE=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== COLOR MIXER panel ==="
dk_begin; dk_park; dk_settle
fg()  { awk '$1=="CMIX" {print $15; exit}' "$DK_DUMP"; }
bg()  { awk '$1=="CMIX" {print $16; exit}' "$DK_DUMP"; }
num() { awk -v n="$1" '$1=="CMXN" {print $(n + 2); exit}' "$DK_DUMP"; }
box() { read -r _ _ BX BY BW BH <<< "$(tr -d '\r' < "$DK_DUMP" | grep -m1 "^CMXB $1 ")"; [[ -n "$BH" ]] || { fail "no $1 in the panel"; return 1; }; }
press() { box "$1" && click $(( BX + BW * ${2:-50} / 100 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; dk_settle; }
put() { press "$1"; type_text "$2"; key Return; wait_for 0.3 "$1 = $2"; dk_settle; }
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, not $2"; }

put HEX 336699
is "$(fg)" 336699 "HEX sets the color"
is "$(num 0) $(num 1) $(num 2)" "51 102 153" "the numbers follow"
put N0 "255/3"; is "$(fg)" 556699 "a box takes a sum"
T0=$(awk '$1=="VIEW" {print $5; exit}' "$DK_DUMP")
put HEX "3b6"; is "$(fg)" 33BB66 "three signs"
is "$(awk '$1=="VIEW" {print $5; exit}' "$DK_DUMP")" "$T0" "typing picks no tool"

# HSL / HSV: the last slider is L, then V
put HEX 804020
is "$(num 5)" 31 "L"
press SP_HSV; is "$(num 5)" 50 "V"
is "$(fg)" 804020 "switching keeps the color"
press SP_HSL

# a slider: its right end, and the wheel
press T1 99; (( $(num 1) >= 250 )) && pass "G's right end ($(num 1))" || fail "G is $(num 1)"
box T2; B0=$(num 2); scroll_up $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"; dk_settle
is "$(num 2)" $(( B0 + 1 )) "the wheel: one step"

# LEVELS
put HEX 336699; press LV_2; is "$(fg)" 000[0F][0F]* "2 levels"
press LV_0; is "$(fg)" 336699 "ALL: the color that was picked"

# WAS, NEAR, FG TO BG, COPY
press WAS; W=$(fg); [[ "$W" != 336699 ]] && pass "WAS goes back ($W)" || fail "WAS did nothing"
put HEX 336698; press NEAR; [[ "$(fg)" != 336698 ]] && pass "USE THE NEAREST ($(fg))" || fail "still 336698"
N=$(fg); press NEAR; is "$(fg)" "$N" "it is in the palette now"
put HEX FF0000; press MIX 40; [[ "$(fg)" != FF0000 ]] && pass "FG TO BG: a click is the foreground ($(fg))" || fail "still FF0000"
F=$(fg); B=$(bg); box MIX; right_click $(( BX + 6 )) $(( BY + BH / 2 )); wait_for 0.3 "right-click"; dk_settle
is "$(bg)" "$F" "a right-click is the background"; is "$(fg)" "$F" "and leaves the foreground"
put HEX 12ab34; press COPY; is "$(fg)" 12AB34 "COPY leaves the color"
screenshot "color-mixer-panel"
assert_no_crash
info "=== COLOR MIXER panel: done ==="
