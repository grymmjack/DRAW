#!/bin/bash
# =============================================================================
# textmode-art-edit.sh — QA test: TEXTMODE ART, the editing keys: rows / columns, colour keys, F-key sets, blocks, block ops, stamps, rotate / flip
# (split from textmode-art.sh; helpers: QA/textmode-art-lib.sh)
#
# QA-COV-AS: textmode-art   (split from it: its coverage until the map is rebuilt)
# QA-TIMEOUT: 600   # Linux ~130-150 s; Windows (thinkpad) ~3x
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-art-lib.sh"

info "=== TEXTMODE ART: editing keys ==="
dk_begin
# the state textmode-art.sh ends its cursor part in: a TEXTMODE layer edited at (3, 3),
# row 1 "..HEO", row 3 "TEXTMODE ART", FG 15 on a clear BG, F-key set 5
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; cv_click 20 20
cell_click 2 1; ttype "HEO"
cell_click 0 3; ttype "TEXTMODE ART"
cell_click 3 3
[[ "$(tr_row 1 | cut -c1-8)|$(tr_row 3 | cut -c1-12)|$G_CC $G_CR" == "..HEO...|TEXTMODE.ART|3 3" ]] && pass "setup: a TEXTMODE layer with HEO / TEXTMODE ART, the cursor on (3, 3)" || fail "setup: [$(tr_row 1 | cut -c1-8)] [$(tr_row 3 | cut -c1-12)] cursor $G_CC,$G_CR"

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


info "=== TEXTMODE ART (editing keys): done ==="
