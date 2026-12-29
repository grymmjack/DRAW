#!/bin/bash
# =============================================================================
# text-font-keys.sh - QA test: T is the Text tool with the font in the Text bar, Shift+T with
# the tiny font, Ctrl+T with a font file of one's own (loaded by a middle-click on the Text
# button). The three did the same (2026-12-29). The file is known after a restart, too.
# Dump: TBFONT <size> <tiny> <own> <name>; BTN toolbox ... text x y w h
# QA-LAUNCH: self   (its own data folder: DRAW_OWN_FONTS.txt)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE FONT_DEFAULT_FONT="QB64 8x16"
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== T, Shift+T, Ctrl+T ==="
DS="$DRAW_ROOT/QA/.text-font-$$"; mkdir -p "$DS/data" "$DS/one" "$DS/two"
# (a name the list does not have, and one it has with another font behind it)
cp "$DRAW_ROOT/ASSETS/FONTS/AMIGA/alagard.ttf" "$DS/one/zzmine.ttf"; cp "$DRAW_ROOT/ASSETS/FONTS/AMIGA/gods-amiga.ttf" "$DS/two/alagard.ttf"
export DRAW_DATA_DIR="$DS/data"; W="$DS"; [[ "${QA_OS:-}" == Windows ]] && { W="$(cygpath -m "$DS")"; DRAW_DATA_DIR="$W/data"; }
draw_launch 15; dk_begin
rd() { dk_settle; SZ="" TINY="" OWN="" NAME=""; read -r _ SZ TINY OWN NAME <<< "$(grep -m1 '^TBFONT ' "$DK_DUMP")"; }
is() { [[ "$2" == "$3" ]] && pass "$1: $2" || fail "$1: '$2', not '$3'"; }
own() { # the Text button's middle-click, a folder, the one file in it
    read -r X Y BW BH <<< "$(awk '$1 == "BTN" && $2 == "toolbox" && $6 == "text" { print $7, $8, $9, $10; exit }' "$DK_DUMP")"
    middle_click $(( X + BW / 2 )) $(( Y + BH / 2 )); wait_for 1.5 "the file window"
    key ctrl+l; wait_for 0.4 "the path"; key ctrl+a; type_text "$1"; wait_for 0.3 "typed"; key Return; wait_for 1.2 "the folder"
    key End; wait_for 0.5 "its file"; key Return; wait_for 1.5 "loaded"; rd; }

key b; key t; wait_for 0.5 "T"; rd; BAR="$NAME"; is "T: neither tiny nor own" "$TINY $OWN" "0 0"
key b; key ctrl+t; wait_for 0.5 "Ctrl+T, no font of one's own yet"; rd; is "Ctrl+T without a font: the bar's stays" "$NAME" "$BAR"
key b; key shift+t; wait_for 0.5 "Shift+T"; rd
[[ "$NAME" == Tiny5* && "$TINY" == 1 ]] && pass "Shift+T: $NAME" || fail "Shift+T: $NAME, tiny $TINY"
is "at a size of whole pixels" $(( SZ % 8 )) 0

own "$W/one"; is "a middle-click takes a font file" "$NAME $OWN" "zzmine 1"; screenshot "own-font"
key b; key shift+t; wait_for 0.5 "Shift+T"; rd; [[ "$NAME" == Tiny5* ]] && pass "Shift+T: tiny again" || fail "Shift+T: $NAME"
key b; key t; wait_for 0.4 "T"; rd; [[ "$NAME" == Tiny5* ]] && pass "T keeps the bar's font" || fail "T: $NAME"
key b; key ctrl+t; wait_for 0.5 "Ctrl+T"; rd; is "Ctrl+T: one's own again" "$NAME $OWN" "zzmine 1"
own "$W/two"; is "a file with a name that is taken" "$NAME" "alagard (2)"

# a text in it: both letters and font are there after a restart
dk_dump_area() { read -r _ CX CY CW CH <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
dk_dump_area; click $(( CX + CW / 3 )) $(( CY + CH / 3 )); wait_for 0.4 "a text"; type_text "AB"; wait_for 0.4 "typed"; key Escape; rd
is "typed in it" "$NAME" "alagard (2)"
draw_quit; draw_settle; draw_launch 15; dk_begin
key b; key ctrl+t; wait_for 0.6 "Ctrl+T after a restart"; rd; is "after a restart Ctrl+T knows it" "$NAME $OWN" "alagard (2) 1"
assert_no_crash
case "$DS" in "$DRAW_ROOT"/QA/.text-font-*) rm -rf "$DS" ;; esac
unset DRAW_DATA_DIR
