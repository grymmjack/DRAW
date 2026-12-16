#!/bin/bash
# =============================================================================
# textmode-fill.sh — QA test: the Fill tool on a TEXTMODE layer (Rick 2026-12-13:
# "fill with character boundary or color boundary in textmode, or both" and "a
# fill mode that fills only color or only char or both").
#
#   1 a PETSCII layer, a box of $A0 cells drawn with the character brush
#   2 FILL WITH BOTH, brush $66: a click inside fills the box's inside with $66,
#     the box is a wall (nothing outside changes); Ctrl+Z takes it back
#   3 FILL WITH COLOR, FG red: a click on the box recolours the whole box (its
#     pixels join) and keeps its characters; the inside stays empty
#   4 FILL WITH CHARACTER, brush $66: a click on the box writes $66 into every
#     box cell and keeps their (red) colour
#   5 the Tool Options bar shows STOP AT + FILL WITH only on a TEXTMODE layer
#   7 FILL WITH COLOR: FG / COLOR: BG (Rick 2026-12-13: "we need COLOR: FG
#     COLOR:BG buttons too"): blanks inside the box; on BG ONE COLOR: BG leaves
#     them (the screen colour is the BG); COLOR: FG gives them the FG swatch;
#     BG FREE, COLOR: BG gives them the BG swatch - the box untouched each time
#   8 BG FREE, FILL WITH COLOR: the blanks take the FG and the BG swatches
#   6 ":" (Shift+;) toggles the character grid (CHARGRID w h show)
#
# Dump: TMCR row |cells (TOOLS/TEXTMODE-HB: four characters a cell - code, FG,
# BG in hex, "...." never written); CMPET (GUI/CHARMAP); SELBARF / SELBARC
# (GUI/SEL-BAR; the TEXTMODE stop at / fill with are SELBARF's last two).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=1 FILL_CONTIGUOUS=TRUE FILL_TOLERANCE=0 FILL_TEXTMODE_STOP=BOTH FILL_TEXTMODE_PUT=BOTH
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE FILL: stop at / fill with ==="
ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_T0=175; ID_P0=179; ID_FG=190; ID_BG=191 # GUI/SEL-BAR.BI: SBC_FL_T0, SBC_FL_P0, SBC_FL_FG, SBC_FL_BG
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
sf_read() { local a; read -r -a a <<< "$(grep -m1 '^SELBARF ' "$DK_DUMP")"; F_STOP=${a[13]}; F_PUT=${a[14]}; }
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

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "a PETSCII layer"
key Escape; wait_for 0.6 "edit done"

# 1 a box of $A0: cols 2-12, rows 4-10
key b; settle 0.5 "brush tool"
code_xy 160; right_click "$CX" "$CY"; settle 0.5 "brush \$A0"
stroke 2 4 12 4; stroke 2 10 12 10; stroke 2 4 2 10; stroke 12 4 12 10
B4=$(codes 4 2 11); B7=$(codes 7 2 11)
if [[ "$B4" == "$(rep A0 11)" && "$B7" == "A0 $(rep .. 9) A0" ]]; then
    pass "a box of \$A0 cells (cols 2-12, rows 4-10)"
else
    fail "the box: row 4 [$B4] row 7 [$B7]"
fi

# 5 the bar: STOP AT / FILL WITH on a TEXTMODE layer
key f; settle 0.5 "fill tool"
if sbc $ID_T0 && sbc $(( ID_T0 + 2 )) && sbc $ID_P0 && sbc $(( ID_P0 + 2 )); then
    pass "the fill's Tool Options: STOP AT + FILL WITH chips on a TEXTMODE layer"
else
    fail "no STOP AT / FILL WITH chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"
fi
[[ "$F_STOP $F_PUT" == "2 2" ]] && pass "STOP AT BOTH, FILL WITH BOTH (the cfg)" || fail "SELBARF stop / put: $F_STOP $F_PUT"
screenshot "textmode-fill-bar"

# 2 FILL WITH BOTH, brush $66: the inside
code_xy 102; right_click "$CX" "$CY"; settle 0.5 "brush \$66"
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "fill inside"
R7=$(codes 7 2 12); R5=$(codes 5 3 9); R2=$(codes 2 2 11)
if [[ "$R7" == "A0 $(rep 66 9) A0 .." && "$R5" == "$(rep 66 9)" && "$R2" == "$(rep .. 11)" ]]; then
    pass "BOTH: the box's inside filled with \$66, the box a wall"
else
    fail "BOTH fill: row 7 [$R7] row 5 [$R5] row 2 [$R2]"
fi
screenshot "textmode-fill-both"
key ctrl+z; settle 0.6 "undo"
R7=$(codes 7 2 11)
[[ "$R7" == "A0 $(rep .. 9) A0" ]] && pass "Ctrl+Z took the fill back" || fail "undo: row 7 [$R7]"

# 3 FILL WITH COLOR, FG red: the box's pixels
sb_click $(( ID_P0 + 1 )) "FILL WITH COLOR"
[[ "$F_PUT" == 1 ]] && pass "FILL WITH COLOR chip: FILL_TEXTMODE_PUT 1" || fail "COLOR chip: $F_PUT"
sw_xy 2; click "$CX" "$CY"; settle 0.5 "FG red"
cell_px 2 7; click "$CX" "$CY"; settle 0.8 "colour fill"
C4=$(cells 4 2 11); C10=$(cells 10 12 1); R7=$(codes 7 2 11)
if [[ "$C4" =~ ^(A02.){11}$ && "$C10" =~ ^A02.$ && "$R7" == "A0 $(rep .. 9) A0" ]]; then
    pass "COLOR: the whole box went red, still \$A0; the inside untouched"
else
    fail "COLOR fill: row 4 [$C4] (12,10) [$C10] row 7 [$R7]"
fi
screenshot "textmode-fill-color"

# 4 FILL WITH CHARACTER, brush $66: the box's cells
sb_click $ID_P0 "FILL WITH CHARACTER"
[[ "$F_PUT" == 0 ]] && pass "FILL WITH CHARACTER chip: FILL_TEXTMODE_PUT 0" || fail "CHARACTER chip: $F_PUT"
cell_px 2 7; click "$CX" "$CY"; settle 0.8 "character fill"
C4=$(cells 4 2 11); R7=$(codes 7 2 11)
if [[ "$C4" =~ ^(662.){11}$ && "$R7" == "66 $(rep .. 9) 66" ]]; then
    pass "CHARACTER: every box cell is \$66 now, still red; the inside untouched"
else
    fail "CHARACTER fill: row 4 [$C4] row 7 [$R7]"
fi
screenshot "textmode-fill-character"

# 7 FILL WITH COLOR: FG / COLOR: BG - blanks ($20) inside the box first
if sbc $ID_FG && sbc $ID_BG; then pass "FILL WITH COLOR: FG + COLOR: BG chips"; else fail "no COLOR: FG / BG chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"; fi
sb_click $(( ID_P0 + 2 )) "FILL WITH BOTH"
code_xy 32; right_click "$CX" "$CY"; settle 0.5 "brush \$20"
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "blanks inside"
R7=$(codes 7 3 9)
[[ "$R7" == "$(rep 20 9)" ]] && pass "BOTH, brush \$20: blanks inside the box" || fail "blanks: row 7 [$R7]"
sb_click $ID_BG "FILL WITH COLOR: BG"
[[ "$F_PUT" == 4 ]] && pass "FILL WITH COLOR: BG chip: FILL_TEXTMODE_PUT 4" || fail "COLOR: BG chip: $F_PUT"
I0=$(cells 7 3 9)
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "COLOR: BG on BG ONE"
I1=$(cells 7 3 9)
[[ -n "$I0" && "$I1" == "$I0" ]] && pass "BG ONE: COLOR: BG leaves the cells (the screen colour is the BG)" || fail "COLOR: BG on ONE: [$I0] -> [$I1]"
sb_click $ID_FG "FILL WITH COLOR: FG"
[[ "$F_PUT" == 3 ]] && pass "FILL WITH COLOR: FG chip: FILL_TEXTMODE_PUT 3" || fail "COLOR: FG chip: $F_PUT"
sw_xy 5; click "$CX" "$CY"; settle 0.5 "FG green"
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "COLOR: FG fill"
I2=$(cells 7 3 9); B7=$(cells 7 2 1)
if [[ "$I2" =~ ^(205.){9}$ && "${I2:3:1}" == "${I0:3:1}" && "$B7" =~ ^662.$ ]]; then
    pass "COLOR: FG: the blanks clicked (their BG) took the FG swatch as their FG, BG kept; the box untouched"
else
    fail "COLOR: FG fill: inside [$I2] (was [$I0]) box [$B7]"
fi
screenshot "textmode-fill-color-fg"
key t; settle 0.5 "text tool"; dd_pick 12 0; key Escape; wait_for 0.6 "edit done"; key f; settle 0.5 "BG FREE, fill tool"
sb_click $ID_BG "FILL WITH COLOR: BG"
sw_xy 7; right_click "$CX" "$CY"; settle 0.5 "BG yellow (FREE: DRAW's BG)"
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "COLOR: BG fill"
I3=$(cells 7 3 9); B7=$(cells 7 2 1)
if [[ "$I3" =~ ^(2057){9}$ && "$B7" =~ ^662.$ ]]; then
    pass "BG FREE, COLOR: BG: the blanks took the BG swatch (yellow) as their BG, FG kept; the box untouched"
else
    fail "COLOR: BG fill: inside [$I3] box [$B7]"
fi
screenshot "textmode-fill-color-bg"
key ctrl+z; settle 0.6 "undo"
[[ "$(cells 7 3 9)" == "$I2" ]] && pass "Ctrl+Z took the COLOR: BG fill back" || fail "undo COLOR: BG: [$(cells 7 3 9)] want [$I2]"

# 8 BG FREE, FILL WITH COLOR: every cell reached takes DRAW's FG and BG (Rick
#   2026-12-13: "yes" - the same as PAINT WITH COLOR)
sb_click $(( ID_P0 + 1 )) "FILL WITH COLOR"
sw_xy 2; click "$CX" "$CY"; settle 0.5 "FG red"
cell_px 6 7; click "$CX" "$CY"; settle 0.8 "COLOR fill"
I4=$(cells 7 3 9); B7=$(cells 7 2 1)
if [[ "$I4" =~ ^(2027){9}$ && "$B7" =~ ^662.$ ]]; then
    pass "BG FREE, COLOR: the blanks took the FG (red) and the BG (yellow); the box untouched"
else
    fail "COLOR fill FG + BG: inside [$I4] (was [$I2]) box [$B7]"
fi

# 6 ":" (Shift+;) toggles the character grid (any tool, not while typing)
cg() { read -r _ _ _ CG_SHOW _ <<< "$(grep -m1 '^CHARGRID ' "$DK_DUMP")"; }
cg; CG0=$CG_SHOW
key colon; settle 0.5 "colon"; cg; CG1=$CG_SHOW
key colon; settle 0.5 "colon again"; cg; CG2=$CG_SHOW
[[ -n "$CG0" && "$CG1" != "$CG0" && "$CG2" == "$CG0" ]] && pass "':' toggles the character grid ($CG0 -> $CG1 -> $CG2)" || fail "':' char grid: $CG0 -> $CG1 -> $CG2"

assert_no_crash
draw_quit
