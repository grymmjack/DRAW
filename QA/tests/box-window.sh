#!/bin/bash
# =============================================================================
# box-window.sh - QA test: the small shared boxes as UX windows (GUI/BOX-WINDOW)
#   quit / new with unsaved changes: SAVE, DON'T SAVE and a way back; a cancelled save stops it;
#   first letters, arrows, Esc; a message's COPY THE TEXT; a value's hint; a box over a window;
#   last: quit + SAVE writes the file and ends DRAW
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== The small boxes ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "box-fail"; }; }
NI="$DK_DUMP.newimg"
alive() { kill -0 "$DRAW_PID" 2>/dev/null; }
fx_own_data
key b; wait_for 0.3 "brush"; drag $(vx_xy 30 30) $(vx_xy 90 60); wait_for 0.5 "a stroke"

info "--- quit ---"
key ctrl+q; bx_wait "QUIT DRAW"; screenshot "box-quit"
is "$(bx_v BOXT)" "This picture has changes*" "what it says"; is "$(bx_v BOXH)" "ENTER: SAVE.  ESC: BACK TO DRAW" "the hint"
key Right; wait_for 0.3 "right"; is "$(bx_v BOXH)" "ENTER: DON'T SAVE*" "the arrow moves on"
key Escape; bx_gone; is "$(bx_v BOXV)" 2 "Esc is BACK TO DRAW"; alive && pass "DRAW is still there" || fail "DRAW ended"
key ctrl+q; bx_wait "QUIT DRAW"; key b; bx_gone; is "$(bx_v BOXV)" 2 "B presses BACK TO DRAW"
key ctrl+q; bx_wait "QUIT DRAW"; bx_click B2; bx_gone; is "$(bx_v BOXV)" 2 "a click on it"

info "--- new ---"
rm -f "$NI"; key ctrl+n; bx_wait "NEW IMAGE"; key s; bx_gone; is "$(bx_v BOXV)" 0 "S presses SAVE"
wait_real 2.0 "the save dialog"; screenshot "box-save-dialog"; key Escape; wait_real 0.5 "Esc leaves its name field"; key Escape; wait_real 1.0 "Esc closes it"
[[ -f "$NI" ]] && fail "NEW IMAGE opened after a cancelled save" || pass "a cancelled save stops it"
key ctrl+n; bx_wait "NEW IMAGE"; key d; bx_gone; is "$(bx_v BOXV)" 1 "D presses DON'T SAVE"
for i in $(seq 1 20); do [[ -f "$NI" ]] && break; sleep 0.1; done
[[ -f "$NI" ]] && pass "NEW IMAGE opens" || fail "no NEW IMAGE"; key Escape; wait_for 0.6 "closed"

info "--- a message ---"
vx_cmd "New Window"; bx_wait "MULTIPLE WINDOWS"; screenshot "box-message"
is "$(bx_v BOXH)" "ENTER: OK" "one way on"
key c; wait_for 0.4 "copied"; bx_read; is "$BX_ON $(bx_v BOXH)" "1 THE TEXT IS ON THE CLIPBOARD" "C copies, the box stays"
if [[ -n "${QA_IN_XVFB:-}" ]] && command -v xclip >/dev/null; then is "$(timeout 3 xclip -selection clipboard -o | tr '\n' '|')" "Multiple Windows|Opening multiple DRAW windows is turned off.*" "the clipboard"; fi
key Escape; bx_gone

info "--- a value ---"
vx_cmd "Resize Canvas"; bx_wait "RESIZE CANVAS"; screenshot "box-value"
key ctrl+a; type_text "160x"; wait_for 0.4 "160x"; is "$(bx_v BOXH)" "AND THE HEIGHT?" "what is wrong"
key Return; wait_for 0.3 "Enter"; bx_read; is "$BX_ON" 1 "Enter waits"
type_text "2*60"; wait_for 0.4 "a sum"; is "$(bx_v BOXH)" "160 X 120 PIXELS" "the sum"; bx_click CANCEL; bx_gone; is "$(bx_v BOXV)" "" "CANCEL gives nothing"

info "--- over a window ---"
fx_open "blur..." BLUR && {
    fx_click SAVE; bx_wait "SAVE PRESET"; type_text "Soft Glow"; wait_for 0.3 "a name"; key Return Return; bx_gone; wait_for 0.5 "saved"
    fx_click SAVE; bx_wait "SAVE PRESET"; key ctrl+a; type_text "Soft Glow"; wait_for 0.4 "again"; screenshot "box-name-taken"
    is "$(bx_v BOXH)" "THERE IS ONE WITH THIS NAME" "it says so"; bx_click REPLACE; bx_gone; is "$(bx_v BOXV)" "Soft Glow" "REPLACE IT"
    fx_click DEL; bx_wait "DELETE PRESET"; screenshot "box-delete"; is "$(bx_v BOXH)" "ENTER: DELETE.  ESC: KEEP IT" "its buttons"
    key k; bx_gone; [[ -n "$(find "$FX_DATA" -name 'Soft Glow.uxp')" ]] && pass "K keeps it" || fail "it is gone"
    wait_for 0.4 "back"; fx_read; is "$FX_ON" 1 "the window under it is still open"
    fx_click DEL; bx_wait "DELETE PRESET"; key Return; bx_gone; wait_for 0.4 "deleted"
    [[ -z "$(find "$FX_DATA" -name 'Soft Glow.uxp')" ]] && pass "Enter deletes it" || fail "the preset is still there"
    fx_read; is "$FX_ON" 1 "the window is there"; fx_click CANCEL
}
assert_no_crash

info "--- quit + save ---"
key ctrl+q; bx_wait "QUIT DRAW"; key Return; bx_gone; wait_real 2.0 "the save dialog"
type_text "$FX_DATA/kept.draw"; wait_real 0.4 "typed"; key Return Return
bx_wait "CANVAS RECORDING"; is "$(bx_v BOXH)" "ENTER: KEEP IT.  ESC: SAVE WITHOUT IT" "it asks about the recording"; key Return
for i in $(seq 1 60); do alive || break; sleep 0.1; done
[[ -s "$FX_DATA/kept.draw" ]] && pass "SAVE wrote the picture" || { fail "nothing was saved"; screenshot "box-quit-save"; }
alive && { fail "DRAW did not quit after the save"; screenshot "box-quit-save"; } || pass "and DRAW quit"
fx_own_data_end; vx_done
