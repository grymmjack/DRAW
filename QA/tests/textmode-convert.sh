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
#
# Dumps: <dump>.tconv (TCD open result kind cols rows gw gh bg ms sat con | TCS cells
# glyphs clear | TCK key value | TCC name x y w h dis), TMG / TMR / TMC / TMPAL / TMBG, LAYERN,
# LPMENU / LPMENUR.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== CONVERT TO ANSI / ASCII / PETSCII ==="
TC_DIR="/tmp/draw-qa-tconv-$$"
mkdir -p "$TC_DIR"
magick -size 320x192 xc:none \
    -fill '#AA0000' -draw 'rectangle 0,0 159,95' -fill '#0000AA' -draw 'rectangle 160,0 319,95' \
    -fill '#FFFFFF' -draw 'rectangle 0,96 319,103' -fill '#000000' -draw 'rectangle 0,104 319,111' \
    -fill '#7F7F7F' -draw 'rectangle 0,112 319,127' "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }

TC_F="$DK_DUMP.tconv"
tcd() { grep -m1 '^TCD ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; } # open result kind cols rows gw gh bg ms
tcs() { grep -m1 '^TCS ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; } # cells glyphs clear
tc_click() { # CONTROL
    local l x y w h; l=$(grep -m1 "^TCC $1 " "$TC_F" 2>/dev/null) || { fail "CONVERT: no control $1"; return 1; }
    read -r _ _ x y w h _ <<< "$l"; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.6 "click $1"
}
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
    read -r ry rh <<< "$(mrow 2830)"; click $(( M_X + M_W / 2 )) $(( ry + rh / 2 )); wait_for 1.5 "CONVERT TO ANSI"
else
    fail "the layer menu has no CONVERT TO rows ($(grep -c '^LPMENUR' "$DK_DUMP") rows)"; key Escape; wait_for 0.4 "menu closed"
    cmd "Convert to ANSI"
fi
[[ "$(tcd | cut -d' ' -f1,3-7)" == "1 0 40 12 8 16" ]] && pass "the dialog: ANSI, 40 x 12 cells of 8 x 16" || fail "dialog: TCD [$(tcd)]"
read -r S_N S_G S_C <<< "$(tcs)"
(( S_N == 480 && S_C == 160 && S_G >= 3 )) && pass "the preview's cells: 480, 160 see-through (rows 8-11), $S_G glyphs" || fail "preview: TCS [$(tcs)]"
screenshot "textmode-convert-ansi"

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
tc_mid() { local l x y w h; l=$(grep -m1 "^TCC $1 " "$TC_F" 2>/dev/null) || { fail "CONVERT: no control $1"; return 1; }; read -r _ _ x y w h _ <<< "$l"; echo "$(( x + w / 2 )) $(( y + h / 2 ))"; }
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
assert_no_crash
assert_window_exists
rm -rf "${TC_DIR:?}"
info "=== CONVERT TO done ==="
