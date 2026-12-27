#!/bin/bash
# =============================================================================
# textmode-art-sessions.sh — QA test: TEXTMODE ART, undo across sessions + the .draw round trip, the char map, a TheDraw face
# (split from textmode-art.sh; helpers: QA/textmode-art-lib.sh)
#
# QA-COV-AS: textmode-art   (split from it: its coverage until the map is rebuilt)
# QA-TIMEOUT: 360
# QA-LAUNCH: self   (it starts DRAW with its own arguments)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-art-lib.sh"

info "=== TEXTMODE ART: sessions ==="
# --- undo: Ctrl+Z / Ctrl+Y while editing, one global step per session, .draw round trip ---------
TM_DIR="/tmp/draw-qa-textmode-$$"; mkdir -p "$TM_DIR"
magick -size 640x400 xc:none "PNG32:$TM_DIR/tm.png"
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
key Return Return; wait_for 1.0 "a TDF face picked"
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
key Return Return; wait_for 1.0 "picked as it opened"; dk_park; dk_settle
read -r _ TDF_FACE2 _ <<< "$(grep -m1 '^TMTDF ' "$DK_DUMP")"
[[ "$TDF_FACE2" == "$TDF_FACE" ]] && pass "the TheDraw Fonts dialog opens on the face in use ($TDF_FACE)" || fail "dialog reopened on face $TDF_FACE2, in use $TDF_FACE"
assert_no_crash
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""
info "=== TEXTMODE ART (sessions): done ==="
