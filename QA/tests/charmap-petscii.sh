#!/bin/bash
# =============================================================================
# charmap-petscii.sh — QA test: the char map's PETSCII view (Rick 2026-12-13,
# Petmate's character palette), the PETSCII F-key sets and the character brush.
#
#   1 a PETSCII layer: the map is 16 swatches (rows of 8) over the 256 screen
#     codes 16 x 16 (CMPET), with the footer's CHARSET + BRUSH
#   2 F-keys: PETSCII's own sets, laid out like ANSI's - set 1 F1 = $70 (box corner),
#     F5 = $40 (line); Alt+F6 = set 6, F1 = $5C (light shade), F4 = $A0 (block)
#   3 a click on a code types it at the cursor (TMC) and makes it the brush;
#     the picked code is drawn big under the footer (CMZ, Rick 2026-12-13)
#   4 a right-click only picks it as the brush (nothing typed)
#   5 the brush tool, dragged along a row, paints that character in each cell
#   6 BRUSH (footer) off: the same drag paints half-blocks again
#   7 a swatch: left = FG, right = BG - the screen colour in ONE mode, undoable
#   8 CHARSET: the layer's font switches to the shifted set; Ctrl+Z switches back
#
# Dump: CMPET gx gy cw ch sx sy sw sh n footY csX1 csX2 csY brY sel hov brushX2 brush fg bg |font;
# TMHR row |cells (any tool: TOOLS/TEXTMODE-HB);
# TMB / TMG / TMK / TMC / TMR / TMBG (GUI/TEXTMODE-BAR), CANVAS / CANVR.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=1 TEXTMODE_PETSCII_FKEY_SET=0 TEXTMODE_PETSCII_FKEYS= TEXTMODE_ALT_FKEYS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== CHAR MAP: the PETSCII view, F-keys, character brush ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
pet_read() { read -r _ P_GX P_GY P_CW P_CH P_SX P_SY P_SW P_SH P_N P_FY P_CS1 P_CS2 P_CSY P_BRY P_SEL P_HOV P_BRX2 P_BRUSH P_FG P_BG _ <<< "$(grep -m1 '^CMPET ' "$DK_DUMP")"; }
tmc() { read -r _ C_COL C_ROW C_CODE C_FG C_BG _ <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"; }
code_xy() { CX=$(( P_GX + ($1 % 16) * (P_CW + 1) + P_CW / 2 )); CY=$(( P_GY + ($1 / 16) * (P_CH + 1) + P_CH / 2 )); }
sw_xy() { CX=$(( P_SX + ($1 % 8) * (P_SW + 1) + P_SW / 2 )); CY=$(( P_SY + ($1 / 8) * (P_SH + 1) + P_SH / 2 )); }
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; pet_read; }
pet_font() { grep -m1 '^CMPET ' "$DK_DUMP" | sed 's/^[^|]*|//'; }
hb_cells() { # ROW C1 N -> N cells of that row from the TMHR dump (two characters a cell: halves 0-F / . , ## = a character)
    local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMHR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    l=$(sed 's/^[^|]*|//' <<< "$l"); echo "${l:$(( $2 * 2 )):$(( $3 * 2 ))}"
}
cell_px() { # COL ROW -> CX CY the middle of that cell on screen (8 x 8 cells, the canvas at its CANVR)
    local cw ch
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 8 + 4) * CR_H / CV_H ))
}

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "a PETSCII layer"

# 1 the view
if [[ -n "$P_GX" && "$P_N" == 16 && "$P_CW" -ge 4 && "$P_CS2" -gt "$P_CS1" ]]; then
    pass "the PETSCII view: 16 swatches over 16 x 16 codes (cell ${P_CW}x$P_CH), CHARSET in the footer"
else
    fail "no PETSCII view: CMPET [$(grep -m1 '^CMPET ' "$DK_DUMP")]"
fi
[[ "$P_BRUSH" == -1 ]] && pass "the brush starts as half blocks" || fail "brush at start: $P_BRUSH"
screenshot "charmap-petscii-view"

# 2 F-keys: PETSCII's own sets
key F1; settle 0.4 "F1"; tmc
[[ "$C_CODE" == 112 ]] && pass "set 1, F1 = \$70 (box corner)" || fail "set 1 F1 typed $C_CODE (want 112)"
key F5; settle 0.4 "F5"; tmc
[[ "$C_CODE" == 64 ]] && pass "set 1, F5 = \$40 (line)" || fail "set 1 F5 typed $C_CODE (want 64)"
key alt+F6; settle 0.4 "set 6"; key F1; settle 0.4 "F1"; tmc
[[ "$C_CODE" == 92 ]] && pass "set 6, F1 = \$5C (light shade)" || fail "set 6 F1 typed $C_CODE (want 92)"
key F4; settle 0.4 "F4"; tmc
[[ "$C_CODE" == 160 ]] && pass "set 6, F4 = \$A0 (full block)" || fail "set 6 F4 typed $C_CODE (want 160)"

# 3 a click types the code and makes it the brush
code_xy 81; click "$CX" "$CY"; settle 0.6 "click \$51"; tmc
[[ "$C_CODE $P_SEL $P_BRUSH" == "81 81 81" ]] && pass "a click on \$51 typed it and made it the brush" || fail "click \$51: TMC $C_CODE sel $P_SEL brush $P_BRUSH"

# 4 a right-click only picks it
code_xy 83; right_click "$CX" "$CY"; settle 0.6 "right-click \$53"; tmc
[[ "$C_CODE $P_SEL $P_BRUSH" == "81 83 83" ]] && pass "a right-click on \$53 only picked it (nothing typed)" || fail "right-click \$53: TMC $C_CODE sel $P_SEL brush $P_BRUSH"
read -r _ Z_CODE _ Z_Y Z_K _ <<< "$(grep -m1 '^CMZ ' "$DK_DUMP")"
[[ "$Z_CODE" == 83 && "${Z_K:-0}" -ge 2 && "${Z_Y:-0}" -gt "$P_BRY" ]] && pass "the picked \$53 drawn big under the footer (x$Z_K)" || fail "zoom: CMZ [$(grep -m1 '^CMZ ' "$DK_DUMP")] BRUSH row y $P_BRY"
screenshot "charmap-petscii-picked"

# 5 the brush paints the character (Esc ends the Text tool's edit; the map stays PETSCII)
key Escape; wait_for 0.6 "edit done"; key b; wait_for 0.5 "brush tool"; dk_park; dk_settle; pet_read
[[ -n "$P_GX" && "$P_BRUSH" == 83 ]] && pass "with the brush tool the map stays the PETSCII view, brush \$53" || fail "brush tool: CMPET [$(grep -m1 '^CMPET ' "$DK_DUMP")]"
cell_px 2 6; X1=$CX; Y1=$CY; cell_px 9 6; X2=$CX
drag "$X1" "$Y1" "$X2" "$Y1"; settle 0.8 "stroke"
ROW=$(hb_cells 6 2 8)
[[ "$ROW" == "################" ]] && pass "a drag painted the character into cells 2-9 of row 6" || fail "char brush row 6: [$ROW]"
screenshot "charmap-petscii-stroke"
key ctrl+z; settle 0.6 "undo"; ROW=$(hb_cells 6 2 8)
[[ "$ROW" == "................" ]] && pass "Ctrl+Z took the stroke away" || fail "undo row 6: [$ROW]"

# 6 BRUSH off: half-blocks again
click $(( P_GX + 4 )) $(( P_BRY + 6 )); settle 0.6 "BRUSH off"
[[ "$P_BRUSH" == -1 ]] && pass "the footer's BRUSH switched to half blocks" || fail "BRUSH click: brush $P_BRUSH"
cell_px 2 8; X1=$CX; Y1=$CY; cell_px 9 8; X2=$CX
drag "$X1" "$Y1" "$X2" "$Y1"; settle 0.8 "stroke"
ROW=$(hb_cells 8 2 8)
[[ "$ROW" =~ ^(\.[0-9A-F]|[0-9A-F]\.)+$ && ${#ROW} == 16 ]] && pass "a drag painted half-blocks again (row 8: $ROW)" || fail "half-block row 8: [$ROW]"

# 7 swatches
sw_xy 2; click "$CX" "$CY"; settle 0.5 "FG red"
[[ "$P_FG" == 2 ]] && pass "a swatch click: FG = 2 (red)" || fail "swatch FG: $P_FG"
sw_xy 5; right_click "$CX" "$CY"; settle 0.5 "BG green"
[[ "$P_BG" == 5 ]] && pass "a swatch right-click: the screen colour = 5 (green)" || fail "swatch BG: $P_BG"
key ctrl+z; settle 0.6 "undo"
[[ "$P_BG" == 6 ]] && pass "Ctrl+Z: the screen blue again (a main undo step - no Text tool edit)" || fail "screen colour undo: $P_BG"

# 8 CHARSET
FONT0=$(pet_font)
click $(( P_CS1 + 4 )) $(( P_CSY + 6 )); settle 0.8 "CHARSET"
FONT1=$(pet_font)
[[ "$FONT0" == "PETSCII unshifted 8x8" && "$FONT1" == "PETSCII shifted 8x8" ]] && pass "CHARSET switched the layer to the shifted set" || fail "CHARSET: [$FONT0] -> [$FONT1]"
screenshot "charmap-petscii-shifted"
key ctrl+z; settle 0.8 "undo"
FONT2=$(pet_font)
[[ "$FONT2" == "PETSCII unshifted 8x8" ]] && pass "Ctrl+Z: the unshifted set again" || fail "CHARSET undo: [$FONT2]"

assert_no_crash
draw_quit
