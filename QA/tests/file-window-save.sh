#!/usr/bin/env bash
# =============================================================================
# file-window-save.sh - SAVE and CHOOSE A FOLDER (GUI/FILE-WINDOW): the type buttons and the
# name's ending, what stops it, REPLACE IT over a file that is there, a folder typed as the
# name, a folder chosen for EXPORT LAYERS. Works in a scratch HOME.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== FILE WINDOW: save, folder ==="

FW_DIR="/tmp/draw-qa-fws-$$"; A="$FW_DIR/art"
mkdir -p "$FW_DIR/home" "$FW_DIR/data" "$A/inside"
magick -size 16x16 xc:lime "PNG32:$A/there.png"; cp "$A/there.png" "$FW_DIR/keep.png"
magick -size 16x16 xc:red "GIF:$A/old.gif"
OLD_XDG="${XDG_DATA_HOME-__unset__}"
fw_home "$FW_DIR/home"; export XDG_DATA_HOME="$FW_DIR/data" DRAW_DATA_DIR="$FW_DIR/data/DRAW"
draw_quit; draw_settle; draw_launch 15
wait_for 1.0 "DRAW up"
rm -f "$FW_DUMPF"
canvas_focus b
drag $(( CANVAS_CX - 20 )) "$CANVAS_CY" $(( CANVAS_CX + 20 )) "$CANVAS_CY"; wait_for 0.4 "a stroke"

key ctrl+shift+s; fw_open "Save As"
[[ "$FW_MODE" == 1 ]] && pass "it is SAVE" || fail "mode $FW_MODE"
fw_go "$A"; fw_is FLWP "$A" "in the folder"

# ----- the name -----
fw_click NAME; key ctrl+a; key BackSpace; wait_for 0.2 "no name"
fw_is FLWK 0 "no name: SAVE waits"; fw_is FLWH "IT NEEDS A NAME" "it says so"
type_text "a?b"; fw_is FLWH "A NAME CAN'T HAVE ?" "a sign that can't be in a name"
key ctrl+a; type_text "mine"; fw_is FLWK 1 "a name: ready"
fw_type ".PNG"; fw_is FLWG "$A/mine.png" "the type gives the ending"
fw_is FLWH "ONE FLAT PICTURE, EXACT COLORS" "what a .png keeps"
fw_type ".DRAW"; fw_is FLWG "$A/mine.draw" "another type, another ending"
fw_is FLWH "KEEPS LAYERS*" "what a .draw keeps"
screenshot "save"
fw_click NAME; key ctrl+a; type_text "mine.gif"
grep -q '^FLWY 1 .* \.GIF$' <<< "$(fw_read; echo "$FWT")" && pass "an ending typed picks its type" || fail "$(grep '^FLWY 1' <<< "$FWT")"
fw_type ".PNG"; fw_is FLWN "mine" "a type picked takes the old ending off"

# ----- over a file -----
fw_file there.png; fw_is FLWN "there.png" "a click on a file takes its name"
fw_is FLWK 2 "that file is there: REPLACE IT"; fw_is FLWH "THERE IS A FILE WITH THIS NAME" "it says why"
screenshot "replace"
fw_click KEEP; fw_gone && pass "CANCEL closes it"
cmp -s "$A/there.png" "$FW_DIR/keep.png" && pass "the file is as it was" || fail "the file changed"
rec_no() { bx_read; [[ "$BX_ON" == 1 && "$BX_TITLE" == "CANVAS RECORDING" ]] && { key Escape; bx_gone; }; return 0; } # (a .draw asks about its recording)
key ctrl+shift+s; fw_open "Save As again"; fw_go "$A"; fw_file there.png; fw_click REPLACE; fw_gone; wait_for 1.0 "the question about the recording"; rec_no; wait_for 1.0 "saved" # (it is asked first, then the file is written)
cmp -s "$A/there.png" "$FW_DIR/keep.png" && fail "REPLACE IT did not write" || pass "REPLACE IT writes it"
rec_no
assert_no_crash

# ----- a folder typed as the name, a whole path -----
wait_for 0.5 "settled"; rec_no; key ctrl+shift+s; wait_for 0.6 "Save As"; rec_no; fw_open "a third time"; fw_click NAME; key ctrl+a; type_text "$A/inside"; key Return
fw_is FLWP "$A/inside" "a folder as the name goes there"
fw_click NAME; key ctrl+a; type_text "$A/whole.draw"; fw_is FLWG "$A/whole.draw" "a whole path is used as it is"
key Return Return; fw_gone; wait_for 0.8 "saving"; rec_no; wait_for 1.0 "saved"
[[ -s "$A/whole.draw" ]] && pass "Enter saves there" || fail "no whole.draw"
key Escape

# ----- choose a folder (EXPORT LAYERS' BROWSE) -----
EL_F="$DK_DUMP.expl"; rm -f "$EL_F"
dk_park; key question; wait_for 1.0 "the command palette"; type_text "export layers"; wait_for 0.6 "typed"; key Return
for i in $(seq 1 30); do grep -q '^EXPL 1' "$EL_F" 2>/dev/null && break; sleep 0.1; done
read -r _ _ cx cy cw ch _ <<< "$(grep -m1 '^EXPLC BROWSE ' "$EL_F")"
click $(( cx + cw / 2 )) $(( cy + ch / 2 )); fw_open "BROWSE"
[[ "$FW_MODE" == 2 ]] && pass "it is CHOOSE A FOLDER" || fail "mode $FW_MODE"
fw_go "$A"; screenshot "folder"
fw_is FLWK 1 "a folder can be used at once"
fw_has inside && pass "folders are listed" || fail "no folder 'inside'"
fw_has there.png && fail "a file is in the list" || pass "files are not"
fw_file inside; fw_is FLWH "$A/inside" "the chosen folder is what is used"
fw_click OK; fw_gone
wait_for 0.5 "back"; screenshot "folder-taken"
D="$(tr -d '\r' < "$EL_F" | grep -o '|DEST=[^|]*' | head -1)"; [[ "$(fw_unix "${D#|DEST=}")" == "$A/inside" ]] && pass "EXPORT LAYERS has the folder" || fail "not in the window: $(grep -m1 DEST "$EL_F")"
key Escape; wait_for 0.3 "closed"

draw_quit; draw_settle
fw_home_end; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"
unset DRAW_DATA_DIR
[[ "$FW_DIR" == /tmp/draw-qa-fws-* ]] && rm -r "$FW_DIR"
