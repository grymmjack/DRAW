#!/usr/bin/env bash
# =============================================================================
# browser-panel.sh - the BROWSER panel (GUI/BROWSER-FORM), with the look and the
# parts of OPEN: places, path, FIND, views, sorting, the right-click menu (NEW
# FOLDER, RENAME, DELETE asks), and typing in it is not a DRAW shortcut.
# Works in a scratch HOME: places and trash are not the user's.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 BROWSER_DEFAULT_VIEW_MODE=1 BROWSER_DEFAULT_PREVIEW_OPEN=-1
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.brf"
info "=== BROWSER panel ==="

FW_DIR="/tmp/draw-qa-bp-$$"; A="$FW_DIR/art"
mkdir -p "$FW_DIR/home" "$FW_DIR/data" "$A/sub one/deep" "$A/zoo"
magick -size 48x32 gradient:red-blue "PNG32:$A/big.png"
magick -size 16x16 xc:lime "PNG32:$A/apple.png"
magick -size 20x10 xc:red "PNG32:$A/Banana.png"
echo x > "$A/.secret.png"; fw_hide "$A/.secret.png"
touch -d '3 days ago' "$A/apple.png"; touch -d '40 days ago' "$A/Banana.png"
OLD_HOME="$HOME"; OLD_XDG="${XDG_DATA_HOME-__unset__}"
export HOME="$FW_DIR/home" XDG_DATA_HOME="$FW_DIR/data" DRAW_DATA_DIR="$FW_DIR/data/DRAW"
draw_quit; draw_settle
DRAW_TEST_OPTIONS+=" --option BROWSER_DEFAULT_FOLDER=$A"
draw_launch 15
wait_for 1.0 "DRAW up"
dk_begin; dk_park; dk_settle
tool() { awk '$1=="VIEW" {print $5; exit}' "$DK_DUMP"; }
opens() { awk '$1=="BROWSERS" {print $11; exit}' "$DK_DUMP"; }
menu_row() { # VALUE LABEL: a row of the right-click menu
    local x y w h i # (the menu writes its rows to a file of its own)
    for i in $(seq 1 20); do read -r _ _ x y w h <<< "$(tr -d '\r' < "$DK_DUMP.modal" 2>/dev/null | grep -m1 "^ROW $1 ")"; [[ -n "$h" ]] && break; sleep 0.1; done
    [[ -n "$h" ]] || { fail "no $2 in the menu"; screenshot "bp-no-menu"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "$2"
}

fw_open "the panel"
fw_is FLWP "$A" "it starts in the folder set for it"
[[ "$(fw_first 1)|$(fw_first 2)|$(fw_first 3)|$(fw_first 5)" == "sub one|zoo|apple.png|big.png" ]] && pass "folders first, then the names" || fail "order: $(fw_first 1)|$(fw_first 2)|$(fw_first 3)|$(fw_first 5)"
screenshot "panel"

# ----- a file, sorting, views -----
fw_file big.png; fw_is FLWS "1 *" "a click chooses it"; fw_is FLWD "1 *" "it has a preview"
[[ "$(opens)" == 0 ]] && pass "one click opens nothing" || fail "opens $(opens)"
fw_file apple.png ctrl; fw_is FLWS "2 *" "Ctrl+click: two"
fw_click S_3; fw_is FLWV "* 3 0 *" "DATE: the newest first"
fw_click S_3; fw_is FLWV "* 3 1 *" "DATE again: turned around"
fw_click S_0; fw_is FLWV "* 0 1 *" "NAME"
fw_click VIEW_2; fw_is FLWV "2 *" "PICTURES"; wait_for 0.5 "thumbnails"; screenshot "panel-pictures"
fw_click VIEW_0; fw_is FLWV "0 *" "LIST"
fw_click VIEW_1; fw_is FLWV "1 *" "DETAILS"
fw_click HID; fw_has .secret.png && pass "HIDDEN FILES shows them" || fail "no hidden file"
fw_click HID; fw_has .secret.png && fail "still shows them" || pass "and hides them"

# ----- FIND and the path: typing is theirs, not DRAW's -----
T0=$(tool)
fw_click FIND; type_text "ban"; wait_for 0.4 "typed"; dk_settle
[[ "$(fw_first 1)" == Banana.png && -z "$(fw_first 2)" ]] && pass "FIND finds" || fail "found: $(fw_first 1) $(fw_first 2)"
[[ "$(tool)" == "$T0" ]] && pass "its letters pick no tool" || fail "the tool went $T0 -> $(tool)"
key Escape; wait_for 0.3 "FIND empty"; fw_has zoo && pass "Esc empties it" || fail "still filtered"
fw_click CTYPE; key ctrl+a; type_text "$A/nowhere"; key Return; wait_for 0.3 "no such folder"
fw_is FLWP "$A" "a path that isn't there goes nowhere"
key Escape; wait_for 0.2 "out of it"
fw_click CTYPE; key ctrl+a; type_text "$A/zoo"; key Return; fw_is FLWP "$A/zoo" "a typed path goes there"
fw_click UP; fw_is FLWP "$A" "UP"
fw_file "sub one" double_click; fw_is FLWP "$A/sub one" "double-click goes in"
fw_click BACK; fw_is FLWP "$A" "BACK"
fw_click FWD; fw_is FLWP "$A/sub one" "FORWARD"
fw_click BACK; fw_is FLWP "$A" "BACK again"
dk_park; key m; wait_for 0.3 "m"; dk_settle
[[ "$(tool)" != "$T0" ]] && pass "with no box active, keys are DRAW's again" || fail "m picked no tool ($(tool))"

# ----- new folder, rename, delete -----
fw_click MK; bx_wait "NEW FOLDER"; key ctrl+a; type_text "made here"; key Return; bx_gone; wait_for 0.4 "made"
[[ -d "$A/made here" ]] && pass "NEW FOLDER makes it" || fail "no folder"
fw_file big.png right_click; screenshot "panel-menu"; menu_row 2 "RENAME"; bx_wait "RENAME"
key ctrl+a; type_text "large.png"; key Return; bx_gone; wait_for 0.4 "renamed"
[[ -f "$A/large.png" && ! -f "$A/big.png" ]] && pass "RENAME renames" || fail "not renamed"
fw_file large.png right_click; menu_row 7 "DELETE"; bx_wait "DELETE"; key Escape; bx_gone
[[ -f "$A/large.png" ]] && pass "DELETE asks, and Esc keeps it" || fail "Esc deleted it"
fw_file large.png right_click; menu_row 7 "DELETE"; bx_wait "DELETE"; bx_click B0; bx_gone; wait_for 0.5 "deleted"
[[ ! -e "$A/large.png" ]] && fw_trashed "$FW_DIR" large.png && pass "DELETE puts it in the trash" || fail "not in the trash"
fw_file zoo right_click; menu_row 5 "ADD TO MY PLACES"
fw_read; Z=; while IFS= read -r l; do [[ "$l" == "FLWL "* && "$(fw_unix "${l##*|}")" == "$A/zoo" ]] && Z=1; done <<< "$FWT"; [[ -n "$Z" ]] && pass "ADD TO MY PLACES" || fail "zoo is not among the places"

# ----- a file opens -----
fw_file apple.png double_click; wait_for 1.0 "opened"; dk_settle
[[ "$(opens)" == 1 ]] && pass "double-click opens it" || fail "opens $(opens)"
screenshot "panel-opened"
assert_no_crash

draw_quit; draw_settle
export HOME="$OLD_HOME"; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"
unset DRAW_DATA_DIR
[[ "$FW_DIR" == /tmp/draw-qa-bp-* ]] && rm -r "$FW_DIR"
info "=== BROWSER panel: done ==="
