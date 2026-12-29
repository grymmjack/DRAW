#!/bin/bash
# =============================================================================
# transparency-chip-drop.sh - QA test: a palette chip dropped on a see-through part of the canvas
# (TRANSPARENCY_drop%, GUI/TRANSPARENCY; the apron's half is system-rules-enforce.sh's)
#   1. the grid on: the squares it lands on take its colour (light / dark), the others keep theirs
#   2. on a painted part nothing changes
#   3. the grid off: the one colour see-through shows (TRANSPARENCY_FLAT_COLOR)
#   4. a middle click on the status bar's X chip: all three are the defaults again, FG stays
# QA-LAUNCH: self   (its own page)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE TRANSPARENCY_CHECK_SIZE_X=16 TRANSPARENCY_CHECK_SIZE_Y=16 TRANSPARENCY_OPACITY=255
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a palette chip onto the transparency grid ==="
CW=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16); CH=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
CY=$(( VIEWPORT_H - STATUS_H - (CH + 1 + 3) + 1 + CH / 2 ))
drop() { vn_at $2 $3; drag $(( 16 + $1 * (CW + 1) + CW / 2 )) $CY $AX $AY; wait_for 0.6 "chip $1 at $2,$3"; vx_settle; }
px() { vn_at $1 $2; snap_region $AX $AY 3 3 "$3"; printf -v "$3" "%s" "$SNAP_RESULT"; }
c1() { _cfg TRANSPARENCY_CHECK_COLOR1; }; c2() { _cfg TRANSPARENCY_CHECK_COLOR2; }
up() { draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="--new vga $*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle; }
up --option TRANSPARENCY_SHOW=TRUE
A1=$(c1); A2=$(c2)
px 40 40 light0; px 56 40 dark0
drop 4 104 40; px 40 40 light1; px 56 40 dark1        # 104 / 16 = 6, 40 / 16 = 2: a light square
[[ "$(c1)" != "$A1" && "$(c2)" == "$A2" ]] && pass "on a light square: LIGHT $A1 -> $(c1)" || fail "light: $(c1) dark: $(c2) (was $A1 $A2)"
assert_regions_differ "$light0" "$light1" "every light square has it"
assert_regions_same "$dark0" "$dark1" "the dark ones are as they were"
B1=$(c1); drop 9 120 40
[[ "$(c1)" == "$B1" && "$(c2)" != "$A2" ]] && pass "on a dark square: DARK $A2 -> $(c2)" || fail "light: $(c1) dark: $(c2) (was $B1 $A2)"
screenshot "transparency-chip-drop"
key shift+r; wait_for 0.3 "filled box"; m 200 100 260 160; vx_settle; B2=$(c2)
drop 12 230 130; w "$(c1) $(c2)" "$B1 $B2" "on a painted part: nothing"
up --option TRANSPARENCY_SHOW=FALSE
px 40 40 flat0; drop 4 104 40; px 40 40 flat1
[[ "$(_cfg TRANSPARENCY_FLAT_COLOR)" =~ ^[0-9A-F]{6}$ ]] && pass "the grid off: the transparent colour is $(_cfg TRANSPARENCY_FLAT_COLOR)" || fail "flat: '$(_cfg TRANSPARENCY_FLAT_COLOR)'"
w "$(c1) $(c2)" "$B1 $B2" "the grid's own colours stay"
assert_regions_differ "$flat0" "$flat1" "see-through shows it"
screenshot "transparency-chip-drop-flat"
chip() { read -r _ CX CY FT FH <<< "$(grep -m1 '^STCHIP' "$DK_DUMP")"; }
chip; F0="$FT $FH"
middle_click $(( CX + 5 )) $(( CY + 5 )); wait_for 0.6 "the X chip, middle"; dk_park; vx_settle; chip; px 40 40 flat2
w "$(c1) $(c2) $(_cfg TRANSPARENCY_FLAT_COLOR)" "707070 4C4C4C AUTO" "a middle click on the X chip: the default colors"
w "$FT $FH" "$F0" "the FG is as it was"
assert_regions_differ "$flat1" "$flat2" "see-through shows it"
assert_no_crash
vx_done
