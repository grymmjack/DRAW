#!/bin/bash
# =============================================================================
# palette-picker.sh - PALETTE PICKER (GUI/PALETTE-PICKER): opens on the color in use, a click
# takes one, FIND in names and hex values, the arrow keys, Esc, TRANSPARENT, ANY COLOR..., chips
# as big and as many as Settings say, no TRANSPARENT where there is none (a text's outline).
# Dump: <dump>.artw (art-window-lib); ARTWX colors matching picked columns chip gap left
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PALETTE_PICKER_CHIP_SIZE=14 PALETTE_PICKER_CHIP_PADDING=2 PALETTE_PICKER_COLUMNS=16
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== PALETTE PICKER ==="
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
pp() { aw_read; read -r _ N HIT SEL COLS CHIP GAP LFT <<< "$(grep -m1 '^ARTWX ' <<< "$AW")"; }
pp_open() { rm -f "$AW_DUMPF"; aw_cmd "palette picker: ${1:-foreground}"; aw_wait PALETTE_PICKER; pp; }
pp_at() { aw_box CHIPS; X=$(( BX + LFT + ($1 % COLS) * (CHIP + GAP) + CHIP / 2 )); Y=$(( BY + GAP + ($1 / COLS) * (CHIP + GAP) + CHIP / 2 )); }
pp_closed() { aw_read; is "$AW_ON" 0 "$1: closed"; }
dk_begin
# the $COLOR:32 palette: colors with names
click $PAL_NAME_X $PAL_NAME_Y; wait_for 0.6 "the palette list"; key dollar; wait_for 0.3 "\$"; key Return; wait_for 0.8 "taken"
pp_open; is "$N $HIT $COLS $CHIP $GAP" "256 256 16 14 2" "256 colors, as Settings say"; screenshot "palette-picker"
pp_at 37; hover $X $Y; wait_for 0.3 "over it"; aw_read; is "$(aw_v ABOUT)" "37:*#*" "what is under the mouse"; click $X $Y; wait_for 0.6 "a click"; pp_closed "a click takes it"
pp_open; is "$SEL" 37 "it opens on that color"
key Right; wait_for 0.2 "Right"; pp; is "$SEL" 38 "Right"; key Down; wait_for 0.2 "Down"; pp; is "$SEL" 54 "Down: a row"; key Left; wait_for 0.2 "Left"; key Up; wait_for 0.2 "Up"; pp; is "$SEL" 37 "Left, Up"
info "--- FIND ---"
type_text "blue"; wait_for 0.5 "typed"; pp; is "$(aw_v FIND)" blue "typing goes to FIND"; (( HIT > 3 && HIT < 100 )) && pass "blue: $HIT" || fail "blue: $HIT"; is "$(aw_v ABOUT)" "*[Bb]lue*" "the first of them is picked"; screenshot "palette-picker-find"
A=$SEL; key Down; wait_for 0.2 "Down"; pp; (( SEL > A )) && pass "Down: the next match ($SEL)" || fail "Down: $SEL"; B=$SEL; key Return Return; wait_for 0.6 "Enter"; pp_closed "Enter takes it"
pp_open; is "$SEL" "$B" "it is the color now"
type_text "6495ed"; wait_for 0.4 "typed"; pp; is "$HIT $(aw_v ABOUT)" "1 *CornflowerBlue*" "a hex value"
key ctrl+a; type_text "zzz"; wait_for 0.4 "typed"; pp; is "$HIT $SEL $(aw_v PICKED)" "0 -1 0" "nothing like that"; key Return; wait_for 0.3 "Enter"; aw_read; is "$AW_ON" 1 "Enter does nothing then"
key Escape; wait_for 0.5 "Esc"; pp_closed "Esc"; pp_open; is "$SEL" "$B" "Esc: the color stayed"
info "--- the other ways ---"
aw_click CLEAR; pp_closed "TRANSPARENT"; pp_open; is "$SEL $(aw_v ABOUT)" "-1 TRANSPARENT NOW" "transparent"
aw_click OTHER; wait_for 0.8 "ANY COLOR"; is "$(head -c 40 "$DRAW_ROOT/QA/.dock-dump.txt.clw" | head -1)" "CLW*" "CHOOSE A COLOR opens"; screenshot "palette-picker-any"; key Escape; wait_for 0.6 "Esc"
pp_open background; A=$SEL; pp_at 5; click $X $Y; wait_for 0.6 "a click"; pp_open background; is "$SEL" 5 "the background has its own"; key Escape; wait_for 0.4 "Esc"
assert_no_crash
assert_window_exists
