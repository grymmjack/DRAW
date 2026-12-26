#!/usr/bin/env bash
# =============================================================================
# save-as-folder.sh - SAVE AS opens in the folder last saved to, for a .draw as for a
# picture (Rick, 2026-12-26), with the .draw's own name in it. Works in a scratch HOME.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== SAVE AS: the folder ==="

SF="/tmp/draw-qa-saf-$$"; mkdir -p "$SF/home" "$SF/data" "$SF/first" "$SF/last"
OLD_HOME="$HOME"; OLD_XDG="${XDG_DATA_HOME-__unset__}"
export HOME="$SF/home" XDG_DATA_HOME="$SF/data" DRAW_DATA_DIR="$SF/data/DRAW"
draw_quit; draw_settle; draw_launch 15
wait_for 1.0 "DRAW up"
rm -f "$FW_DUMPF"
rec_no() { bx_read; [[ "$BX_ON" == 1 && "$BX_TITLE" == "CANVAS RECORDING" ]] && { key Escape; bx_gone; }; return 0; }
save_as() { # FOLDER NAME
    key ctrl+shift+s; wait_for 0.6 "Save As"; rec_no; fw_open "Save As"
    fw_go "$1"; fw_click NAME; key ctrl+a; type_text "$2"; key Return; fw_gone; wait_for 1.0 "saved"; rec_no
}
canvas_focus b
drag $(( CANVAS_CX - 20 )) "$CANVAS_CY" $(( CANVAS_CX + 20 )) "$CANVAS_CY"; wait_for 0.4 "a stroke"

save_as "$SF/first" doc.draw
[[ -s "$SF/first/doc.draw" ]] && pass "a .draw in the first folder" || fail "no doc.draw"
save_as "$SF/last" pic.png
[[ -s "$SF/last/pic.png" ]] && pass "a picture in the other folder" || fail "no pic.png"

key ctrl+shift+s; wait_for 0.6 "Save As"; rec_no; fw_open "SAVE AS"
fw_is FLWP "$SF/last" "SAVE AS opens in the folder last saved to"
key Escape; fw_gone

# the document is the .draw of the first folder: SAVE PROJECT AS goes to the last folder too
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$SF/first/doc.draw"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "DRAW up with doc.draw"
rm -f "$FW_DUMPF"
key question; wait_for 1.0 "the command palette"; type_text "save project as"; wait_for 0.6 "typed"; key Return
wait_for 0.6 "Save Project As"; rec_no; fw_open "SAVE PROJECT AS"
fw_is FLWP "$SF/last" "SAVE PROJECT AS opens there too, not beside the .draw"
fw_is FLWN "doc*" "with the document's own name"
key Escape; fw_gone
assert_no_crash
assert_window_exists

draw_quit; draw_settle
export HOME="$OLD_HOME"; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"
unset DRAW_DATA_DIR
[[ "$SF" == /tmp/draw-qa-saf-* ]] && rm -r "$SF"
