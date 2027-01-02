#!/bin/bash
# =============================================================================
# textmode-convert.sh — QA test: CONVERT TO > ANSI / ASCII / PETSCII (R4-49,
# Rick 2026-12-08: "a ANSI converter, ASCII converter and PETSCII converter for
# DRAW though like ~/git/kaleidotron has - so then I could generate AI art, right
# click on the AI layer, convert to > ASCII, ANSI, PETSCII").
#
# A 320 x 192 picture (layer 1; 12 rows of 16 px cells exactly): rows 0-95 red |
# blue halves, 96-103 white over 104-111 black, 112-127 grey, 128-191 see-through.
#   1 the layer's right-click menu has CONVERT TO ANSI... / ASCII... / PETSCII...;
#     ANSI... opens the dialog on ANSI, 40 x 12 cells (the canvas / 8 x 16)
#   2 CONVERT: a new TEXTMODE layer above the picture, being edited: red / blue
#     full blocks, a white-over-black upper half block, a grey as a shade, the
#     see-through rows empty cells
#   3 Ctrl+Z (after Esc) takes the layer away; the picture stays
#   4 PETSCII (command palette): 40 x 25 cells of 8 x 8, one screen colour, the
#     C=64 palette; ASCII: printable characters in colour
#   5 the dialog's options: Tab steps the kind, Shift+wheel on COLUMNS / FIT,
#     the wheel on SATURATION / CONTRAST, middle-click resets, Esc cancels
#     (more of the dialog - sliders, the preview's zoom, presets:
#     textmode-convert-presets.sh)
#   6 9PX; 7 kaleidotron's controls (ROWS / sizes, AUTO HEIGHT, BLOCKS, CHARS, INVERT,
#     USE ONLY, PETSCII's PALETTE); 8 the preview's yellow line / BOTH / TEXT / SOURCE, preset < > / wheel, each kind's
#     own preset, BLOCKS locks, Image > CONVERT TO
#
# Dumps: <dump>.tconv (TCD open result kind cols rows gw gh bg ms sat con | TCS cells
# glyphs clear | TCK key value | TCC name x y w h dis), TMG / TMR / TMC / TMPAL / TMBG, LAYERN,
# LPMENU / LPMENUR.
# QA-TIMEOUT: 540
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"

info "=== CONVERT TO ANSI / ASCII / PETSCII ==="
TC_DIR="/tmp/draw-qa-tconv-$$"
mkdir -p "$TC_DIR"
magick -size 320x192 xc:none \
    -fill '#AA0000' -draw 'rectangle 0,0 159,95' -fill '#0000AA' -draw 'rectangle 160,0 319,95' \
    -fill '#FFFFFF' -draw 'rectangle 0,96 319,103' -fill '#000000' -draw 'rectangle 0,104 319,111' \
    -fill '#7F7F7F' -draw 'rectangle 0,112 319,127' "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }

tcs() { grep -m1 '^TCS ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; } # cells glyphs clear
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND G_ICE _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
tmc() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-; } # ch fg bg flags of the cell left of the cursor
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cell_click() { cv_read; click $(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )) $(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H )); wait_for 0.4 "cell $1,$2"; dk_park; dk_settle; }
nlayers() { grep -c '^LAYERN ' "$DK_DUMP"; }
geo() { read -r _ G_TOP G_ROW G_BOT <<< "$(grep -m1 '^LPGEO ' "$DK_DUMP")"; }
menu() { read -r _ M_OPEN M_THUMB M_X M_Y M_W M_N <<< "$(grep -m1 '^LPMENU ' "$DK_DUMP")"; }
mrow() { awk -v v="$1" '$1=="LPMENUR" && $3==v {print $4" "$5; exit}' "$DK_DUMP"; }
cmd() { # NAME: the command palette runs it
    local try ok=0
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "command palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
        dk_settle; grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { fail "no command palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "filtered"
    key Return; wait_for 1.5 "$1"
}

draw_quit; draw_settle
rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"
dk_begin
N0=$(nlayers)
cv_read
[[ "$CV_W $CV_H" == "320 192" ]] && pass "the picture: a 320 x 192 canvas ($N0 layer(s))" || fail "canvas $CV_W x $CV_H"

# 1 the layer menu
dk_p layers || fail "no layers panel in the dump"
geo
right_click $(( P_X + P_W / 2 )) $(( P_Y + G_TOP + G_ROW / 2 )); wait_for 0.6 "the layer menu"; dk_park; dk_settle; menu
if [[ -n "$(mrow 2830)" && -n "$(mrow 2831)" && -n "$(mrow 2832)" ]]; then
    pass "the layer menu: CONVERT TO ANSI... / ASCII... / PETSCII..."
    dk_lpmenu_show 2830; click $DK_MR_X $(( DK_MR_Y + DK_MR_H / 2 )); wait_for 1.5 "CONVERT TO ANSI"
else
    fail "the layer menu has no CONVERT TO rows ($(grep -c '^LPMENUR' "$DK_DUMP") rows)"; key Escape; wait_for 0.4 "menu closed"
    cmd "Convert to ANSI"
fi
[[ "$(tcd | cut -d' ' -f1,3-7)" == "1 0 40 12 8 16" ]] && pass "the dialog: ANSI, 40 x 12 cells of 8 x 16" || fail "dialog: TCD [$(tcd)]"
read -r S_N S_G S_C <<< "$(tcs)"
(( S_N == 480 && S_C == 160 && S_G >= 3 )) && pass "the preview's cells: 480, 160 see-through (rows 8-11), $S_G glyphs" || fail "preview: TCS [$(tcs)]"
screenshot "textmode-convert-ansi"
tcdis() { awk -v n="$1" '$1=="TCC" && $2==n {print $7; exit}' "$TC_F"; } # CONTROL: 1 = greyed
[[ "$(tcdis FIT)" == 1 ]] && pass "FIT THE PICTURE greyed: it fits" || fail "FIT dis [$(tcdis FIT)]"

# 2 CONVERT
tc_click CONVERT; wait_for 1.0 "converted"; dk_park; dk_settle; tg_read
[[ "$(tcd | cut -d' ' -f1-2)" == "0 1" ]] && pass "CONVERT: the dialog closed" || fail "convert: TCD [$(tcd)]"
(( $(nlayers) == N0 + 1 )) && pass "a new layer ($(grep '^LAYERN ' "$DK_DUMP" | grep -c 'ANSI') named ...ANSI)" || fail "layers: $(nlayers) (was $N0)"
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "40 12 8 16 1" ]] && pass "it is a TEXTMODE layer being edited: 40 x 12 ANSI" || fail "TMG: $(grep -m1 '^TMG ' "$DK_DUMP")"
R0=$(tr_row 0); R8=$(tr_row 8)
[[ "$R0" == "$(printf '#%.0s' {1..40})" ]] && pass "row 0: 40 block cells" || fail "row 0 [$R0]"
[[ "$R8" == "$(printf '.%.0s' {1..40})" ]] && pass "row 8 (see-through in the picture): empty cells" || fail "row 8 [$R8]"
cell_click 1 0
[[ "$(tmc)" == "219 4 4 0" ]] && pass "cell 0,0: a red (4) full block" || fail "cell 0,0: $(tmc)"
cell_click 21 0
[[ "$(tmc)" == "219 1 1 0" ]] && pass "cell 20,0: a blue (1) full block" || fail "cell 20,0: $(tmc)"
cell_click 1 6
[[ "$(tmc)" == "223 15 0 0" ]] && pass "cell 0,6: white over black, an upper half block" || fail "cell 0,6: $(tmc)"
cell_click 1 7
read -r S_CH S_FG S_BG _ <<< "$(tmc)" # (#7F7F7F: no EGA grey - a shade mixing two)
(( S_CH >= 176 && S_CH <= 178 && S_FG != S_BG )) && pass "cell 0,7: grey as a shade of two colours ($S_CH $S_FG on $S_BG)" || fail "cell 0,7: $(tmc)"
screenshot "textmode-convert-ansi-layer"
assert_no_crash

# 3 undo
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
(( $(nlayers) == N0 )) && pass "Ctrl+Z: the converted layer goes, the picture stays" || fail "undo: $(nlayers) layers (want $N0)"

# 4 PETSCII + ASCII from the command palette (the picture is the current layer again)
rm -f "$TC_F"
cmd "Convert to PETSCII"
[[ "$(tcd | cut -d' ' -f1,3-7)" == "1 2 40 24 8 8" ]] && pass "PETSCII: 40 x 24 cells of 8 x 8" || fail "petscii dialog: TCD [$(tcd)]"
screenshot "textmode-convert-petscii"
key Return; wait_for 1.5 "converted"; dk_park; dk_settle; tg_read
[[ "$G_KIND" == 2 && "$(grep -m1 '^TMBG ' "$DK_DUMP" | cut -d' ' -f2)" == 1 ]] && pass "a PETSCII layer, one screen colour (BG mode ONE)" || fail "petscii layer: TMG $(grep -m1 '^TMG ' "$DK_DUMP") TMBG $(grep -m1 '^TMBG ' "$DK_DUMP")"
[[ "$(grep -m1 '^TMPAL ' "$DK_DUMP" | cut -d' ' -f2-4)" == "16 000000 FFFFFF" ]] && pass "the C=64 palette" || fail "petscii palette: $(grep -m1 '^TMPAL ' "$DK_DUMP")"
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
rm -f "$TC_F"
cmd "Convert to ASCII"
[[ "$(tcd | cut -d' ' -f1,3)" == "1 1" ]] && pass "ASCII: the dialog" || fail "ascii dialog: TCD [$(tcd)]"
screenshot "textmode-convert-ascii"
key Return; wait_for 1.5 "converted"; dk_park; dk_settle; tg_read
[[ "$G_KIND" == 0 ]] && pass "an ASCII layer" || fail "ascii layer: $(grep -m1 '^TMG ' "$DK_DUMP")"
cell_click 1 0
read -r A_CH A_FG A_BG _ <<< "$(tmc)"
(( (A_FG == 4 || A_FG == 12) && A_BG == 0 && A_CH > 32 )) && pass "cell 0,0: a character ($A_CH) in red ($A_FG) on black" || fail "ascii cell 0,0: $(tmc)"
assert_no_crash

# 5 the options: Tab, COLUMNS +, FIT, Esc
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
N1=$(nlayers); rm -f "$TC_F"
cmd "Convert to ANSI"
key Tab; wait_for 0.6 "Tab"
[[ "$(tcd | cut -d' ' -f3)" == 1 ]] && pass "Tab: the next kind (ASCII)" || fail "tab: TCD [$(tcd)]"
key Tab; key Tab; wait_for 0.6 "Tab Tab"
[[ "$(tcd | cut -d' ' -f3)" == 3 ]] && pass "Tab: PETSCII, then UNICODE" || fail "tab to UNICODE: TCD [$(tcd)]"
key Tab; key Tab; key Tab; wait_for 0.6 "VT-52, ATASCII, ANSI again"
tck() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F"; } # KEY: its value x 100
read -r mx my <<< "$(tc_mid V:COLUMNS)"; shift_scroll_up "$mx" "$my"; wait_for 0.8 "Shift+wheel COLUMNS"
[[ "$(tcd | cut -d' ' -f4-5)" == "50 15" ]] && pass "Shift+wheel on COLUMNS: +10, 50 x 15 (the rows keep the shape)" || fail "shift+wheel cols: TCD [$(tcd)]"
tc_click FIT
[[ "$(tcd | cut -d' ' -f4-5)" == "40 12" ]] && pass "FIT: 40 x 12 again" || fail "fit: TCD [$(tcd)]"
[[ "$(tcd | cut -d' ' -f10-11)" == "0 0" ]] && pass "saturation / contrast start at 0 (as it is)" || fail "sat/con: TCD [$(tcd)]"
read -r mx my <<< "$(tc_mid S:SATURATION)"; scroll_up "$mx" "$my"; scroll_up "$mx" "$my"; wait_for 0.8 "wheel SATURATION"
read -r mx my <<< "$(tc_mid S:CONTRAST)"; shift_scroll_up "$mx" "$my"; wait_for 0.8 "Shift+wheel CONTRAST"
[[ "$(tcd | cut -d' ' -f10-11)" == "2 10" ]] && pass "the wheel: SATURATION +0.02 (two steps), CONTRAST +0.1 (Shift: ten)" || fail "wheel sat/con: TCD [$(tcd)]"
read -r mx my <<< "$(tc_mid S:SATURATION)"; middle_click "$mx" "$my"; wait_for 0.6 "middle-click"
read -r mx my <<< "$(tc_mid S:CONTRAST)"; middle_click "$mx" "$my"; wait_for 0.6 "middle-click"
[[ "$(tcd | cut -d' ' -f10-11)" == "0 0" ]] && pass "middle-click: back to 0" || fail "middle-click: TCD [$(tcd)]"
key Escape; wait_for 0.8 "cancelled"; dk_park; dk_settle
[[ "$(tcd | cut -d' ' -f1-2)" == "0 0" && $(nlayers) == "$N1" ]] && pass "Esc: no new layer" || fail "esc: TCD [$(tcd)] layers $(nlayers) (want $N1)"

# 6 [x] 9PX above the preview (Rick 2026-12-08: "can we have a [x] 9px font width in this too"):
#   TCN nine cellW; FIT counts 9 px cells (320 px: 35 columns, the rows keep the shape),
#   the preview is 9 px a cell, PETSCII has none, the layer is made with 9PX on
tcn() { grep -m1 '^TCN ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
N1=$(nlayers); rm -f "$TC_F"
cmd "Convert to ANSI"
[[ "$(tcn)" == "0 8" ]] && pass "9PX starts off (Settings: TEXTMODE_9PX FALSE), 8 px cells" || fail "9px start: TCN [$(tcn)]"
tc_click NINE
TCVW=$(grep -m1 '^TCV ' "$TC_F" | cut -d' ' -f8)
[[ "$(tcn)|$(tcd | cut -d' ' -f4-5)|$TCVW" == "1 9|35 12|315" ]] && pass "9PX on: 9 px cells, FIT 35 x 12, the preview 315 px wide" || fail "9px on: TCN [$(tcn)] TCD [$(tcd)] preview w $TCVW"
key Tab; key Tab; wait_for 0.6 "Tab Tab (PETSCII)"
[[ "$(tcd | cut -d' ' -f3)|$(tcn)" == "2|0 8" ]] && pass "PETSCII: no 9 px cells" || fail "petscii 9px: TCD [$(tcd)] TCN [$(tcn)]"
key Tab; key Tab; key Tab; key Tab; wait_for 0.6 "UNICODE, VT-52, ATASCII, ANSI"
[[ "$(tcd | cut -d' ' -f3)|$(tcn)" == "0|1 9" ]] && pass "back on ANSI: 9PX still on" || fail "ansi 9px kept: TCD [$(tcd)] TCN [$(tcn)]"
screenshot "textmode-convert-9px"
tc_click CONVERT; wait_for 1.0 "converted"; dk_park; dk_settle; tg_read
G_NINE=$(grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f9)
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_NINE" == "35 12 9 16 -1" ]] && pass "the layer: 35 x 12 cells of 9 x 16, 9PX on" || fail "9px layer: $(grep -m1 '^TMG ' "$DK_DUMP")"
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
(( $(nlayers) == N1 )) && pass "Ctrl+Z: the 9 px layer goes" || fail "9px undo: $(nlayers) layers (want $N1)"

# 7 kaleidotron's controls, ADDED (R4-64 / R4-65, Rick 2026-12-08: "i love what you have,
#   already, i just want to have more control. don't lose what we have but suplement it"):
#   ROWS + the grid sizes, column B's BLOCKS view (each block on / off + its USE), the
#   CHARS grid (NONE, one glyph, ALL), INVERT (swap FG / BG), ASCII's USE ONLY, PETSCII's
#   PALETTE (the layer gets it). TCM view allowed hex | TCG x y cw ch | TCO |only-hex
tcm() { grep -m1 '^TCM ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
tco() { grep -m1 '^TCO ' "$TC_F" 2>/dev/null | sed 's/^TCO |//'; }
N1=$(nlayers); rm -f "$TC_F"
cmd "Convert to ANSI"
[[ "$(tcn)" == "1 9" ]] && tc_click NINE # (9PX from section 6: off again, 8 px cells)
[[ "$(tcd | cut -d' ' -f4-5)" == "40 12" ]] && pass "ANSI: FIT 40 x 12 (9PX off)" || fail "added: start TCD [$(tcd)]"
tc_click G:80X25
[[ "$(tcd | cut -d' ' -f4-5)|$(tck ROWS)" == "80 25|2500" ]] && pass "the 80X25 chip: 80 x 25 cells, ROWS 25" || fail "80x25 chip: TCD [$(tcd)] ROWS [$(tck ROWS)]"
# MAINTAIN ASPECT (Rick 2026-12-25: 80x50 with the 8x16 font came out squished): 320 x 192 is 80 x 24 cells of the 80 x 50
tc_click G:80X50; screenshot "conv-aspect-on"; CL1=$(tcs | cut -d' ' -f3); tc_click ASPECT; screenshot "conv-aspect-off"; CL2=$(tcs | cut -d' ' -f3)
[[ "$(tcd | cut -d' ' -f4-5)" == "80 50" ]] && (( CL1 >= 80 * 26 && CL2 < 80 * 26 )) && pass "MAINTAIN ASPECT: 80 x 50, $CL1 clear cells round the picture; off: stretched, $CL2" || fail "aspect: TCD [$(tcd)] clear on $CL1 off $CL2"
tc_click ASPECT; is_on=$(tcs | cut -d' ' -f3); [[ "$is_on" == "$CL1" ]] && pass "on again" || fail "aspect on again: $is_on, was $CL1"
tc_click G:80X25
tc_click FIT
[[ "$(tcd | cut -d' ' -f4-5)" == "80 24" ]] && pass "AUTO HEIGHT: FIT keeps the 80 columns, the rows the picture's shape (24)" || fail "autoh fit: TCD [$(tcd)] (want 80 24)"
tc_click FIT
[[ "$(tcd | cut -d' ' -f4-5)" == "40 12" ]] && pass "FIT again: the canvas, 40 x 12" || fail "fit again: TCD [$(tcd)]"
read -r mx my <<< "$(tc_mid V:ROWS)"; shift_scroll_up "$mx" "$my"; wait_for 0.8 "Shift+wheel ROWS"
[[ "$(tcd | cut -d' ' -f4-5)" == "73 22" ]] && pass "ROWS alone (+10: 22): the columns keep the picture's shape (73)" || fail "rows alone: TCD [$(tcd)]"
read -r mx my <<< "$(tc_mid S:ROWS)"; middle_click "$mx" "$my"; wait_for 0.6 "middle-click ROWS"
[[ "$(tcd | cut -d' ' -f4-5)|$(tck ROWS)" == "40 12|1200" ]] && pass "middle-click ROWS: FIT again, 40 x 12" || fail "rows reset: TCD [$(tcd)] ROWS [$(tck ROWS)]"
GL0=$(tcs | cut -d' ' -f2)
tc_click W:1
[[ "$(tcm | cut -d' ' -f1)" == 1 && -n "$(tcdis BK:SQUARE)" && -n "$(tcdis S:USE_RT)" ]] && pass "BLOCKS: each block's checkbox and USE slider" || fail "blocks view: TCM [$(tcm)]"
screenshot "textmode-convert-blocks"
tc_click BK:HALVES
[[ "$(tck HALVES)|$(tcdis BK:HB_UP)|$(tcdis S:USE_UP)" == "0|1|1" ]] && pass "HALF BLOCKS off: the four halves greyed (the same option as column A's)" || fail "halves off: HALVES [$(tck HALVES)] dis [$(tcdis BK:HB_UP) $(tcdis S:USE_UP)]"
tc_click BK:HALVES
tc_click BK:HB_DN
[[ "$(tck HB_DN)|$(tcdis S:USE_DN)" == "0|1" ]] && pass "LOWER off: its USE greyed" || fail "hb_dn off: [$(tck HB_DN)] dis [$(tcdis S:USE_DN)]"
read -r mx my <<< "$(tc_mid S:USE_DARK)"; scroll_up "$mx" "$my"; wait_for 0.8 "wheel USE_DARK"
[[ "$(tck USE_DARK)" == 55 ]] && pass "the wheel on DARK's USE: 50% -> 55%" || fail "use_dark: [$(tck USE_DARK)]"
tc_click BRESET
[[ "$(tck HB_DN)|$(tck USE_DARK)|$(tcs | cut -d' ' -f2)" == "-100|50|$GL0" ]] && pass "RESET: every block on at 50%, the result as before ($GL0 glyphs)" || fail "blocks reset: HB_DN [$(tck HB_DN)] USE_DARK [$(tck USE_DARK)] glyphs [$(tcs)] (want $GL0)"
tc_click SWAP
[[ "$(tck SWAP)" == -100 ]] && pass "INVERT (SWAP FG / BG) on" || fail "swap: [$(tck SWAP)]"
tc_click SWAP
tc_click W:2
read -r _ PG_X PG_Y PG_W PG_H <<< "$(grep -m1 '^TCG ' "$TC_F")"
[[ "$(tcm | cut -d' ' -f1-2)" == "2 256" && -n "$PG_H" ]] && pass "CHARS: the grid, every character allowed" || fail "chars view: TCM [$(tcm)] TCG [$PG_X $PG_Y $PG_W $PG_H]"
screenshot "textmode-convert-chars"
gn() { sed -n 's/^TCGN |//p' "$TC_F" | tr -d '\r'; } # why letters picked in the grid are not used
[[ "$(tck GLYPHS)" == 0 && "$(gn)" == "ALL GLYPHS IS 0%: ONLY BLOCKS"* ]] && pass "ALL GLYPHS at 0%: said over the grid" || fail "the note at $(tck GLYPHS): '$(gn)'"
read -r mx my <<< "$(tc_mid S:GLYPHS)"; scroll_up "$mx" "$my"; wait_for 0.8 "ALL GLYPHS up"
[[ "$(tck GLYPHS)" -gt 0 && -z "$(gn)" ]] && pass "ALL GLYPHS at $(tck GLYPHS)%: no note" || fail "the note at $(tck GLYPHS): '$(gn)'"
scroll_down "$mx" "$my"; wait_for 0.8 "ALL GLYPHS back"; [[ "$(tck GLYPHS)" == 0 ]] || fail "ALL GLYPHS: $(tck GLYPHS), wanted 0 again"
tc_click PK:NONE
[[ "$(tcm | cut -d' ' -f2)" == 0 && "$(tcs | cut -d' ' -f2)" == 1 ]] && pass "NONE: no characters - every cell a space" || fail "none: TCM [$(tcm)] TCS [$(tcs)]"
read -r _ PG_X PG_Y PG_W PG_H <<< "$(grep -m1 '^TCG ' "$TC_F")" # (NONE may have scrolled the column)
click $(( PG_X + 11 * PG_W + PG_W / 2 )) $(( PG_Y + 13 * PG_H + PG_H / 2 )); wait_for 0.8 "click code 219 on the grid"
M_HEX=$(tcm | cut -d' ' -f3)
[[ "$(tcm | cut -d' ' -f2)|${M_HEX:54:1}" == "1|1" ]] && pass "a click on the grid: the full block (219) allowed" || fail "grid click: TCM [$(tcm)]"
GL=$(tcs | cut -d' ' -f2); (( GL >= 1 && GL <= 2 )) && pass "the result: full blocks / spaces only ($GL glyphs)" || fail "219 only: TCS [$(tcs)]"
tc_click PK:ALL
[[ "$(tcm | cut -d' ' -f2)|$(tcs | cut -d' ' -f2)" == "256|$GL0" ]] && pass "ALL: every character, the result as before" || fail "all: TCM [$(tcm)] TCS [$(tcs)] (want $GL0 glyphs)"
key Tab; wait_for 0.6 "Tab (ASCII)"
[[ "$(tcdis W:1)" == 1 ]] && pass "ASCII: BLOCKS is ANSI's (greyed)" || fail "ascii W:1 dis [$(tcdis W:1)]"
tc_click ONLY; wait_for 0.3 "the field"
type_text "#."; wait_for 0.3 "typed"; key Tab; wait_for 1.0 "USE ONLY"
[[ "$(tco)|$(tcdis A:BLOCKS)" == "232E|1" ]] && pass "USE ONLY '#.': kept, the character sets greyed" || fail "use only: TCO [$(tco)] A:BLOCKS dis [$(tcdis A:BLOCKS)]"
GL=$(tcs | cut -d' ' -f2); (( GL >= 1 && GL <= 3 )) && pass "the result: '#', '.' and spaces ($GL glyphs)" || fail "use only result: TCS [$(tcs)]"
tc_click ONLYX
[[ -z "$(tco)" ]] && pass "CLEAR: the sets again" || fail "clear: TCO [$(tco)]"
key Tab; wait_for 0.6 "Tab (PETSCII)"
tc_click G:40X25
tc_click PL:1
[[ "$(tcd | cut -d' ' -f3-5)|$(tck PALETTE)" == "2 40 25|100" ]] && pass "PETSCII: 40X25, the PEPTO palette" || fail "petscii pepto: TCD [$(tcd)] PALETTE [$(tck PALETTE)]"
screenshot "textmode-convert-petscii-pepto"
tc_click CONVERT; wait_for 1.5 "converted"; dk_park; dk_settle; tg_read
[[ "$G_COLS $G_ROWS|$(grep -m1 '^TMPAL ' "$DK_DUMP" | cut -d' ' -f2-5)" == "40 25|16 000000 FFFFFF 67372D" ]] && pass "the layer: 40 x 25 in PEPTO's colours" || fail "pepto layer: TMG $(grep -m1 '^TMG ' "$DK_DUMP") TMPAL $(grep -m1 '^TMPAL ' "$DK_DUMP")"
key Escape; wait_for 0.5 "editing ends"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
(( $(nlayers) == N1 )) && pass "Ctrl+Z: the PETSCII layer goes" || fail "pepto undo: $(nlayers) layers (want $N1)"
assert_no_crash

# 8 round 4s (Rick 2026-12-08 evening): the source beside the text in the preview, the preset < > and the
#   wheel on it, each kind its own preset (an ASCII one never shows for ANSI), AUTO HEIGHT
#   off, the BLOCKS locks (a preset leaves a locked block as it is), Image > CONVERT TO
#   (greyed on a TEXTMODE layer). TCV ... split wB wA | TCP mod |name | TCLK 9 x 0/1 | MENUX greyed ids
tcv() { grep -m1 '^TCV ' "$TC_F" 2>/dev/null | cut -d' ' -f10-12; }
tcp() { grep -m1 '^TCP ' "$TC_F" 2>/dev/null | sed 's/^TCP [-0-9]* |//'; }
tclk() { grep -m1 '^TCLK ' "$TC_F" 2>/dev/null | cut -d' ' -f2; }
pkey() { local v; v=$(grep -m1 "^$2=" "$DRAW_ROOT/ASSETS/PRESETS/CONVERT/ANSI/$1.tcp" | cut -d= -f2 | tr -d '\r'); awk -v v="$v" 'BEGIN{printf "%d", v * 100}'; } # PRESET KEY: x 100
N1=$(nlayers); rm -f "$TC_F"
cmd "Convert to ANSI"
read -r SP WB WA <<< "$(tcv)"
(( SP == 50 && WB > 0 && WA > 0 && WB - WA <= 1 && WA - WB <= 1 )) && pass "the preview starts with the yellow line half way: source $WB px, text $WA px" || fail "line start: TCV [$(tcv)]"
read -r PV_X PV_Y PV_W PV_H <<< "$(grep -m1 '^TCC PV ' "$TC_F" | cut -d' ' -f3-6)"
drag $(( PV_X + PV_W / 2 )) $(( PV_Y + PV_H / 3 )) $(( PV_X + PV_W / 4 )) $(( PV_Y + PV_H / 3 )); wait_for 0.6 "the line dragged"; read -r SP WB WA <<< "$(tcv)"
(( SP >= 74 && SP <= 76 && WA > WB * 2 )) && pass "the line dragged to a quarter: source $WB px, text $WA px" || fail "line dragged: TCV [$(tcv)]"
screenshot "textmode-convert-line"
tc_click VW:3; read -r SP WB WA <<< "$(tcv)"
[[ "$WA" == 0 && "$WB" -gt 0 ]] && pass "SOURCE: all source ($WB px)" || fail "source: TCV [$(tcv)]"
tc_click VW:1; read -r SP WB WA <<< "$(tcv)"
[[ "$SP" == 50 && "$WB" -gt 0 && "$WA" -gt 0 ]] && pass "BOTH: side by side ($WB | $WA px)" || fail "split 50: TCV [$(tcv)]"
screenshot "textmode-convert-split"
tc_click VW:2; read -r SP WB WA <<< "$(tcv)"
[[ "$WB" == 0 && "$WA" -gt 0 ]] && pass "TEXT: all text" || fail "text: TCV [$(tcv)]"
tc_click VW:0; read -r mx my <<< "$(tc_mid PV)"; middle_click "$mx" "$my"; wait_for 0.6 "middle-click"; read -r SP WB WA <<< "$(tcv)"
[[ "$SP" == 50 ]] && pass "YELLOW LINE, middle-click: half way again" || fail "line back: TCV [$(tcv)]"
tc_click AUTOH
tc_click G:80X25; tc_click FIT
[[ "$(tcd | cut -d' ' -f4-5)" == "40 12" ]] && pass "AUTO HEIGHT off: FIT is the canvas fit at once" || fail "autoh off fit: TCD [$(tcd)]"
tc_click AUTOH
tc_click P:NEXT; P1=$(tcp)
tc_click P:NEXT; P2=$(tcp)
[[ -n "$P1" && -n "$P2" && "$P1" != "$P2" ]] && pass "> : the next preset ($P1, then $P2)" || fail "next: [$P1] [$P2]"
tc_click P:PREV
[[ "$(tcp)" == "$P1" ]] && pass "< : back to $P1" || fail "prev: [$(tcp)] (want $P1)"
read -r mx my <<< "$(tc_mid P:LIST)"; scroll_down "$mx" "$my"; wait_for 0.8 "wheel down on the preset"
[[ "$(tcp)" == "$P2" ]] && pass "the wheel on the preset: the next one ($P2)" || fail "preset wheel: [$(tcp)] (want $P2)"
# the locks
tc_click W:1
[[ "$(tclk)" == 000000000 && -n "$(tcdis LK:2)" ]] && pass "BLOCKS: a lock per block, none locked" || fail "locks: TCLK [$(tclk)] LK:2 [$(tcdis LK:2)]"
[[ "$(tcdis LK:NONE)" == 1 ]] && pass "UNLOCK ALL greyed (nothing locked)" || fail "unlock all dis [$(tcdis LK:NONE)]"
read -r mx my <<< "$(tc_mid S:USE_DARK)"; scroll_up "$mx" "$my"; wait_for 0.6 "wheel USE_DARK"
tc_click BK:DARK
tc_click BK:HB_UP
tc_click LK:2
[[ "$(tclk)|$(tck DARK)|$(tck USE_DARK)|$(tcdis LK:NONE)" == "001000000|0|55|0" ]] && pass "DARK off at 55%, locked" || fail "lock dark: TCLK [$(tclk)] DARK [$(tck DARK)] USE [$(tck USE_DARK)]"
screenshot "textmode-convert-locks"
tc_click P:NEXT; P3=$(tcp)
[[ "$(tck DARK)|$(tck USE_DARK)|$(tck HB_UP)" == "0|55|-100" ]] && pass "preset $P3: DARK kept (locked), UPPER back on (not locked)" || fail "lock kept: DARK [$(tck DARK)] USE [$(tck USE_DARK)] HB_UP [$(tck HB_UP)] ($P3)"
tc_click LK:NONE
tc_click P:PREV; P4=$(tcp)
[[ "$(tclk)|$(tck DARK)|$(tck USE_DARK)" == "000000000|$(pkey "$P4" DARK)|$(pkey "$P4" USE_DARK)" ]] && pass "UNLOCK ALL: preset $P4 sets DARK again" || fail "unlocked: TCLK [$(tclk)] DARK [$(tck DARK)] USE [$(tck USE_DARK)] ($P4: $(pkey "$P4" DARK) $(pkey "$P4" USE_DARK))"
tc_click LK:2
key Escape; wait_for 0.8 "cancelled"; dk_park; dk_settle
# each kind its own preset
rm -f "$TC_F"; cmd "Convert to ASCII"
[[ "$(tcd | cut -d' ' -f3)" == 1 && "$(tcp)" != "$P4" ]] && pass "ASCII: not the ANSI preset ([$(tcp)])" || fail "ascii preset: kind [$(tcd | cut -d' ' -f3)] TCP [$(tcp)]"
tc_click P:NEXT; A1=$(tcp)
key Escape; wait_for 0.8 "cancelled"; dk_park; dk_settle
rm -f "$TC_F"; cmd "Convert to ANSI"
[[ "$(tcp)|$(tclk)" == "$P4|001000000" ]] && pass "ANSI again: its own last preset ($P4, not ASCII's $A1), the lock kept" || fail "ansi preset back: TCP [$(tcp)] TCLK [$(tclk)] (want $P4)"
tc_click W:1; tc_click LK:NONE
key Escape; wait_for 0.8 "cancelled"; dk_park; dk_settle
# Image > CONVERT TO
img_menu() { # -> IM_IDS IM_GREY (the Image menu open)
    local ix iw; read -r _ _ ix iw <<< "$(grep -m1 '^MROOT image ' "$DK_DUMP")"
    click $(( ix + iw / 2 )) 6; wait_for 0.6 "image menu"; dk_settle
    IM_IDS=" $(grep -m1 '^MENUI' "$DK_DUMP" | cut -d' ' -f2-) "; IM_GREY=" $(grep -m1 '^MENUX' "$DK_DUMP" | cut -d' ' -f2-) "
}
img_row() { # ID: click its row in the open Image menu
    local mx my mw mh rowy id; read -r _ mx my mw mh <<< "$(grep -m1 '^MENU ' "$DK_DUMP")"; rowy=$(( my + 2 ))
    for id in $IM_IDS; do
        if [[ "$id" == 0 ]]; then rowy=$(( rowy + 5 )); continue; fi
        [[ "$id" == "$1" ]] && { click $(( mx + mw / 2 )) $(( rowy + 6 )); return 0; }
        rowy=$(( rowy + 12 ))
    done
    return 1
}
img_menu
if [[ "$IM_IDS" == *" 0 2830 2831 2832 "* && "$IM_GREY" != *" 2830 "* ]]; then pass "Image menu: --- CONVERT TO ANSI / ASCII / PETSCII, lit on a picture"; else fail "image menu: MENUI [$IM_IDS] MENUX [$IM_GREY]"; fi
rm -f "$TC_F"
img_row 2831 && wait_for 1.5 "Image > CONVERT TO ASCII" || { fail "no 2831 row"; key Escape; }
[[ "$(tcd | cut -d' ' -f1,3)" == "1 1" ]] && pass "Image > CONVERT TO ASCII...: the dialog on ASCII" || fail "image menu ascii: TCD [$(tcd)]"
key Tab; key Tab; key Tab; wait_for 0.6 "Tab x 3 (ANSI)"
tc_click CONVERT; wait_for 1.5 "converted"; dk_park; dk_settle
key Escape; wait_for 0.5 "editing ends"; dk_park; dk_settle
img_menu
if [[ "$IM_GREY" == *" 2830 2831 2832 "* ]]; then pass "on the TEXTMODE layer: CONVERT TO greyed"; else fail "image menu on textmode: MENUX [$IM_GREY]"; fi
screenshot "textmode-convert-image-menu"
key Escape; wait_for 0.5 "menu closed"; dk_park; key ctrl+z; wait_for 1.0 "undo"; dk_park; dk_settle
(( $(nlayers) == N1 )) && pass "Ctrl+Z: the layer goes" || fail "image menu undo: $(nlayers) layers (want $N1)"
assert_no_crash

assert_no_crash
assert_window_exists
rm -rf "${TC_DIR:?}"
info "=== CONVERT TO done ==="
