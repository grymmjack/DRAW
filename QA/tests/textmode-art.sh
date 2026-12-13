#!/bin/bash
# =============================================================================
# textmode-art.sh — QA test: TEXTMODE ART, free-cursor cell editing in the Text
# tool (PLANS/TEXTMODE-ART.md; TOOLS/TEXTMODE*, GUI/TEXTMODE-BAR).
#
#   - the Text bar: [TEXTMODE] + the kind always; CANVAS / FONT / IMPORT /
#     EXPORT / ICE COLOR / 9PX / EDIT SAUCE only while it is on; the lists
#
# Dump (the dock dump): TMB on kind canvas fontSel ice nine dd editSlot;
# TMBC id x y w (bar units = viewport px at Auto); TMBDD x y w h; TMG slot cols
# rows cellW cellH kind ice nine curCol curRow |font.
# QA-TIMEOUT: 1100
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL TM_ICE TM_NINE TM_DD TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; read -r _ K_FG K_BG _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"; tg_read; cv_read; }
tm_ctl() { # ID -> CX CY: the control's centre (viewport px); empty when not shown
    local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""
    [[ -n "$l" ]] || return 1
    read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 ))
}
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.4 "click control $1"; dk_park; dk_settle; tm_read; }
tm_pick() { # CONTROL ROW: open its list, click row ROW
    local x y w h; tm_click "$1" || return 1
    read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"
    [[ -n "$h" ]] || { fail "control $1: no list"; return 1; }
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.4 "pick row $2"; dk_park; dk_settle; tm_read
}
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND G_ICE G_NINE G_CC G_CR _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cv_click() { # canvas px X Y -> click there on screen
    cv_read; click $(( CR_X + $1 * CR_W / CV_W )) $(( CR_Y + $2 * CR_H / CV_H )); wait_for 0.4 "click canvas $1,$2"; dk_park; dk_settle; tm_read
}
cell_click() { cv_click $(( $1 * G_CW + G_CW / 2 )) $(( $2 * G_CH + G_CH / 2 )); } # COL ROW of the edited grid
tr_row() { # ROW -> its cells as text (retried: DRAW may be rewriting the dump just then)
    local l n
    for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    sed 's/^[^|]*|//' <<< "$l"
}
tkey() { key "$@"; wait_for 0.25 "key $*"; dk_park; dk_settle; tm_read; }
ttype() { type_text "$1"; wait_for 0.5 "type $1"; dk_park; dk_settle; tm_read; }
tm_shown() { local i s=""; for i in "$@"; do grep -q "^TMBC $i " "$DK_DUMP" && s+="$i "; done; echo "${s% }"; }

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
tbf_read() { local l; l=$(grep -m1 '^TMBF ' "$DK_DUMP"); read -r _ BF_X BF_Y BF_W BF_FITS _ <<< "${l%%|*}"; BF_NAME=${l#*|}; }
tbf_read
[[ "$BF_NAME" == "QB64 8x8" ]] && pass "... the Text bar's font list shows it (QB64 8x8)" || fail "font list after 80X50: [$BF_NAME]"
cg_read() { read -r _ CG_W CG_H _ <<< "$(grep -m1 '^CHARGRID ' "$DK_DUMP")"; }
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
tm_ins() { grep -m1 '^TMINS ' "$DK_DUMP" | awk '{print $2}'; }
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

# --- rows / columns: Alt+arrows insert / delete at the cursor, which stays ---------------
tkey alt+Right
[[ "$(tr_row 3 | cut -c1-13)|$(tr_row 1 | cut -c1-8)|$G_CC $G_CR" == "TEX.TMODE.ART|..H.EO..|3 3" ]] && pass "Alt+Right: a column inserted at the cursor (every row), the cursor stays" || fail "alt+right: [$(tr_row 3 | cut -c1-13)] [$(tr_row 1 | cut -c1-8)] cursor $G_CC,$G_CR"
tkey alt+Left
[[ "$(tr_row 3 | cut -c1-13)|$(tr_row 1 | cut -c1-8)" == "TEXTMODE.ART.|..HEO..." ]] && pass "Alt+Left: the column at the cursor deleted" || fail "alt+left: [$(tr_row 3 | cut -c1-13)] [$(tr_row 1 | cut -c1-8)]"
tkey alt+Up
[[ "$(tr_row 3 | cut -c1-4) $G_CC $G_CR" == ".... 3 3" ]] && pass "Alt+Up: a row inserted at the cursor" || fail "alt+up: [$(tr_row 3 | cut -c1-4)] cursor $G_CC,$G_CR"
tkey alt+Down
[[ "$(tr_row 3 | cut -c1-12)" == "TEXTMODE.ART" ]] && pass "Alt+Down: the row at the cursor deleted" || fail "alt+down: [$(tr_row 3 | cut -c1-12)]"
cell_click 3 1; tkey alt+Down
[[ "$(tr_row 1 | cut -c1-4)|$(tr_row 2 | cut -c1-12)" == "....|TEXTMODE.ART" ]] && pass "... the rows below move up" || fail "alt+down row 1: [$(tr_row 1 | cut -c1-4)] [$(tr_row 2 | cut -c1-12)]"
tkey ctrl+z
[[ "$(tr_row 1 | cut -c1-8)|$(tr_row 3 | cut -c1-12)" == "..HEO...|TEXTMODE.ART" ]] && pass "Ctrl+Z puts the row back" || fail "undo row: [$(tr_row 1 | cut -c1-8)] [$(tr_row 3 | cut -c1-12)]"

# --- colour keys (VGA order): Ctrl / Alt + 0-7 cycling bright, Ctrl+arrows step, Alt+X / Alt+U ---
[[ "$K_FG $K_BG" == "15 -1" ]] || fail "start colours: FG $K_FG BG $K_BG (wanted 15 -1)"
K_SEQ=""; for k in ctrl+3 ctrl+3 ctrl+3; do tkey $k; K_SEQ+="$K_FG "; done
[[ "$K_SEQ" == "3 11 3 " ]] && pass "Ctrl+3: FG cyan, again bright cyan, again cyan" || fail "ctrl+3 x3: FG $K_SEQ"
K_SEQ=""; for k in alt+4 alt+4 alt+1; do tkey $k; K_SEQ+="$K_BG "; done
[[ "$K_SEQ" == "4 12 1 " ]] && pass "Alt+4: BG red, again bright red; Alt+1 blue" || fail "alt+4 alt+4 alt+1: BG $K_SEQ"
K_SEQ=""; for k in ctrl+Down ctrl+Up ctrl+Right ctrl+Left ctrl+0 ctrl+Up; do tkey $k; K_SEQ+="$K_FG/$K_BG "; done
[[ "$K_SEQ" == "4/1 3/1 3/2 3/1 0/1 15/1 " ]] && pass "Ctrl+Down / Up: next / previous FG (wrapping), Ctrl+Right / Left: BG" || fail "ctrl+arrows: $K_SEQ"
tkey alt+x
[[ "$K_FG $K_BG" == "1 15" ]] && pass "Alt+X: FG / BG swapped (no block - not EXIT)" || fail "alt+x: FG $K_FG BG $K_BG"
cell_click 0 5; ttype "Z"
read -r _ _ _ C_CH C_FG C_BG C_FL <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"
[[ "$C_CH $C_FG $C_BG $C_FL" == "90 1 15 0" ]] && pass "typing takes them: Z in blue on bright white" || fail "typed cell: $(grep -m1 '^TMC ' "$DK_DUMP")"
cell_click 0 3; tkey alt+u
[[ "$K_FG $K_BG" == "15 -1" ]] && pass "Alt+U: the FG / BG of the cell under the cursor (its BG clear: transparent)" || fail "alt+u: FG $K_FG BG $K_BG"

# --- F-key sets: F1-F12 type the set's characters; Ctrl+F1-F12 pick set 1-12 (Alt+ too) ---
tmf() { grep -m1 '^TMF ' "$DK_DUMP" | cut -d' ' -f2-; }
tmc_ch() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4; }
[[ "$(tmf)" == "5 176 176 177" ]] || fail "start F-key set: TMF $(tmf) (wanted 5 176 176 177)"
cell_click 0 6; tkey F1; K_A=$(tmc_ch); tkey F10; K_B=$(tmc_ch)
[[ "$K_A $K_B" == "176 250" ]] && pass "F1 / F10 type set 5's ░ and ·" || fail "F1 F10 typed $K_A $K_B"
tkey ctrl+F1; tkey F1
[[ "$(tmf | cut -d' ' -f1) $(tmc_ch)" == "0 218" ]] && pass "Ctrl+F1: set 0 (single lines), F1 types ┌" || fail "ctrl+F1: TMF $(tmf) typed $(tmc_ch)"
tkey ctrl+F12; K_A=$(tmf | cut -d' ' -f1); tkey ctrl+F11; K_B=$(tmf | cut -d' ' -f1)
[[ "$K_A $K_B" == "11 10" ]] && pass "Ctrl+F12 / F11 pick sets 12 / 11 (R4-48: Alt / Ctrl+F1-F12 = set 1-12)" || fail "ctrl+F12/F11: $K_A $K_B"
tkey ctrl+F6

# --- blocks: Alt+B start / end, Shift+arrows, mouse drag, Ctrl+A, Esc deselects -----------------
# TMSEL state c1 r1 c2 r2 float
tsel() { grep -m1 '^TMSEL ' "$DK_DUMP" | cut -d' ' -f2-; }
cell_xy() { cv_read; echo "$(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )) $(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H ))"; }
cell_click 2 2; tkey alt+b
[[ "$(tsel)" == "1 2 2 2 2 0" ]] && pass "Alt+B: a block starts at the cursor" || fail "alt+b: TMSEL $(tsel)"
tkey Right; tkey Right; tkey Right; tkey Down
[[ "$(tsel)" == "1 2 2 5 3 0" ]] && pass "... the cursor keys stretch it" || fail "stretch: TMSEL $(tsel)"
tkey alt+b
[[ "$(tsel)" == "2 2 2 5 3 0" ]] && pass "Alt+B again: the block is fixed" || fail "alt+b end: TMSEL $(tsel)"
tkey Escape
[[ "$(tsel)" == "0 -1 -1 -1 -1 0" ]] && (( TM_SLOT > 0 )) && pass "Esc: deselects (still editing)" || fail "esc: TMSEL $(tsel) slot $TM_SLOT"
cell_click 6 3; tkey shift+Right; tkey shift+Right
[[ "$(tsel)" == "1 6 3 8 3 0" ]] && pass "Shift+arrows mark from the cursor" || fail "shift+right: TMSEL $(tsel)"
cell_click 10 10
[[ "$(tsel)" == "0 -1 -1 -1 -1 0" ]] && pass "a click drops the block" || fail "click: TMSEL $(tsel)"
read -r BX1 BY1 <<< "$(cell_xy 1 8)"; read -r BX2 BY2 <<< "$(cell_xy 4 10)"
drag $BX1 $BY1 $BX2 $BY2; wait_for 0.4 "drag a block"; dk_park; dk_settle; tm_read
[[ "$(tsel) $G_CC $G_CR" == "2 1 8 4 10 0 4 10" ]] && pass "a mouse drag marks a block" || fail "drag: TMSEL $(tsel) cursor $G_CC,$G_CR"
screenshot "textmode-block"
tkey ctrl+a
[[ "$(tsel)" == "2 0 0 79 24 0" ]] && pass "Ctrl+A: the whole grid" || fail "ctrl+a: TMSEL $(tsel)"
tkey Escape

# --- block ops: copy / paste as a float, move (arrows, mouse), Delete, Alt+F, cut -------------------
cell_click 0 12; ttype "ABC"
cell_click 0 12; tkey shift+Right; tkey shift+Right; tkey ctrl+c
[[ "$(xclip -o -selection clipboard 2>/dev/null)" == "ABC" || -z "$(command -v xclip)" ]] && pass "Ctrl+C: the block's text on the OS clipboard too" || fail "clipboard: [$(xclip -o -selection clipboard 2>/dev/null)]"
tkey Escape; cell_click 0 13; tkey ctrl+v
[[ "$(tr_row 13 | cut -c1-4) $(tsel)" == "ABC. 2 0 13 2 13 -1" ]] && pass "Ctrl+V: pasted at the cursor as a float, marked" || fail "ctrl+v: [$(tr_row 13 | cut -c1-4)] TMSEL $(tsel)"
tkey Right; tkey Down
[[ "$(tr_row 13 | cut -c1-4)|$(tr_row 14 | cut -c1-4)|$(tr_row 12 | cut -c1-4)" == "....|.ABC|ABC." ]] && pass "arrows move the float (the cells it leaves come back)" || fail "move float: 13 [$(tr_row 13 | cut -c1-4)] 14 [$(tr_row 14 | cut -c1-4)] 12 [$(tr_row 12 | cut -c1-4)]"
tkey Up; tkey Up
[[ "$(tr_row 12 | cut -c1-4)|$(tr_row 13 | cut -c1-4)" == "AABC|...." ]] && pass "... over other cells and off them again: nothing eaten while it floats" || fail "over: 12 [$(tr_row 12 | cut -c1-4)] 13 [$(tr_row 13 | cut -c1-4)]"
tkey Down; tkey Return
[[ "$(tr_row 12 | cut -c1-4)|$(tr_row 13 | cut -c1-4)|$(tsel)" == "ABC.|.ABC|2 1 13 3 13 0" ]] && pass "Enter puts it down (still marked)" || fail "drop: 12 [$(tr_row 12 | cut -c1-4)] 13 [$(tr_row 13 | cut -c1-4)] TMSEL $(tsel)"
tkey Delete
[[ "$(tr_row 13 | cut -c1-4)" == "...." ]] && pass "Delete clears the block" || fail "delete block: [$(tr_row 13 | cut -c1-4)]"
tkey ctrl+z
[[ "$(tr_row 13 | cut -c1-4)" == ".ABC" ]] && pass "Ctrl+Z: back" || fail "undo delete: [$(tr_row 13 | cut -c1-4)]"
cell_click 1 13; tkey shift+Right; tkey shift+Right; tkey alt+e
[[ "$(tr_row 13 | cut -c1-4)" == "...." ]] && pass "Alt+E erases the block (null cells)" || fail "alt+e: [$(tr_row 13 | cut -c1-4)]"
tkey ctrl+z
[[ "$(tr_row 13 | cut -c1-4)" == ".ABC" ]] && pass "... Ctrl+Z: back" || fail "undo alt+e: [$(tr_row 13 | cut -c1-4)]"
cell_click 40 20 # (a plain click: no block - Escape with none would end editing)
# the right-click menu (Rick 2026-12-07): without a block 22 rows, with one 38 (+ STAMP: MULTI-COLOR / SINGLE COLOR, BLK-3); its ERASE row = Alt+E
dmenu() { read -r _ DM_OPEN _ _ DM_X DM_Y DM_W DM_N <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"; }
read -r MX MY <<< "$(cell_xy 40 20)"
right_click $MX $MY; wait_for 0.5 "menu"; dk_park; dk_settle; dmenu
[[ "$DM_OPEN $DM_N" == "-1 22" ]] && pass "right-click while editing: TEXTMODE's menu (22 rows, no block)" || fail "right-click menu: open $DM_OPEN rows $DM_N"
screenshot "textmode-menu"
key Escape; wait_for 0.3 "menu closed"; dk_park; dk_settle; dmenu
[[ "$DM_OPEN" == "0" ]] || fail "Esc left the menu open"
cell_click 1 13; tkey shift+Right; tkey shift+Right
right_click $MX $MY; wait_for 0.5 "menu"; dk_park; dk_settle; dmenu
[[ "$DM_OPEN $DM_N" == "-1 38" ]] && pass "... with a block: its operations too (38 rows)" || fail "block menu: open $DM_OPEN rows $DM_N"
screenshot "textmode-menu-block"
click $(( DM_X + DM_W / 2 )) $(( DM_Y + 102 )); wait_for 0.5 "ERASE"; dk_park; dk_settle; tm_read
[[ "$(tr_row 13 | cut -c1-4)" == "...." ]] && pass "... its ERASE row erases the block" || fail "menu erase: [$(tr_row 13 | cut -c1-4)]"
tkey ctrl+z
[[ "$(tr_row 13 | cut -c1-4)" == ".ABC" ]] || fail "undo menu erase: [$(tr_row 13 | cut -c1-4)]"
read -r BX1 BY1 <<< "$(cell_xy 2 12)"; read -r BX2 BY2 <<< "$(cell_xy 2 14)"
cell_click 0 12; tkey shift+Right; tkey shift+Right; tkey shift+Right
drag $BX1 $BY1 $BX2 $BY2; wait_for 0.4 "drag the block"; dk_park; dk_settle; tm_read
[[ "$(tr_row 12 | cut -c1-4)|$(tr_row 14 | cut -c1-4)|$(tsel)" == "....|ABC.|2 0 14 3 14 -1" ]] && pass "a drag on the block moves it" || fail "drag move: 12 [$(tr_row 12 | cut -c1-4)] 14 [$(tr_row 14 | cut -c1-4)] TMSEL $(tsel)"
tkey Escape
tkey ctrl+4; tkey alt+1; tkey alt+f
read -r _ _ _ C_CH C_FG C_BG C_FL <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"
[[ "$C_FG $C_BG $C_FL" == "4 1 0" ]] && pass "Alt+F: the block takes the FG / BG" || fail "alt+f: TMC $(grep -m1 '^TMC ' "$DK_DUMP")"
tkey ctrl+x
[[ "$(tr_row 14 | cut -c1-4)" == "...." ]] && pass "Ctrl+X: cut" || fail "cut: [$(tr_row 14 | cut -c1-4)]"
tkey Escape; tkey Escape
cell_click 79 20; tkey alt+u; tkey ctrl+7 # (back to FG 15 on a clear BG)
[[ "$K_FG $K_BG" == "15 -1" ]] || fail "colours back: FG $K_FG BG $K_BG"

# --- stamp: Alt+S floats a copy, Space stamps, Esc cancels; T / O / U; Ctrl+Alt+V -------------
tfl() { grep -m1 '^TMFL ' "$DK_DUMP" | cut -d' ' -f2-; }
cell_click 0 16; ttype "XY"; cell_click 0 16; tkey shift+Right; tkey alt+s
[[ "$(tfl)" == "-1 -1 0 0 16" ]] && pass "Alt+S: the block floats as a stamp" || fail "alt+s: TMFL $(tfl)"
tkey Right; tkey Right; tkey Right
[[ "$(tr_row 16 | cut -c1-6)" == "XY.XY." ]] && pass "... a copy: the block stays where it was" || fail "stamp move: [$(tr_row 16 | cut -c1-6)]"
tkey space; tkey Down
[[ "$(tr_row 16 | cut -c1-6)|$(tr_row 17 | cut -c1-6)" == "XY.XY.|...XY." ]] && pass "Space stamps it, the stamp floats on" || fail "space: 16 [$(tr_row 16 | cut -c1-6)] 17 [$(tr_row 17 | cut -c1-6)]"
tkey Escape
[[ "$(tr_row 17 | cut -c1-6) $(tfl | cut -d' ' -f1)" == "...... 0" ]] && pass "Esc: the stamp goes, nothing left where it was" || fail "esc stamp: [$(tr_row 17 | cut -c1-6)] TMFL $(tfl)"
cell_click 0 18; ttype "A B"; cell_click 0 18; tkey shift+Right; tkey shift+Right; tkey ctrl+c; tkey Escape
cell_click 0 19; ttype "ZZZ"; cell_click 0 19; tkey ctrl+v
K_A=$(tr_row 19 | cut -c1-3); tkey t; K_B=$(tr_row 19 | cut -c1-3); tkey u; K_C=$(tr_row 19 | cut -c1-3); tkey o; K_D=$(tr_row 19 | cut -c1-3)
[[ "$K_A $K_B $K_C $K_D" == "A.B AZB ZZZ A.B" ]] && pass "O over / T transparent / U under while it floats" || fail "blend: over [$K_A] T [$K_B] U [$K_C] O [$K_D]"
tkey Return; cell_click 5 21; tkey ctrl+alt+v
[[ "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "Ctrl+Alt+V: pasted straight into a stamp" || fail "ctrl+alt+v: TMFL $(tfl)"
tkey Escape # (one: ending a stamp leaves nothing marked - a second Esc would end editing)

# --- rotate / flip: Alt+X flip X, Alt+Y flip Y, Alt+R 90 degrees - the CP437 shapes too ---------
cell_click 0 22; ttype "(/"; cell_click 0 22; tkey shift+Right; tkey alt+x
[[ "$(tr_row 22 | cut -c1-3)" == '\).' ]] && pass "Alt+X with a block: flipped left-right, ( / mirrored to ) \\" || fail "alt+x: [$(tr_row 22 | cut -c1-3)]"
tkey alt+y
[[ "$(tr_row 22 | cut -c1-3)" == '/).' ]] && pass "Alt+Y: flipped top-bottom (\\ -> /)" || fail "alt+y: [$(tr_row 22 | cut -c1-3)]"
tkey alt+r
[[ "$(tr_row 22 | cut -c1-2)|$(tr_row 23 | cut -c1-2)" == '\.|).' ]] && pass "Alt+R: a quarter turn (2 x 1 -> 1 x 2, / turned to \\)" || fail "alt+r: 22 [$(tr_row 22 | cut -c1-2)] 23 [$(tr_row 23 | cut -c1-2)]"
tkey Return; tkey Escape
assert_no_crash


# --- undo: Ctrl+Z / Ctrl+Y while editing, one global step per session, .draw round trip ---------
TM_DIR="/tmp/draw-qa-textmode-$$"; mkdir -p "$TM_DIR"
magick -size 640x400 xc:none "PNG32:$TM_DIR/tm.png"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="$TM_DIR/tm.png"; draw_launch 15; wait_for 1.5 "tm.png loaded"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; cv_click 4 8
ttype "AB"
[[ "$(tr_row 0 | cut -c1-3)" == "AB." ]] || fail "typed: [$(tr_row 0 | cut -c1-3)]"
tkey ctrl+z
[[ "$(tr_row 0 | cut -c1-3) $G_CC" == "A.. 1" ]] && pass "Ctrl+Z while editing: the last cell typed goes, the cursor with it" || fail "ctrl+z: [$(tr_row 0 | cut -c1-3)] cursor $G_CC"
tkey ctrl+y
[[ "$(tr_row 0 | cut -c1-3) $G_CC" == "AB. 2" ]] && pass "Ctrl+Y: back again" || fail "ctrl+y: [$(tr_row 0 | cut -c1-3)] cursor $G_CC"
tkey Escape
cv_read; TM_SX=$CR_X; TM_SY=$CR_Y; TM_SW=$(( CR_W * 24 / CV_W )); TM_SH=$(( CR_H * 16 / CV_H ))
snap_region $TM_SX $TM_SY $TM_SW $TM_SH tm_ab; TM_AB=$SNAP_RESULT
tkey ctrl+z; snap_region $TM_SX $TM_SY $TM_SW $TM_SH tm_undone; TM_UN=$SNAP_RESULT
assert_regions_differ "$TM_AB" "$TM_UN" "global Ctrl+Z after the editing: the session's typing undone in one step"
tkey ctrl+y; snap_region $TM_SX $TM_SY $TM_SW $TM_SH tm_redone
assert_regions_same "$TM_AB" "$SNAP_RESULT" "global Ctrl+Y: it comes back" 40
cv_click 4 8; ttype "C"; tkey Escape
tkey ctrl+s; wait_for 1.5 "saved"
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "tm.png reopened"; assert_no_crash
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
cv_click 4 8
(( TM_SLOT > 0 )) && [[ "$G_COLS $G_ROWS $(tr_row 0 | cut -c1-3)" == "80 25 CB." ]] && pass "saved + reopened: still a TEXTMODE layer, its cells kept" || fail "reopened: slot $TM_SLOT grid $G_COLS x $G_ROWS row 0 [$(tr_row 0 | cut -c1-3)]"
tkey Escape
assert_no_crash
rm -rf "${TM_DIR:?}"
draw_quit; draw_settle

# --- the char map in TEXTMODE: a click types the glyph and makes its row the F-key set ------
DRAW_EXTRA_ARGS="--option CHARMAP_VISIBLE=1"; draw_launch 15; wait_for 1.5 "charmap shown"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; cv_click 4 8
read -r _ CM_X CM_Y CM_W CM_H <<< "$(grep -m1 '^CMAPV ' "$DK_DUMP")"
read -r _ CM_COLS _ <<< "$(grep -m1 '^CMAPC ' "$DK_DUMP")"
if [[ -z "$CM_H" || -z "$CM_COLS" ]]; then
    fail "no char map in the dump (CMAPV / CMAPC)"
else
    click $(( CM_X + CM_W / 2 )) $(( CM_Y + CM_H / 2 )); wait_for 0.5 "click A"; dk_park; dk_settle; tm_read
    CM_ROW=$(( 65 / CM_COLS * CM_COLS ))
    [[ "$(tmc_ch) $(tmf | cut -d' ' -f1-2)" == "65 16 $CM_ROW" ]] && pass "char map click on A: typed, its row ($CM_ROW..) the F-key set" || fail "char map click: typed $(tmc_ch) TMF $(tmf) (row $CM_ROW)"
    tkey F2
    [[ "$(tmc_ch)" == "$(( CM_ROW + 1 ))" ]] && pass "F2: the row's second character" || fail "F2 typed $(tmc_ch)"
    screenshot "textmode-charmap-fkeys"
    # PETSCII: the font list goes to C64 Pro at 8 px, the char map to its screen-code page (U+E000)
    tm_pick 2 2; wait_for 2.0 "unicode scan"; dk_settle; tbf_read
    read -r _ CU_UNI CU_PG _ CU_CP CU_GW CU_GH <<< "$(grep -m1 '^CMAPU ' "$DK_DUMP")"
    [[ "$BF_NAME|$CU_UNI $CU_PG $CU_CP" == "C64 Pro v1.0 STYLE|-1 0 60993" ]] && pass "kind PETSCII: C64 Pro on the font list, the char map on its screen-code page (cell 65 = U+EE41)" || fail "PETSCII font list [$BF_NAME] CMAPU $CU_UNI $CU_PG cp $CU_CP"
    [[ "$CU_GW $CU_GH" == "8 8" ]] && pass "... its glyphs whole 8 x 8 cells (the PETSCII bitmap font's)" || fail "glyph 65: $CU_GW x $CU_GH"
    # (a PETSCII layer's map is the PETSCII view - Petmate's - with code 65 at row 4 column 1: CMPET, GUI/CHARMAP)
    cell_click 1 1
    read -r _ PG_X PG_Y PG_CW PG_CH _ <<< "$(grep -m1 '^CMPET ' "$DK_DUMP")"
    if [[ -n "$PG_CW" ]]; then
        click $(( PG_X + (PG_CW + 1) + PG_CW / 2 )) $(( PG_Y + 4 * (PG_CH + 1) + PG_CH / 2 )); wait_for 0.5 "click code 65"; dk_park; dk_settle; tm_read
        [[ "$(tmc_ch) $G_KIND" == "65 2" ]] && pass "a click on screen code 65 in the PETSCII view types it on the PETSCII layer" || fail "code 65 click: typed $(tmc_ch) kind $G_KIND"
    else
        fail "no PETSCII view (CMPET) on the PETSCII layer"
    fi
    screenshot "textmode-charmap-petscii"
fi
tkey Escape
assert_no_crash
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""

# --- a TheDraw face picked: typing stamps its letters at the cursor and moves past them ------
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
canvas_focus b; wait_for 0.3 "brush"
park_mouse; key question; wait_for 1.0 "palette"; type_text "Browse TheDraw"; wait_for 0.6 "filtered"
key Return; wait_for 2.5 "TDF browser"
key Down; key Down; key Down; wait_for 0.3 "the fourth face"
key Return; wait_for 1.0 "a TDF face picked"
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; cv_click 4 8
read -r _ TDF_FACE TDF_ROWS _ <<< "$(grep -m1 '^TMTDF ' "$DK_DUMP")"
(( TM_SLOT > 0 && TDF_FACE >= 0 && TDF_ROWS > 1 )) && pass "a TheDraw face picked: TEXTMODE typing stamps it (face $TDF_FACE, $TDF_ROWS rows)" || fail "TDF: slot $TM_SLOT $(grep -m1 '^TMTDF ' "$DK_DUMP")"
tdf_ink() { local r s=""; for (( r = 0; r < TDF_ROWS; r++ )); do s+=$(tr_row $r | cut -c1-"$1"); done; s=${s//./}; echo ${#s}; }
ttype "A"; TDF_C1=$G_CC; TDF_INK1=$(tdf_ink "$TDF_C1")
(( TDF_C1 > 1 && G_CR == 0 && TDF_INK1 > 3 )) && pass "A: the letter's cells laid at the cursor ($TDF_INK1 inked), the cursor past it (col $TDF_C1)" || fail "A: cursor $G_CC,$G_CR inked $TDF_INK1"
ttype "B"
(( G_CC > TDF_C1 + 1 && G_CR == 0 )) && (( $(tdf_ink "$G_CC") > TDF_INK1 )) && pass "B: the next letter beside it (col $G_CC)" || fail "B: cursor $G_CC,$G_CR"
screenshot "textmode-tdf-ab"
# Left / Right step letter to letter; Backspace takes the whole last letter (Rick 2026-12-07)
TDF_C2=$G_CC; TDF_INK2=$(tdf_ink 80)
tkey Left
[[ "$G_CC $G_CR" == "$TDF_C1 0" ]] && pass "Left: onto the B's start (col $TDF_C1)" || fail "Left over B: cursor $G_CC,$G_CR (B starts at $TDF_C1)"
tkey Right
[[ "$G_CC $G_CR" == "$TDF_C2 0" ]] && pass "Right: past the B again (col $TDF_C2)" || fail "Right over B: cursor $G_CC,$G_CR (B ends at $TDF_C2)"
tkey BackSpace
[[ "$G_CC $G_CR" == "$TDF_C1 0" ]] && (( $(tdf_ink 80) == TDF_INK1 )) && pass "Backspace: the whole B goes, the A whole again" || fail "Backspace: cursor $G_CC,$G_CR inked $(tdf_ink 80) (A alone $TDF_INK1)"
ttype "B"
(( G_CC == TDF_C2 && $(tdf_ink 80) == TDF_INK2 )) && pass "... B typed again, as before" || fail "B again: cursor $G_CC inked $(tdf_ink 80) (was $TDF_C2 / $TDF_INK2)"
tkey Return
[[ "$G_CC $G_CR" == "0 $TDF_ROWS" ]] && pass "Enter: down one letter height ($TDF_ROWS rows)" || fail "Enter: cursor $G_CC,$G_CR (rows $TDF_ROWS)"
tkey ctrl+z
(( $(tdf_ink 80) == TDF_INK1 )) && pass "Ctrl+Z: the B goes in one step" || fail "Ctrl+Z: inked $(tdf_ink 80), A alone was $TDF_INK1"
tkey Escape
# the dialog again opens on the face in use (Rick 2026-12-07: it went back to the top)
park_mouse; key question; wait_for 1.0 "palette"; type_text "Browse TheDraw"; wait_for 0.6 "filtered"
key Return; wait_for 2.5 "TDF browser again"
key Return; wait_for 1.0 "picked as it opened"; dk_park; dk_settle
read -r _ TDF_FACE2 _ <<< "$(grep -m1 '^TMTDF ' "$DK_DUMP")"
[[ "$TDF_FACE2" == "$TDF_FACE" ]] && pass "the TheDraw Fonts dialog opens on the face in use ($TDF_FACE)" || fail "dialog reopened on face $TDF_FACE2, in use $TDF_FACE"
assert_no_crash
draw_quit; draw_settle

# --- [IMPORT]: an .ans opens as an editable TEXTMODE layer, its SAUCE kept -----------------
TM_IMP="/tmp/draw-qa-tmimport-$$"; mkdir -p "$TM_IMP"
python3 - "$TM_IMP/qa.ans" <<'PY'
import struct, sys
E = b"\x1b["
art = E + b"0;1;31mHI" + E + b"0;44m  " + E + b"0mX\r\n" + E + b"0;33;45mZ" + E + b"0m\r\n"
def f(t, n): return t.encode().ljust(n, b" ")
comnt = b"COMNT" + f("HELLO COMMENT", 64)
sauce = b"SAUCE00" + f("QA TEST", 35) + f("RICK", 20) + f("DRAW", 20) + b"20261206"
sauce += struct.pack("<IBBHHHHBB", len(art), 1, 1, 80, 2, 0, 0, 1, 1 | 4) + f("IBM VGA", 22)
open(sys.argv[1], "wb").write(art + b"\x1a" + comnt + sauce)
PY
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TM_IMP"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "qa.ans"; wait_for 0.4 "typed"; key Return; wait_for 1.5 "imported"; dk_park; dk_settle; tm_read
(( TM_SLOT > 0 )) && [[ "$G_COLS $G_ICE $G_NINE $G_CW $G_CH" == "80 -1 -1 9 16" ]] && pass "IMPORT: a TEXTMODE layer, 80 columns, iCE + 9 px from SAUCE" || fail "import: slot $TM_SLOT grid $G_COLS x $G_ROWS ice $G_ICE nine $G_NINE cell $G_CW x $G_CH"
[[ "$(tr_row 0 | cut -c1-6) $(tr_row 1 | cut -c1-2)" == "HI  X. Z." ]] && pass "its cells: HI, two blue spaces, X / Z" || fail "rows: [$(tr_row 0 | cut -c1-8)] [$(tr_row 1 | cut -c1-4)]"
cell_click 1 0; C_H=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 3 0; C_SP=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 1 1; C_Z=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
[[ "$C_H|$C_SP|$C_Z" == "72 12 0|32 7 1|90 6 5" ]] && pass "colours in VGA order: H bright red, the space's BG blue, Z brown on magenta" || fail "cells H [$C_H] space [$C_SP] Z [$C_Z]"
SA_BAD=""; SA=$(grep -m1 '^TMSA ' "$DK_DUMP")
for kv in "TITLE=QA TEST" "AUTHOR=RICK" "GROUP=DRAW" "DATE=20261206" "TINFO1=80" "TFLAGS=5" "FONT=IBM VGA" "COMMENTS=1" "COMMENT1=HELLO COMMENT"; do
    [[ "|$SA|" == *"|$kv|"* ]] || { fail "SAUCE: no [$kv] in $SA"; SA_BAD=1; }
done
[[ -z "$SA_BAD" ]] && pass "the SAUCE record kept on the layer (title, author, group, date, width, flags, font, comment)"
screenshot "textmode-import"

# --- [EXPORT]: .ans / .bin / .asc with SAUCE, and the .ans back in gives the same cells -----
tm_export() { # NAME: [EXPORT], the save dialog takes $TM_IMP/NAME
    local i; tm_click 6; wait_for 1.0 "the EXPORT dialog"
    for (( i = 0; i < 40; i++ )); do key BackSpace; done
    type_text "$TM_IMP/$1"; wait_for 0.3 "typed"; key Return; wait_for 1.5 "exported"; dk_park; dk_settle; tm_read
}
tm_export out.ans; tm_export out.bin; tm_export out.asc
TMX=$(python3 - "$TM_IMP" <<'PY'
import struct, sys, os
d = sys.argv[1]; out = []
def sauce(b):
    r = b[-128:]
    if r[:7] != b"SAUCE00": return None
    t = r[7:42].rstrip(b" ").decode(); dt, ft = r[94], r[95]
    w, h = struct.unpack("<HH", r[96:100]); n, tf = r[104], r[105]
    font = r[106:128].rstrip(b"\0").decode()
    cm = b[-128 - 5 - 64 * n:-128] if n else b""
    return t, dt, ft, w, h, n, tf, font, cm[5:].rstrip(b" ").decode() if cm[:5] == b"COMNT" else ""
for f in ("out.ans", "out.bin", "out.asc"):
    p = os.path.join(d, f)
    if not os.path.exists(p): out.append(f + ":missing"); continue
    b = open(p, "rb").read(); sa = sauce(b)
    if f == "out.bin": body = b[:160 * 2]; out.append("bin:%d,%d,%d,%d" % (body[0], body[1], body[4], body[5]))
    if f == "out.asc": out.append("asc:" + b.split(b"\r\n")[0].decode())
    if f == "out.ans": out.append("ans:" + ("HI" in b.decode("latin-1")).__str__())
    out.append("%s|%s|%d|%d|%d|%d|%d|%d|%s|%s" % ((f,) + sa) if sa else f + ":nosauce")
print(" ".join(out).replace(" |", "|"))
PY
)
info "exported: $TMX"
[[ "$TMX" == *"ans:True"* && "$TMX" == *"out.ans|QA TEST|1|1|80|2|1|5|IBM VGA|HELLO COMMENT"* ]] && pass "EXPORT .ans: the art + SAUCE (title, ANSi, 80 x 2, iCE + 9 px flags, font, the comment)" || fail "out.ans: $TMX"
[[ "$TMX" == *"bin:72,12,32,23"* && "$TMX" == *"out.bin|QA TEST|5|40|0|0|1|5|"* ]] && pass "EXPORT .bin: char + attribute pairs (H bright red, a grey-on-blue space), Binary Text SAUCE (width 80 / 2)" || fail "out.bin: $TMX"
[[ "$TMX" == *"asc:HI  X"* && "$TMX" == *"out.asc|QA TEST|1|0|"* ]] && pass "EXPORT .asc: plain text rows, ASCII SAUCE" || fail "out.asc: $TMX"
tkey Escape
tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "out.ans"; wait_for 0.4 "typed"; key Return; wait_for 1.5 "re-imported"; dk_park; dk_settle; tm_read
cell_click 1 0; C_H2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 3 0; C_SP2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 1 1; C_Z2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
[[ "$(tr_row 0 | cut -c1-6) $(tr_row 1 | cut -c1-2) $G_ICE $G_NINE|$C_H2|$C_SP2|$C_Z2" == "HI  X. Z. -1 -1|72 12 0|32 7 1|90 6 5" ]] && pass "the exported .ans imports back to the same cells, colours and flags" || fail "round trip: [$(tr_row 0 | cut -c1-6)] [$(tr_row 1 | cut -c1-2)] ice $G_ICE nine $G_NINE H [$C_H2] sp [$C_SP2] Z [$C_Z2]"

# --- [EDIT SAUCE]: the dialog filled from the layer; OK writes the fields + flags back --------
SD_F="$DK_DUMP.sauce"; rm -f "$SD_F"
sd_ctl() { # NAME -> CX CY (the control's centre), from <dump>.sauce
    local l x y w h; l=$(grep -m1 "^SAUCEC $1 " "$SD_F" 2>/dev/null) || { fail "EDIT SAUCE: no control $1"; return 1; }
    read -r _ _ x y w h <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + h / 2 ))
}
sd_click() { sd_ctl "$1" || return 1; click "$CX" "$CY"; wait_for 0.4 "click $1"; }
tm_click 9; wait_for 1.0 "EDIT SAUCE"
SD_LINE=$(grep -m1 '^SAUCED ' "$SD_F" 2>/dev/null)
[[ "$SD_LINE" == "SAUCED 1 0 1 1 1 0" ]] && pass "EDIT SAUCE opens on the layer: TITLE focused, iCE + 9 PX on" || fail "EDIT SAUCE open: [$SD_LINE]"
screenshot "textmode-sauce-dialog"
type_text "NEW TITLE"; key Tab; wait_for 0.2 "tab"; type_text "ME"; wait_for 0.3 "typed"
sd_click ICE; sd_click LS:8; sd_click OK
wait_for 0.6 "closed"; dk_park; dk_settle; tm_read
SA=$(grep -m1 '^TMSA ' "$DK_DUMP"); SA_BAD=""
for kv in "TITLE=NEW TITLE" "AUTHOR=ME" "GROUP=DRAW" "COMMENT1=HELLO COMMENT" "COMMENTS=1" "TFLAGS=2"; do
    [[ "|$SA|" == *"|$kv|"* ]] || { fail "EDIT SAUCE: no [$kv] in $SA"; SA_BAD=1; }
done
[[ -z "$SA_BAD" ]] && pass "OK: title + author typed, the rest kept, the flags iCE off / 8 px"
[[ "$G_ICE $G_NINE $G_CW" == "0 0 8" ]] && pass "... and the layer follows: iCE off, 8 px cells" || fail "layer after OK: ice $G_ICE nine $G_NINE cell w $G_CW"
tm_click 9; wait_for 1.0 "EDIT SAUCE again"
type_text "DISCARDED"; key Escape; wait_for 0.6 "cancelled"; dk_park; dk_settle; tm_read
[[ "$(grep -m1 '^TMSA ' "$DK_DUMP")" == *"|TITLE=NEW TITLE|"* ]] && pass "Esc: nothing changes" || fail "after Esc: $(grep -m1 '^TMSA ' "$DK_DUMP")"
tkey ctrl+z
[[ "$(grep -m1 '^TMSA ' "$DK_DUMP")" == *"|TITLE=QA TEST|"* && "$G_NINE" == "-1" ]] && pass "Ctrl+Z: the SAUCE edit undone (title, 9 px back)" || fail "after Ctrl+Z: nine $G_NINE $(grep -m1 '^TMSA ' "$DK_DUMP")"
tkey Escape
assert_no_crash
draw_quit; draw_settle

# --- [PETSCII]: C=64 colours, typed letters as screen codes, .seq + .bas out, .seq in ------
python3 - "$TM_IMP/c64.seq" <<'PY'
import sys
# CLR, lower case, red "Ab", RVS ON "C", CR (RVS off), white "x", cursor right x2, "1"
open(sys.argv[1], "wb").write(bytes([147, 14, 28]) + b"Ab" + bytes([18]) + b"C" + bytes([13, 5]) + b"x" + bytes([29, 29]) + b"1")
PY
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TM_IMP"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; tm_pick 2 2; cv_click 20 20
PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "40 25 8 8 2" && "$PAL" == "TMPAL 16 000000 FFFFFF 813338 75CEC8 "* ]] && pass "a PETSCII layer: 40 x 25 cells of 8 x 8, the C=64's palette in its own order" || fail "PETSCII layer: $G_COLS x $G_ROWS $G_CW x $G_CH kind $G_KIND [$PAL]"
tkey ctrl+2; tkey ctrl+1; tkey alt+6 # (Ctrl+n on FG n already gives n + 8)
[[ "$K_FG $K_BG" == "1 6" ]] && pass "Ctrl+1 / Alt+6: white on blue (C=64 colour numbers)" || fail "colour keys: fg $K_FG bg $K_BG"
cell_click 0 0; ttype "Hi @1"
cell_click 1 0; C_P1=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 2 0; C_P2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
cell_click 4 0; C_P4=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
cell_click 5 0; C_P5=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
[[ "$C_P1|$C_P2|$C_P4|$C_P5" == "8 1 6|9|0|49" ]] && pass "typed as screen codes: H 8, i 9, @ 0, 1 49 (white on blue)" || fail "screen codes: H [$C_P1] i [$C_P2] @ [$C_P4] 1 [$C_P5]"
cell_click 5 0; tkey alt+2; ttype "Z"
tm_export out.seq; tm_export out.bas
TMS=$(python3 - "$TM_IMP" <<'PY'
import sys, os
d = sys.argv[1]; out = []
p = os.path.join(d, "out.seq")
if os.path.exists(p):
    b = open(p, "rb").read()
    out.append("seq:" + ",".join(str(x) for x in b[:16]))
else: out.append("seq:missing")
p = os.path.join(d, "out.bas")
if os.path.exists(p):
    t = open(p, "rb").read().decode("latin-1").splitlines()
    data = [l for l in t if l.startswith("DATA ")]
    out.append("bas:%d:%s:%s" % (len(data), data[0][5:21], [l for l in t if l.startswith("CONST ")][0]))
else: out.append("bas:missing")
print(" ".join(out))
PY
)
info "PETSCII out: $TMS"
[[ "$TMS" == *"seq:147,142,5,72,73,32,64,49,18,28,90"* ]] && pass "EXPORT .seq: CLR, upper case, white, HI @1 as PETSCII, then Z on red as RVS ON + red" || fail ".seq: $TMS"
[[ "$TMS" == *"bas:32:000000,FFFFFF,81:CONST COLS = 40, ROWS = 25, CW = 8, CH = 8, NPAL = 16, NGLYPH = 6, ND = 2"* ]] && pass "EXPORT .bas: the palette, 6 glyphs + 25 rows as DATA" || fail ".bas: $TMS"
tkey Escape
tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "c64.seq"; wait_for 0.4 "typed"; key Return; wait_for 1.5 "imported"; dk_park; dk_settle; tm_read
cell_click 1 0; C_S1=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 2 0; C_S2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 3 0; C_S3=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 1 1; C_S4=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 4 1; C_S5=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
TMGF=$(grep -m1 '^TMG ' "$DK_DUMP" | sed 's/.*|//')
[[ "$G_COLS $G_ROWS $G_KIND|$TMGF" == "40 25 2|PETSCII shifted 8x8" ]] && pass "IMPORT .seq: a 40 x 25 PETSCII layer, the lower case set" || fail ".seq layer: $G_COLS x $G_ROWS kind $G_KIND font [$TMGF]"
[[ "$C_S1|$C_S2|$C_S3|$C_S4|$C_S5" == "1 2 6|66 2|131 2|88 1|49 1" ]] && pass "... printed as a C=64 does: red A b, reversed C, CR ends RVS, white x (88), the cursor right twice, 1" || fail ".seq cells: [$C_S1] [$C_S2] [$C_S3] [$C_S4] [$C_S5]"
screenshot "textmode-petscii"
tm_pick 2 1
cell_click 1 0; C_K=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6); PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_KIND $G_COLS $G_CH|$C_K|$PAL" == "1 80 16|1 8 1|TMPAL 16 000000 0000AA "* ]] && pass "kind ANSI on the edited layer: 80 x 25 of 8 x 16, EGA, the cells moved to the nearest colours (red -> 8, blue -> 1)" || fail "PETSCII -> ANSI: kind $G_KIND $G_COLS cols ch $G_CH cell [$C_K] [$PAL]"
tkey ctrl+z
cell_click 1 0; C_K=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6); PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_KIND $G_COLS $G_CH|$C_K|$PAL" == "2 40 8|1 2 6|TMPAL 16 000000 FFFFFF "* ]] && pass "Ctrl+Z: PETSCII again, its palette and colours back" || fail "undo kind: kind $G_KIND $G_COLS cols ch $G_CH cell [$C_K] [$PAL]"
tkey Escape
assert_no_crash
[[ -n "${QA_TM_KEEP:-}" ]] || rm -rf "${TM_IMP:?}"
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""

info "=== TEXTMODE ART: done ==="
