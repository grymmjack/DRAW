#!/usr/bin/env bash
# =============================================================================
# file-window-open.sh - OPEN (GUI/FILE-WINDOW): the folder, going about in it, what can be
# done with the files, the preview. Works in a scratch HOME: places, trash and
# ~/.file-dialog.cfg are not the user's.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== FILE WINDOW: open ==="

FW_DIR="/tmp/draw-qa-fw-$$"; A="$FW_DIR/art"
mkdir -p "$FW_DIR/home" "$FW_DIR/data" "$A/sub one" "$A/zoo" "$A/sub one/deep"
magick -size 48x32 gradient:red-blue "PNG32:$A/big.png"
magick -size 16x16 xc:lime "PNG32:$A/apple.png"
magick -size 20x10 xc:red "PNG32:$A/Banana.png"
echo hello > "$A/notes.txt"; echo x > "$A/.secret.png"; fw_hide "$A/.secret.png"
mkdir -p "$FW_DIR/kinds"; for k in page.tti pack.t42 cube.obj ship.glb; do echo x > "$FW_DIR/kinds/$k"; done
touch -d '3 days ago' "$A/apple.png"; touch -d '40 days ago' "$A/Banana.png"
OLD_XDG="${XDG_DATA_HOME-__unset__}"
fw_home "$FW_DIR/home"; export XDG_DATA_HOME="$FW_DIR/data" DRAW_DATA_DIR="$FW_DIR/data/DRAW"
draw_quit; draw_settle; draw_launch 15
wait_for 1.0 "DRAW up"
rm -f "$FW_DUMPF"

key ctrl+o; fw_open "File > Open"
[[ "$FW_MODE" == 0 ]] && pass "it is OPEN" || fail "mode $FW_MODE"
fw_go "$A"
fw_is FLWP "$A" "Ctrl+L, a path, Enter: there"
[[ "$(fw_first 1)|$(fw_first 2)|$(fw_first 3)|$(fw_first 4)|$(fw_first 5)" == "sub one|zoo|apple.png|Banana.png|big.png" ]] && pass "folders first, then the names, case ignored" || fail "order: $(fw_first 1)|$(fw_first 2)|$(fw_first 3)|$(fw_first 4)|$(fw_first 5)"
fw_has .secret.png && fail "a hidden file shows" || pass "hidden files stay hidden"
fw_is FLWK 0 "nothing chosen: OPEN waits"
screenshot "open-details"

# ----- what Ctrl+O lists: teletext pages and 3D models, too -----
fw_go "$FW_DIR/kinds"
for k in page.tti pack.t42 cube.obj ship.glb; do fw_has $k && pass "$k is listed" || fail "$k is not listed"; done
fw_go "$A"

# ----- a file, its preview -----
fw_file big.png
fw_is FLWS "1 *" "a click chooses it"
fw_is FLWD "1 *" "it has a preview"
fw_is FLWK 1 "OPEN is ready"
fw_file apple.png ctrl
fw_is FLWS "2 *" "Ctrl+click: two"
screenshot "open-two"

# ----- sorting, views -----
fw_click S_3; fw_is FLWV "* 3 0 *" "DATE: the newest first"
[[ "$(fw_first 3)" == Banana.png ]] && fail "the oldest came first" || pass "the oldest is not first"
fw_click S_3; fw_is FLWV "* 3 1 *" "DATE again: turned around"
[[ "$(fw_first 3)" == Banana.png ]] && pass "the oldest first" || fail "first is $(fw_first 3)"
fw_click S_0; fw_is FLWV "* 0 1 *" "NAME"
fw_click VIEW_2; fw_is FLWV "2 *" "PICTURES"; wait_for 0.5 "thumbnails"; screenshot "open-pictures"
fw_click VIEW_0; fw_is FLWV "0 *" "LIST"
fw_click VIEW_1; fw_is FLWV "1 *" "DETAILS"
key ctrl+h; wait_for 0.3 "hidden files"
fw_has .secret.png && pass "Ctrl+H shows hidden files" || fail "no hidden file"
key ctrl+h; wait_for 0.3 "hidden files off"

# ----- FIND -----
type_text "ban"; wait_for 0.4 "typing finds"
[[ "$(fw_first 1)" == Banana.png && -z "$(fw_first 2)" ]] && pass "just typing finds" || fail "found: $(fw_first 1) $(fw_first 2)"
fw_is FLWK 1 "the first match is chosen"
key Escape; wait_for 0.3 "FIND empty"
fw_read; [[ "$FW_ON" == 1 ]] && pass "Esc empties FIND first" || fail "Esc closed the window"
fw_has zoo && pass "everything is back" || fail "still filtered"

# ----- going about -----
fw_file "sub one" double_click; fw_is FLWP "$A/sub one" "double-click goes in"
key BackSpace; fw_is FLWP "$A" "Backspace: up"
fw_click BACK; fw_is FLWP "$A/sub one" "BACK"
fw_click FWD; fw_is FLWP "$A" "FORWARD"
C="$(fw_read; grep -E '^FLWC C_[1-9]' <<< "$FWT" | tail -2 | head -1 | cut -d' ' -f2)"
fw_click "$C"; fw_is FLWP "$FW_DIR" "a click on the path goes there"
fw_click CTYPE; type_text "$A/nowhere"; key Return; wait_for 0.3 "no such folder"
fw_is FLWH "THERE IS NO SUCH FOLDER" "a path that isn't there says so"
key Escape; fw_go "$A"

# ----- new folder, rename, copy, delete -----
fw_click MK; bx_wait "NEW FOLDER"
screenshot "new-folder"
key ctrl+a; type_text "made here"; key Return Return; bx_gone
wait_for 0.4 "made"; [[ -d "$A/made here" ]] && pass "NEW FOLDER makes it" || fail "no folder"
fw_file big.png; key F2; bx_wait "RENAME"
key ctrl+a; type_text "large.png"; key Return Return; bx_gone; wait_for 0.4 "renamed"
[[ -f "$A/large.png" && ! -f "$A/big.png" ]] && pass "F2 renames" || fail "not renamed"
key F2; bx_wait "RENAME"; key ctrl+a; type_text "apple.png"; key Return Return; bx_gone; wait_for 0.4 "taken"
[[ -f "$A/large.png" && "$(magick identify -format %w "$A/apple.png")" == 16 ]] && pass "never over another file" || fail "apple.png was replaced"
fw_is FLWH "THAT NAME IS TAKEN" "it says why"
fw_file large.png; key ctrl+c; fw_file zoo double_click; key ctrl+v; wait_for 0.5 "pasted"
[[ -f "$A/zoo/large.png" && -f "$A/large.png" ]] && pass "Ctrl+C, Ctrl+V copies" || fail "not copied"
key ctrl+v; wait_for 0.5 "again"; [[ -f "$A/zoo/large 2.png" ]] && pass "a second one gets a number" || fail "$(ls "$A/zoo")"
fw_file "large 2.png"; key Delete; bx_wait "DELETE"; screenshot "delete"
key Escape; bx_gone; [[ -f "$A/zoo/large 2.png" ]] && pass "KEEP IT keeps it" || fail "Esc deleted it"
wait_for 0.2 "back"; key Delete; bx_wait "DELETE"; bx_click B0; bx_gone; wait_for 0.5 "deleted"
[[ ! -e "$A/zoo/large 2.png" ]] && pass "DELETE takes it away" || fail "still there"
fw_trashed "$FW_DIR" "large 2.png" && pass "it is in the trash" || fail "not in the trash: $(find "$FW_DIR/data" -name '*.png' | head)"

# ----- the menu, then open one -----
fw_file large.png right_click; screenshot "menu"; key Escape; wait_for 0.3 "menu closed"
fw_read; [[ "$FW_ON" == 1 ]] && pass "Esc closes the menu, not the window" || fail "the window went too"
fw_click CANCEL; fw_gone && pass "CANCEL closes it"
snap_region $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 60 )) 120 120 before; SN_A="$SNAP_RESULT"
key ctrl+o; fw_open "again"; fw_go "$A"; fw_file large.png double_click; fw_gone && pass "double-click opens it"
wait_for 1.0 "loaded"; snap_region $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 60 )) 120 120 after
assert_regions_differ "$SN_A" "$SNAP_RESULT" "the picture is on the canvas"
key ctrl+o; fw_open "a third time"
fw_has_place "$A" && pass "the folder is under RECENT FOLDERS" || fail "no recent folder"
key Escape; fw_gone && pass "Esc closes it"

draw_quit; draw_settle
fw_home_end; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"
unset DRAW_DATA_DIR
[[ "$FW_DIR" == /tmp/draw-qa-fw-* ]] && rm -r "$FW_DIR"
