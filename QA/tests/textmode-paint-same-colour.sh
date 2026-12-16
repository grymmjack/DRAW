#!/bin/bash
# =============================================================================
# textmode-paint-same-colour.sh — QA test: a stroke on a TEXTMODE layer lands
# even where the cells already show the paint colour (Rick 2026-12-13: "this
# seems to not let me paint to overtop the skull with the checkers"). A stroke
# is found by the pixels it changed, so white paint over white full blocks
# changed none and the character brush never landed there. From the press to
# the frame after the release the layer's grid is drawn keyed (red's lowest bit
# flipped: TM_stroke_key / TM_stroke_unkey, TOOLS/TEXTMODE-HB), so it does.
#   1 eight white full blocks ($A0, FG 1 on BG 6: set 6's F4) in row 0
#   2 the char map's $E6 as the brush, FG white, BG light grey (swatches)
#   3 a white stroke over the blocks: every cell is $E6 white on grey
#   4 Ctrl+Z: the blocks again
#   5 the same over the blocks with the brush tool's first stroke after the
#     swatch clicks (the stroke is not lost)
# Dump: TMCR row |cells (four hex digits a cell: code, FG, BG), CMPET, CANVR.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=0 TEXTMODE_PETSCII_FKEY_SET=0 TEXTMODE_PETSCII_FKEYS= TEXTMODE_ALT_FKEYS=FALSE PAINT_TEXTMODE_PUT=BOTH
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: paint lands over cells already in its colour ==="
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
code_xy() { CX=$(( P_GX + ($1 % 16) * (P_CW + 1) + P_CW / 2 )); CY=$(( P_GY + ($1 / 16) * (P_CH + 1) + P_CH / 2 )); }
sw_xy() { CX=$(( P_SX + ($1 % 8) * (P_SW + 1) + P_SW / 2 )); CY=$(( P_SY + ($1 / 8) * (P_SH + 1) + P_SH / 2 )); }
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; pet_read; }
cells() { # ROW C1 N -> N cells of that row from TMCR (four characters a cell)
    local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMCR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    l=$(sed 's/^[^|]*|//' <<< "$l"); echo "${l:$(( $2 * 4 )):$(( $3 * 4 ))}"
}
rep() { local i out=""; for (( i = 0; i < $2; i++ )); do out+="$1"; done; echo "$out"; }
cell_px() { # COL ROW -> CX CY the middle of that cell on screen (8 x 8 cells)
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 8 + 4) * CR_H / CV_H ))
}
stroke() { local x1 y1; cell_px "$1" "$2"; x1=$CX; y1=$CY; cell_px "$3" "$4"; drag "$x1" "$y1" "$CX" "$CY"; settle 0.8 "stroke"; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "a PETSCII layer"

# 1 white full blocks
key alt+F6; settle 0.4 "set 6"
for i in 1 2 3 4 5 6 7 8; do key F4; wait_for 0.15 "F4"; done
settle 0.5 "typed"
BLOCKS=$(rep A016 8)
ROW=$(cells 0 0 8)
[[ "$ROW" == "$BLOCKS" ]] && pass "row 0: eight white full blocks on blue" || fail "row 0 typed: [$ROW] (want $BLOCKS)"

# 2 the brush: $E6, FG white, BG light grey
code_xy 230; right_click "$CX" "$CY"; settle 0.5 "brush \$E6"
key Escape; wait_for 0.6 "edit done"; key b; settle 0.6 "brush tool"
sw_xy 1; click "$CX" "$CY"; settle 0.4 "FG white"
sw_xy 15; right_click "$CX" "$CY"; settle 0.4 "BG grey"
[[ "$P_BRUSH $P_FG $P_BG" == "230 1 15" ]] && pass "brush \$E6, FG 1, BG 15" || fail "brush / FG / BG: $P_BRUSH $P_FG $P_BG (want 230 1 15)"

# 3 + 5 the first stroke after the swatch clicks, white over the white blocks
stroke 0 0 7 0
WANT=$(rep E61F 8)
ROW=$(cells 0 0 8)
[[ "$ROW" == "$WANT" ]] && pass "white over white blocks: every cell \$E6 white on grey" || fail "row 0 after the stroke: [$ROW] (want $WANT)"
screenshot "textmode-paint-same-colour"

# 4 undo
key ctrl+z; settle 0.6 "undo"
ROW=$(cells 0 0 8)
[[ "$ROW" == "$BLOCKS" ]] && pass "Ctrl+Z: the blocks again" || fail "row 0 after undo: [$ROW]"

assert_no_crash
draw_quit
