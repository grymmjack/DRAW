#!/bin/bash
# =============================================================================
# menu-popup-keys.sh - QA test: the right-click menus' keys, second menus and marks
# (Rick, 2026-12-26: "Arrows, Enter, Esc and the first letter of a row"; "DELETE at
# the bottom, in red"; "The palette list: same look, same keys")
#
#  - a layer's menu: BLEND MODE opens beside it, a letter and Enter pick a mode
#  - its last row is DELETE; Esc closes the second menu, then the menu
#  - the palette list: arrows pass over the headings and hold while the pointer
#    rests on the list; a letter goes to a name; Enter loads it; Esc keeps it; a held
#    E does not switch to the Eraser
#  - the Swatches menu: a letter lights a row, Enter on a box leaves it open
#
# Dump: LPMENUR row value y h checked x w lit level; LAYER; PALMENU; SWATM / SWATMI.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SWATCHES_VISIBLE=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/swatches-lib.sh"
info "=== Right-click menus and the palette list: keys ==="
dk_begin
is() { [[ "$2" == "$3" ]] && pass "$1: $3" || fail "$1: '$2', want '$3'"; }
lit() { awk '$1=="LPMENUR" && $9==-1 {t=$3" "$10} END {print t}' "$DK_DUMP"; }
lopen() { awk '$1=="LPMENU" {print $2}' "$DK_DUMP"; }

# -- a layer's menu --
dk_p layers; right_click $(( P_X + P_W / 2 )) $(( P_Y + 26 )); wait_for 0.5 "the layer's menu"; dk_settle
is "the menu is open" "$(lopen)" -1
is "DELETE is its last row" "$(awk '$1=="LPMENUR" {v=$3} END {print v}' "$DK_DUMP")" 702
key B; dk_settle; key Right; dk_settle
is "B, Right: into BLEND MODE" "$(lit)" "0 1"
screenshot menu-blend
hover $(( P_X + P_W / 2 + 1 )) $(( P_Y + 26 )); qa_frames 3 0.3; dk_settle
is "the pointer moved by a pixel: the row stays" "$(lit)" "0 1"
key M; dk_settle; V=$(lit); [[ "$V" == *" 1" && "$V" != "0 1" ]] && pass "M: a mode that starts with M ($V)" || fail "M: '$V'"
key Escape; dk_settle; is "Esc: only the second menu closes" "$(lopen) $(awk '$1=="LPMENUR" && $10==1' "$DK_DUMP" | wc -l)" "-1 0"
key Escape; dk_settle; is "Esc again: the menu" "$(lopen)" 0

# -- the palette list --
pm() { PL_X=""; read -r _ PL_X PL_Y PL_W PL_H PL_TOP PL_LIT PL_N PL_FIT PL_CUR <<< "$(grep -m1 '^PALMENU ' "$DK_DUMP")"; }
popen() { click $PAL_NAME_X $PAL_NAME_Y; wait_for 0.6 "the palette list"; dk_settle; pm; }
popen; [[ -n "$PL_X" ]] && pass "the palette list opens ($PL_N rows, $PL_FIT fit)" || fail "no palette list"
CUR=$PL_CUR; is "the palette in use is lit" "$PL_LIT" "$CUR"
hover $(( PL_X + 40 )) $(( PL_Y + PL_H / 2 )); dk_settle; pm; H=$PL_LIT
key Down Down; dk_settle; pm
(( PL_LIT > H )) && pass "Down moves on from the row under the pointer ($H -> $PL_LIT)" || fail "Down with the pointer on the list: $H -> $PL_LIT"
key Up Up; dk_settle; pm; is "Up goes back" "$PL_LIT" "$H"
key C; dk_settle; pm; C1=$PL_LIT; key C; dk_settle; pm
[[ "$C1" != "$H" && "$PL_LIT" != "$C1" ]] && pass "C, C: two names that start with C ($C1, $PL_LIT)" || fail "C: $H, $C1, $PL_LIT"
(( PL_LIT >= PL_TOP && PL_LIT < PL_TOP + PL_FIT )) && pass "the lit row shows ($PL_TOP + $PL_FIT)" || fail "row $PL_LIT is outside $PL_TOP + $PL_FIT"
screenshot menu-palettes
W=$PL_LIT; key Return; dk_settle; pm; [[ -z "$PL_X" ]] && pass "Enter picks and closes" || fail "the list stayed after Enter"
popen; is "that palette is in use" "$PL_CUR" "$W"
key Down; key Escape; dk_settle; pm; [[ -z "$PL_X" ]] && pass "Esc closes it" || fail "Esc left the list open"
popen; is "... and changes nothing" "$PL_CUR" "$W"; key Escape; dk_settle

# (E held longer than a tap is the Eraser on the canvas: not while a list has the keys)
key b; dk_settle; T0=$(awk '$1=="PAINT" {print $3}' "$DK_DUMP"); popen
raw_seq keydown e; wait_real 0.4 "E held in the list"; raw_seq keyup e; dk_settle; pm
[[ "$PL_LIT" != "$PL_CUR" ]] && pass "E: a name that starts with E ($PL_LIT)" || fail "E in the list: still row $PL_LIT"
is "... and the tool stays the Brush" "$(awk '$1=="PAINT" {print $3}' "$DK_DUMP")" "$T0"; key Escape; dk_settle

# -- Swatches --
sw_read; sw_geo
click $(( E_X + E_W / 2 )) $(( E_Y + E_H / 2 )); wait_for 0.5 "the gear's menu"; dk_settle
row13() { awk '$1=="SWATMI" && $4==13 {print $5}' "$DK_DUMP"; }
S0=$(row13); [[ -n "$S0" ]] && pass "the Swatches settings menu is open" || fail "no Swatches menu"
hover $(( E_X + E_W / 2 )) $(( E_Y + E_H / 2 ))
L=$(awk '$1=="SWATMI" && $4==13 {print substr($10,1,1)}' "$DK_DUMP")
for i in $(seq 1 8); do key "$L"; dk_settle; key Return; dk_settle; [[ "$(row13)" != "$S0" ]] && break; done
[[ -n "$(row13)" && "$(row13)" != "$S0" ]] && pass "a letter and Enter change a box, the menu stays" || fail "box 13: '$S0' -> '$(row13)'"
screenshot menu-swatches
key Escape; dk_settle; grep -q '^SWATM ' "$DK_DUMP" && fail "Esc left it open" || pass "Esc closes it"
assert_no_crash
