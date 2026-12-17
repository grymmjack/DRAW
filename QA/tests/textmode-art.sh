#!/bin/bash
# =============================================================================
# textmode-art.sh — QA test: TEXTMODE ART, free-cursor cell editing in the Text
# tool (PLANS/TEXTMODE-ART.md; TOOLS/TEXTMODE*, GUI/TEXTMODE-BAR).
# Split 2026-12-16 (one 700 s test, past its 1100 s timeout on Windows): this file = the
# bar, entering, the free cursor; textmode-art-edit / -sessions / -files the rest.
#
#   - the Text bar: [TEXTMODE] + the kind always; CANVAS / FONT / IMPORT /
#     EXPORT / ICE COLOR / 9PX / EDIT SAUCE only while it is on; the lists
#
# Dump (the dock dump): TMB on kind canvas fontSel ice nine dd editSlot;
# TMBC id x y w (bar units = viewport px at Auto); TMBDD x y w h; TMG slot cols
# rows cellW cellH kind ice nine curCol curRow |font.
# QA-TIMEOUT: 400
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-art-lib.sh"


info "=== TEXTMODE ART ==="
dk_begin

# --- the Text bar's TEXTMODE controls ------------------------------------------------
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
[[ "$TM_ON $TM_KIND" == "0 1" ]] && pass "off, kind ANSI to start" || fail "start: TMB $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$(tm_shown 1 2 3 4 5 6 7 8 9)" == "1 2" ]] && pass "off: only [TEXTMODE] and the kind" || fail "off shows: $(tm_shown 1 2 3 4 5 6 7 8 9)"
screenshot "textmode-bar-off"
tm_click 1
(( TM_ON == -1 )) && pass "[TEXTMODE] turns it on" || fail "toggle: on=$TM_ON"
[[ "$(tm_shown 1 2 3 4 5 6 7 8 9)" == "1 2 3 4 5 6 7 8 9" ]] && pass "on: every control (ANSI shows ICE COLOR)" || fail "on shows: $(tm_shown 1 2 3 4 5 6 7 8 9)"
[[ "$TM_CANVAS $TM_FONTSEL" == "0 0" ]] && pass "80X25, _FONT 16" || fail "canvas/font: $TM_CANVAS $TM_FONTSEL"
screenshot "textmode-bar-on"
tm_pick 2 2
[[ "$TM_KIND $TM_CANVAS $TM_FONTSEL" == "2 2 2" ]] && pass "kind PETSCII: 40X25, the PETSCII font" || fail "PETSCII: kind $TM_KIND canvas $TM_CANVAS font $TM_FONTSEL"
[[ "$(tm_shown 7 8)" == "" ]] && pass "PETSCII: no ICE COLOR, no 9PX" || fail "PETSCII shows: $(tm_shown 7 8)"
tm_pick 2 1
[[ "$TM_KIND $TM_CANVAS $TM_FONTSEL" == "1 0 0" ]] && pass "back to ANSI: 80X25, _FONT 16" || fail "ANSI again: kind $TM_KIND canvas $TM_CANVAS font $TM_FONTSEL"
tm_pick 3 1
[[ "$TM_CANVAS $TM_FONTSEL" == "1 1" ]] && pass "CANVAS list: 80X50 brings _FONT 8" || fail "canvas pick: canvas $TM_CANVAS font $TM_FONTSEL"
tm_click 3; screenshot "textmode-bar-canvas-list"
(( TM_DD == 3 )) && pass "the CANVAS list opens" || fail "dd $TM_DD"
key Escape; wait_for 0.3 "close"; dk_park; dk_settle; tm_read
tm_click 3; tm_click 3
(( TM_DD == 0 )) && pass "a second click closes the list" || fail "dd after 2nd click $TM_DD"
tm_pick 4 1
(( TM_FONTSEL == 1 )) && pass "FONT list: _FONT 8" || fail "font pick: $TM_FONTSEL"
tm_click 7; tm_click 8
[[ "$TM_ICE $TM_NINE" == "-1 -1" ]] && pass "ICE COLOR + 9PX toggle on" || fail "ice/9px: $TM_ICE $TM_NINE"
tm_click 7; tm_click 8
tm_pick 3 0; tm_pick 4 0
screenshot "textmode-bar-set"

# --- entering TEXTMODE: a click makes a TEXTMODE layer, the canvas fits its grid ----------
cv_click 20 20
(( TM_SLOT > 0 )) && pass "a click with TEXTMODE on makes a TEXTMODE layer (slot $TM_SLOT)" || fail "no TEXTMODE layer: $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$G_COLS $G_ROWS $G_CW $G_CH" == "80 25 8 16" ]] && pass "80 x 25 cells of 8 x 16" || fail "grid: $G_COLS x $G_ROWS cells $G_CW x $G_CH"
[[ "$CV_W $CV_H" == "640 400" ]] && pass "the canvas fits it: 640 x 400" || fail "canvas $CV_W x $CV_H"
cell_click 10 5
[[ "$G_CC $G_CR" == "10 5" ]] && pass "a click puts the cursor on its cell (10, 5)" || fail "cursor $G_CC,$G_CR"
cell_click 70 1
[[ "$G_CC $G_CR" == "70 1" ]] && pass "... another (70, 1)" || fail "cursor $G_CC,$G_CR"
screenshot "textmode-grid-cursor"
tm_pick 3 2
[[ "$G_COLS $G_ROWS $CV_W $CV_H $G_CC $G_CR" == "40 25 320 400 39 1" ]] && pass "CANVAS 40X25: the grid, the canvas 320 x 400, the cursor kept in (39, 1)" || fail "40x25: grid $G_COLS x $G_ROWS canvas $CV_W x $CV_H cursor $G_CC,$G_CR"
tm_pick 4 1
[[ "$G_CH $CV_W $CV_H" == "8 320 200" ]] && pass "FONT _FONT 8: 8 px rows, the canvas 320 x 200" || fail "_FONT 8: cell h $G_CH canvas $CV_W x $CV_H"
tm_click 8
[[ "$G_NINE $G_CW $CV_W" == "-1 9 360" ]] && pass "9PX: 9 px cells, the canvas 360 wide" || fail "9px: nine $G_NINE cell w $G_CW canvas w $CV_W"
tm_click 8; tm_pick 3 0; tm_pick 4 0
[[ "$G_COLS $G_ROWS $G_CW $G_CH $CV_W $CV_H" == "80 25 8 16 640 400" ]] && pass "back to 80 x 25 of 8 x 16, 640 x 400" || fail "back: $G_COLS x $G_ROWS $G_CW x $G_CH canvas $CV_W x $CV_H"
tm_pick 3 1
[[ "$G_COLS $G_ROWS $G_CW $G_CH $CV_W $CV_H $TM_FONTSEL" == "80 50 8 8 640 400 1" ]] && pass "CANVAS 80X50 on the layer: _FONT 8, 80 x 50 cells of 8 x 8, 640 x 400" || fail "80x50: $G_COLS x $G_ROWS $G_CW x $G_CH canvas $CV_W x $CV_H font $TM_FONTSEL"
tbf_read
[[ "$BF_NAME" == "QB64 8x8" ]] && pass "... the Text bar's font list shows it (QB64 8x8)" || fail "font list after 80X50: [$BF_NAME]"
cg_read
[[ "$CG_W $CG_H" == "8 8" ]] && pass "... the character grid: 8 x 8 cells" || fail "character grid after 80X50 _FONT 8: $CG_W x $CG_H"
# a font shift that resizes the canvas zooms it to 100 % (Rick 2026-12-07: a zoom kept from the
# old size scales the cells unevenly) - CANVR is the canvas on screen in viewport px
tm_pick 4 0
[[ "$G_CH $CV_W $CV_H $CR_W" == "16 640 800 640" ]] && pass "80X50 + _FONT 16: 640 x 800 at 100 %" || fail "80x50 _FONT 16: cell h $G_CH canvas $CV_W x $CV_H on screen $CR_W wide"
read -r _ _ _ TB_Y _ TB_H _ <<< "$(grep -m1 '^TEXTBAR ' "$DK_DUMP")" # (- 1: the view starts on the bar's edge row, as a fit's does)
(( CR_Y >= TB_Y + TB_H - 1 )) && pass "... its top shows below the Text bar (canvas y $CR_Y, bar ends $(( TB_Y + TB_H )))" || fail "640 x 800 at 100 %: canvas top $CR_Y under the Text bar (ends $(( TB_Y + TB_H )))"
cg_read
[[ "$CG_W $CG_H" == "8 16" ]] && pass "... the character grid follows the font: 8 x 16 (Rick 2026-12-07: it stayed 8 x 8)" || fail "character grid after _FONT 16: $CG_W x $CG_H"
screenshot "textmode-80x50-font16"
tm_pick 4 1
tm_pick 3 0
[[ "$G_COLS $G_ROWS $G_CW $G_CH $CV_W $CV_H $TM_FONTSEL" == "80 25 8 16 640 400 0" ]] && pass "CANVAS 80X25: _FONT 16 again, 80 x 25 of 8 x 16" || fail "80x25: $G_COLS x $G_ROWS $G_CW x $G_CH canvas $CV_W x $CV_H font $TM_FONTSEL"
# a fixed-cell font off the Text bar's own font list becomes the layer's font
tbf_read; BF_N=0
while (( BF_N < 80 )); do
    scroll_down $(( BF_X + 8 )) $(( BF_Y + 6 )); dk_settle; tbf_read; BF_N=$(( BF_N + 1 ))
    [[ "$BF_FITS" == "-1" && "$BF_NAME" != "QB64 8x16" ]] && break # (the first one that fits: one undo step)
done
# (TEXTMODE on: the wheel steps only through fonts it can use, so the first step is one)
(( BF_N == 1 )) && pass "the wheel on the font list skips fonts TEXTMODE can't use (one step to $BF_NAME)" || info "(the wheel took $BF_N steps to a fixed-cell font: TheDraw / C=64 fonts between?)"
dk_park; dk_settle; tm_read; TMGF=$(grep -m1 '^TMG ' "$DK_DUMP" | sed 's/^[^|]*|//')
BF_SEL=-1; [[ "$BF_NAME" == "QB64 8x8" ]] && BF_SEL=1; [[ "$BF_NAME" == PETSCII* ]] && BF_SEL=2
[[ "$BF_FITS" == "-1" && "$TMGF" == "$BF_NAME" && "$TM_FONTSEL" == "$BF_SEL" ]] && pass "a font off the font list ($BF_NAME, $BF_N wheel steps) is the layer's font, $G_CW x $G_CH cells" || fail "font list pick: [$BF_NAME] fits $BF_FITS layer [$TMGF] fontSel $TM_FONTSEL"
screenshot "textmode-font-list-pick"
tkey ctrl+z; TMGF=$(grep -m1 '^TMG ' "$DK_DUMP" | sed 's/^[^|]*|//')
[[ "$TMGF $G_CW $G_CH" == "QB64 8x16 8 16" ]] && pass "Ctrl+Z: back to QB64 8x16" || fail "undo font: [$TMGF] $G_CW x $G_CH"
tbf_read
[[ "$BF_NAME" == "QB64 8x16" ]] && pass "... and the font list follows the undo (Rick 2026-12-08: they need to match)" || fail "font list after undo: [$BF_NAME]"
tm_pick 4 0; tbf_read
[[ "$BF_NAME" == "QB64 8x16" ]] && pass "FONT _FONT 16: the font list follows" || fail "font list after _FONT 16: [$BF_NAME]"

# --- the free cursor: typing overwrites, arrows / keys go anywhere -------------------------
cell_click 2 1
ttype "HELLO"
R1=$(tr_row 1)
[[ "${R1:0:8}" == "..HELLO." && "$G_CC $G_CR" == "7 1" ]] && pass "typing fills cells from the cursor and steps right" || fail "row 1 [${R1:0:12}] cursor $G_CC,$G_CR"
read -r _ _ _ C_CH C_FG C_BG C_FL <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"
[[ "$C_CH $C_FG $C_FL" == "79 15 1" ]] && pass "the cell holds O in the FG (15), its BG clear (QA's BG is transparent)" || fail "TMC: $(grep -m1 '^TMC ' "$DK_DUMP")"
tkey Left; tkey Left; ttype "Y"
[[ "$(tr_row 1 | cut -c1-8)" == "..HELYO." ]] && pass "typing over a cell replaces it (no insert)" || fail "overwrite: [$(tr_row 1 | cut -c1-8)]"
tkey Up; tkey Up; tkey Up
[[ "$G_CC $G_CR" == "6 0" ]] && pass "arrows stop at the top edge (6, 0)" || fail "up x3: $G_CC,$G_CR"
# Home / End (Rick 2026-12-07): onto the row's first / last character; again: the edge
tkey End
(( G_CC == G_COLS - 1 )) && pass "End on an empty row: the right edge ($G_CC)" || fail "End on row 0: $G_CC (cols $G_COLS)"
tkey Down; tkey End
(( G_CC == 6 )) && pass "End: onto the row's last character (6)" || fail "End on row 1: $G_CC"
tkey End
(( G_CC == G_COLS - 1 )) && pass "End again: the right edge" || fail "End x2: $G_CC (cols $G_COLS)"
tkey Home
(( G_CC == 2 )) && pass "Home: onto the row's first character (2)" || fail "Home: $G_CC"
tkey Home
(( G_CC == 0 )) && pass "Home again: the left edge" || fail "Home x2: $G_CC"
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do key Down; done; wait_for 0.4 "down x12"; dk_park; dk_settle; tm_read
(( G_CR == 13 )) && pass "Down x12: row 13, past any text (no line end to stop at)" || fail "down x12: row $G_CR"
tkey Tab
(( G_CC == 8 )) && pass "Tab: the next 8-column stop" || fail "Tab: $G_CC"
tkey Return
[[ "$G_CC $G_CR" == "0 14" ]] && pass "Enter: the start of the next row" || fail "Enter: $G_CC,$G_CR"
cell_click 6 1; tkey BackSpace
[[ "$(tr_row 1 | cut -c1-8)" == "..HEL.O." && "$G_CC" == 5 ]] && pass "Backspace clears the cell to the left and steps there" || fail "backspace: [$(tr_row 1 | cut -c1-8)] cursor $G_CC"
# Delete (Rick 2026-12-07): the cell at the cursor goes, the rest of the row moves left
tkey Delete
[[ "$(tr_row 1 | cut -c1-8)" == "..HELO.." && "$G_CC" == 5 ]] && pass "Delete: the cell at the cursor goes, the row moves left (cursor stays)" || fail "delete: [$(tr_row 1 | cut -c1-8)] cursor $G_CC"
tkey Left; tkey Delete
[[ "$(tr_row 1 | cut -c1-8)" == "..HEO..." && "$G_CC" == 4 ]] && pass "... again on a letter" || fail "delete: [$(tr_row 1 | cut -c1-8)] cursor $G_CC"
# INSERT / OVERTYPE: the Insert key; INSERT types into the row (it moves right), Backspace closes it up
[[ "$(tm_ins)" == 0 ]] && pass "OVERTYPE to start (TMINS 0)" || fail "TMINS '$(tm_ins)'"
tkey Insert
[[ "$(tm_ins)" == -1 ]] && pass "Insert: INSERT mode" || fail "after Insert: TMINS '$(tm_ins)'"
ttype "XY"
[[ "$(tr_row 1 | cut -c1-8)" == "..HEXYO." && "$G_CC" == 6 ]] && pass "INSERT: typing moves the row right" || fail "insert typing: [$(tr_row 1 | cut -c1-8)] cursor $G_CC"
tkey BackSpace
[[ "$(tr_row 1 | cut -c1-8)" == "..HEXO.." && "$G_CC" == 5 ]] && pass "INSERT: Backspace closes the row up" || fail "insert backspace: [$(tr_row 1 | cut -c1-8)] cursor $G_CC"
screenshot "textmode-insert-mode"
tkey Left; tkey Delete; tkey Insert
[[ "$(tr_row 1 | cut -c1-8) $(tm_ins)" == "..HEO... 0" ]] && pass "Insert again: OVERTYPE" || fail "back to overtype: [$(tr_row 1 | cut -c1-8)] TMINS '$(tm_ins)'"
cell_click 0 3; ttype "TEXTMODE ART"
screenshot "textmode-typed"
tkey Escape
(( TM_SLOT == 0 )) && pass "Esc: editing done (the layer stays)" || fail "after Esc: TMB $(grep -m1 '^TMB ' "$DK_DUMP")"
cv_click $(( 3 * 8 + 4 )) $(( 3 * 16 + 8 )) # (no grid in the dump while nothing is edited: cell 3,3 of 8 x 16)
(( TM_SLOT > 0 )) && [[ "$(tr_row 3 | cut -c1-12)" == "TEXTMODE.ART" && "$G_CC $G_CR" == "3 3" ]] && pass "a click on it edits it again, the cursor on the clicked cell" || fail "re-edit: slot $TM_SLOT row 3 [$(tr_row 3 | cut -c1-12)] cursor $G_CC,$G_CR"

assert_no_crash
info "=== TEXTMODE ART (bar, grid, cursor): done ==="
