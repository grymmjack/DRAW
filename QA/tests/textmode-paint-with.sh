#!/bin/bash
# =============================================================================
# textmode-paint-with.sh — QA test: PAINT WITH and SELECT BY on a TEXTMODE layer
# (TOOLS/TEXTMODE-HB TM_paint_put% / TM_wand%, GUI/SEL-BAR).
#
#   - the brush's Tool Options get PAINT WITH CHARACTER / COLOR / BOTH
#   - BOTH: the brush character in the FG; COLOR: the FG and the BG (BG ONE: only
#     the FG), the character kept; CHARACTER: only the character, the colours kept
#   - the Magic Wand gets SELECT BY CHARACTER / COLOR / BOTH: whole cells
#   - COLOR: FG / COLOR: BG (Rick 2026-12-13: "add the same COLOR: FG / BG to
#     PAINT WITH too"): the FG swatch into the painted cells' FG (empty cells
#     left), the BG swatch into their BG (BG ONE: nothing; FREE: empty cells
#     become blanks)
#
# Dump: TMCR row |cells (four characters a cell - code, FG, BG in hex, "...."
# never written); CMPET (GUI/CHARMAP); SELBARF / SELBARC (GUI/SEL-BAR; PAINT
# WITH / SELECT BY are SELBARF's fields 15 / 16); MARQ (the selection's box).
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=1 PAINT_TEXTMODE_PUT=BOTH WAND_TEXTMODE_BY=BOTH WAND_CONTIGUOUS=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE PAINT WITH / SELECT BY ==="
ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_P0=183; ID_W0=187; ID_PFG=192; ID_PBG=193 # GUI/SEL-BAR.BI: SBC_PT_P0, SBC_WD_B0, SBC_PT_FG, SBC_PT_BG
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
pet_read() { read -r _ P_GX P_GY P_CW P_CH P_SX P_SY P_SW P_SH _ <<< "$(grep -m1 '^CMPET ' "$DK_DUMP")"; }
sf_read() { local a; read -r -a a <<< "$(grep -m1 '^SELBARF ' "$DK_DUMP")"; F_PAINT=${a[15]}; F_WAND=${a[16]}; }
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; pet_read; sf_read; }
code_xy() { CX=$(( P_GX + ($1 % 16) * (P_CW + 1) + P_CW / 2 )); CY=$(( P_GY + ($1 / 16) * (P_CH + 1) + P_CH / 2 )); }
sw_xy() { CX=$(( P_SX + ($1 % 8) * (P_SW + 1) + P_SW / 2 )); CY=$(( P_SY + ($1 / 8) * (P_SH + 1) + P_SH / 2 )); }
sbc() { C_ID=""; read -r _ C_ID C_X C_Y C_W _ <<< "$(grep -m1 "^SELBARC $1 " "$DK_DUMP")"; [[ -n "$C_ID" ]]; }
sb_click() { if sbc "$1"; then click $(( C_X + C_W / 2 )) $(( C_Y + ROW_H / 2 )); settle 0.5 "$2"; else fail "no control $1 ($2) on the bar"; fi; }
cells() { # ROW C1 N -> N cells of that row from TMCR (four characters a cell)
    local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMCR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    l=$(sed 's/^[^|]*|//' <<< "$l"); echo "${l:$(( $2 * 4 )):$(( $3 * 4 ))}"
}
codes() { # ROW C1 N -> the N cells' codes only ("..": never written)
    local s i out=""; s=$(cells "$1" "$2" "$3")
    for (( i = 0; i < $3; i++ )); do out+="${s:$(( i * 4 )):2} "; done; echo "${out% }"
}
cell_px() { # COL ROW -> CX CY the middle of that cell on screen (8 x 8 cells)
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 8 + 4) * CR_H / CV_H ))
}
stroke() { local x1 y1; cell_px "$1" "$2"; x1=$CX; y1=$CY; cell_px "$3" "$4"; drag "$x1" "$y1" "$CX" "$CY"; settle 0.6 "stroke"; }
rep() { local i out=""; for (( i = 0; i < $2; i++ )); do out+="$1 "; done; echo "${out% }"; }

marq() { read -r _ M_ACT _ M_X M_Y M_W M_H M_SEL <<< "$(grep -m1 '^MARQ ' "$DK_DUMP")"; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "a PETSCII layer"
key Escape; wait_for 0.6 "edit done"

# 1 the brush's bar: PAINT WITH; BOTH paints $A0 in white
key b; settle 0.5 "brush tool"
if sbc $ID_P0 && sbc $(( ID_P0 + 2 )); then
    pass "the brush's Tool Options: PAINT WITH chips on a TEXTMODE layer"
else
    fail "no PAINT WITH chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"
fi
[[ "$F_PAINT $F_WAND" == "2 2" ]] && pass "PAINT WITH BOTH, SELECT BY BOTH (the cfg)" || fail "SELBARF paint / wand: $F_PAINT $F_WAND"
code_xy 160; right_click "$CX" "$CY"; settle 0.5 "brush \$A0"
stroke 2 4 8 4
C4=$(cells 4 2 7)
[[ "$C4" =~ ^(A01.){7}$ ]] && pass "BOTH: \$A0 in white across cols 2-8" || fail "BOTH stroke: row 4 [$C4]"
screenshot "textmode-paint-with-bar"

# 2 COLOR: red over cols 2-5 keeps \$A0; an empty row stays empty
sb_click $(( ID_P0 + 1 )) "PAINT WITH COLOR"
[[ "$F_PAINT" == 1 ]] && pass "PAINT WITH COLOR chip: PAINT_TEXTMODE_PUT 1" || fail "COLOR chip: $F_PAINT"
sw_xy 2; click "$CX" "$CY"; settle 0.5 "FG red"
stroke 2 4 5 4
stroke 2 6 5 6
C4=$(cells 4 2 7); R6=$(codes 6 2 4)
if [[ "$C4" =~ ^(A02.){4}(A01.){3}$ && "$R6" == "$(rep .. 4)" ]]; then
    pass "COLOR: cols 2-5 red, still \$A0; cols 6-8 white; the empty row left empty"
else
    fail "COLOR stroke: row 4 [$C4] row 6 [$R6]"
fi

# 3 CHARACTER: \$66 over cols 2-3 keeps the red
sb_click $ID_P0 "PAINT WITH CHARACTER"
[[ "$F_PAINT" == 0 ]] && pass "PAINT WITH CHARACTER chip: PAINT_TEXTMODE_PUT 0" || fail "CHARACTER chip: $F_PAINT"
code_xy 102; right_click "$CX" "$CY"; settle 0.5 "brush \$66"
sw_xy 5; click "$CX" "$CY"; settle 0.5 "FG green (not used)"
stroke 2 4 3 4
C4=$(cells 4 2 7)
if [[ "$C4" =~ ^(662.){2}(A02.){2}(A01.){3}$ ]]; then
    pass "CHARACTER: cols 2-3 \$66, still red; the rest as it was"
else
    fail "CHARACTER stroke: row 4 [$C4]"
fi
screenshot "textmode-paint-with-character"
sb_click $(( ID_P0 + 2 )) "PAINT WITH BOTH"

# 4 the wand: SELECT BY
key w; settle 0.5 "magic wand"
if sbc $ID_W0 && sbc $(( ID_W0 + 2 )); then
    pass "the wand's Tool Options: SELECT BY chips on a TEXTMODE layer"
else
    fail "no SELECT BY chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"
fi
sb_click $(( ID_W0 + 1 )) "SELECT BY COLOR"
[[ "$F_WAND" == 1 ]] && pass "SELECT BY COLOR chip: WAND_TEXTMODE_BY 1" || fail "SELECT BY COLOR chip: $F_WAND"
cell_px 2 4; click "$CX" "$CY"; settle 0.8 "wand by colour"; marq
[[ "$M_SEL $M_X $M_Y $M_W $M_H" == "-1 16 32 32 8" ]] && pass "SELECT BY COLOR: the four red cells (cols 2-5)" || fail "by colour: sel $M_SEL box $M_X $M_Y $M_W $M_H (want 16 32 32 8)"
screenshot "textmode-wand-color"
key Escape; settle 0.5 "deselect"
sb_click $ID_W0 "SELECT BY CHARACTER"
[[ "$F_WAND" == 0 ]] && pass "SELECT BY CHARACTER chip: WAND_TEXTMODE_BY 0" || fail "SELECT BY CHARACTER chip: $F_WAND"
cell_px 5 4; click "$CX" "$CY"; settle 0.8 "wand by character"; marq
[[ "$M_SEL $M_X $M_Y $M_W $M_H" == "-1 32 32 40 8" ]] && pass "SELECT BY CHARACTER: the five \$A0 cells (cols 4-8), either colour" || fail "by character: sel $M_SEL box $M_X $M_Y $M_W $M_H (want 32 32 40 8)"
key Escape; settle 0.5 "deselect"
sb_click $(( ID_W0 + 2 )) "SELECT BY BOTH"
cell_px 5 4; click "$CX" "$CY"; settle 0.8 "wand by both"; marq
[[ "$M_SEL $M_X $M_Y $M_W $M_H" == "-1 32 32 16 8" ]] && pass "SELECT BY BOTH: the red \$A0 cells (cols 4-5)" || fail "by both: sel $M_SEL box $M_X $M_Y $M_W $M_H (want 32 32 16 8)"
key Escape; settle 0.5 "deselect"

# 5 COLOR: FG / COLOR: BG (row 4: \$66 red x2, \$A0 red x2, \$A0 white x3)
key b; settle 0.5 "brush tool"
if sbc $ID_PFG && sbc $ID_PBG; then pass "PAINT WITH COLOR: FG + COLOR: BG chips"; else fail "no COLOR: FG / BG chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"; fi
sb_click $ID_PFG "PAINT WITH COLOR: FG"
[[ "$F_PAINT" == 3 ]] && pass "PAINT WITH COLOR: FG chip: PAINT_TEXTMODE_PUT 3" || fail "COLOR: FG chip: $F_PAINT"
sw_xy 7; click "$CX" "$CY"; settle 0.5 "FG yellow"
stroke 2 4 4 4
stroke 2 6 3 6
C4=$(cells 4 2 7); R6=$(codes 6 2 2)
if [[ "$C4" =~ ^(667.){2}A07.A02.(A01.){3}$ && "$R6" == ".. .." ]]; then
    pass "COLOR: FG: cols 2-4 yellow FG, characters kept; the empty cells left"
else
    fail "COLOR: FG stroke: row 4 [$C4] row 6 [$R6]"
fi
sb_click $ID_PBG "PAINT WITH COLOR: BG"
[[ "$F_PAINT" == 4 ]] && pass "PAINT WITH COLOR: BG chip: PAINT_TEXTMODE_PUT 4" || fail "COLOR: BG chip: $F_PAINT"
stroke 6 4 8 4
C4B=$(cells 4 2 7)
[[ "$C4B" == "$C4" ]] && pass "BG ONE: COLOR: BG leaves the cells" || fail "COLOR: BG on ONE: [$C4] -> [$C4B]"
key t; settle 0.5 "text tool"; dd_pick 12 0; key Escape; wait_for 0.6 "edit done"; key b; settle 0.5 "BG FREE, brush"
sw_xy 4; right_click "$CX" "$CY"; settle 0.5 "BG purple"
stroke 6 4 8 4
stroke 2 6 3 6
C4=$(cells 4 6 3); C6=$(cells 6 2 2)
if [[ "$C4" =~ ^(A014){3}$ && "$C6" == "20742074" ]]; then
    pass "BG FREE, COLOR: BG: cols 6-8 purple BG, \$A0 + white kept; empty cells became blanks (yellow on purple)"
else
    fail "COLOR: BG stroke: row 4 cols 6-8 [$C4] row 6 [$C6]"
fi
screenshot "textmode-paint-with-color-bg"
key ctrl+z; settle 0.6 "undo"
[[ "$(codes 6 2 2)" == ".. .." ]] && pass "Ctrl+Z took the COLOR: BG stroke back" || fail "undo: row 6 [$(cells 6 2 2)]"

# 6 COLOR on BG FREE (Rick 2026-12-13: "this section here won't adopt my background and
#   foreground color"): each painted cell keeps its character and takes the FG AND the BG
sb_click $(( ID_P0 + 1 )) "PAINT WITH COLOR"
stroke 2 4 3 4
stroke 2 8 3 8
C4=$(cells 4 2 3); C8=$(cells 8 2 2)
if [[ "$C4" =~ ^66746674A07.$ && "$C8" == "20742074" ]]; then
    pass "BG FREE, COLOR: cols 2-3 \$66 yellow on purple (FG and BG), col 4 left; empty cells became blanks"
else
    fail "COLOR on FREE: row 4 cols 2-4 [$C4] (want 6674 6674 A07.) row 8 [$C8] (want 20742074)"
fi

assert_no_crash
draw_quit
