#!/bin/bash
# =============================================================================
# dialog-arrow-cursor.sh - QA test: a dialog that runs its own loop shows the
# arrow, not the tool's cursor (QB64-PE 4.8.1, 2026-12-18).
#
# A bare _MOUSESHOW put the arrow back up to QB64-PE 4.8.0; since 4.8.1 (#844) it
# only shows the cursor again, in whatever shape was set last. PALETTE > COLOR
# PICKER draws a frame with the menu gone before its dialog opens, so over the
# canvas the Brush's cursor was set - and stayed for the whole dialog.
#   - over the menu bar the arrow, over the canvas (Brush) another cursor
#   - PALETTE > COLOR PICKER picked with the pointer over the canvas: the arrow
#   - Escape: the Brush's cursor is back over the canvas
#   - ... and stays while the mouse moves there: macOS 26 put the arrow back on the
#     first move inside the window, in any QB64-PE program (Rick 2026-12-20: "yes it
#     turns into a regular arrow"; native/mac_cursor.h)
#   - no bare _MOUSESHOW is left in DRAW's sources
# The cursor is read from the system: the X server (QA/fixtures/x-cursor.py), or
# NSCursor on a Mac (QA/fixtures/mac-cursor.js).
# QA-OS: linux macos
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
info "=== A dialog shows the arrow, not the tool's cursor ==="

DA_DUMP="$DRAW_ROOT/QA/.dock-dump.txt"
da_cursor() { # w h hotx hoty hash [name]
    if [[ "$(uname)" == Darwin ]]; then osascript -l JavaScript "$DRAW_ROOT/QA/fixtures/mac-cursor.js" 2>/dev/null
    else python3 "$DRAW_ROOT/QA/fixtures/x-cursor.py" 2>/dev/null; fi
}

da_bare=$(cd "$DRAW_ROOT" && grep -nE "^[^'\"]*_MOUSESHOW[[:space:]]*(:|'|\r?$)" DRAW.BAS {CFG,CORE,GUI,INPUT,OUTPUT,TOOLS,PIXEL-COACH}/*.B[IM] 2>/dev/null)
[[ -z "$da_bare" ]] && pass "no bare _MOUSESHOW in DRAW's sources" || fail "bare _MOUSESHOW (keeps the last cursor shape since QB64-PE 4.8.1): $da_bare"

canvas_focus b
hover $(( WORK_LEFT + 12 )) 6; wait_for 0.4 "over the menu bar"
DA_ARROW=$(da_cursor)
hover "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.4 "over the canvas"
DA_BRUSH=$(da_cursor)
info "menu bar: $DA_ARROW | canvas: $DA_BRUSH"
if [[ -z "$DA_ARROW" || "$DA_ARROW" == "$DA_BRUSH" ]]; then
    fail "the Brush's cursor over the canvas is not told from the arrow"; exit 0
fi
pass "the Brush has its own cursor over the canvas"

# the PALETTE menu: the root whose rows hold COLOR PICKER (1505)
da_rows=""
for (( x = WORK_LEFT + 12; x < WORK_LEFT + 520; x += 14 )); do
    click "$x" 6; wait_for 0.3 "a menu"
    da_rows=$(grep -m1 '^MENUI ' "$DA_DUMP")
    [[ " $da_rows " == *" 1505 "* ]] && break
    key Escape; wait_for 0.2 "closed"
done
if [[ " $da_rows " != *" 1505 "* ]]; then fail "no menu has COLOR PICKER"; exit 0; fi
read -r _ DA_MX DA_MY DA_MW _ <<< "$(grep -m1 '^MENU ' "$DA_DUMP")"
da_y=$(( DA_MY + 1 )) # rows 12 px, dividers 5
for a in ${da_rows#MENUI}; do
    [[ "$a" == 1505 ]] && break
    (( a == 0 )) && da_y=$(( da_y + 5 )) || da_y=$(( da_y + 12 ))
done
info "COLOR PICKER at y $(( da_y + 6 )) of the menu $DA_MX,$DA_MY"
click $(( DA_MX + 30 )) $(( da_y + 6 )); wait_for 0.8 "the colour picker"
screenshot "colour-picker"
da_now=$(da_cursor)
[[ "$da_now" == "$DA_ARROW" ]] && pass "the colour picker shows the arrow" || fail "the colour picker shows another cursor [$da_now], the arrow is [$DA_ARROW]"

key Escape; wait_for 0.6 "picker closed"
hover "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.5 "over the canvas again"
da_now=$(da_cursor)
[[ "$da_now" == "$DA_BRUSH" ]] && pass "after it the Brush's cursor is back" || fail "after the picker the canvas shows [$da_now], the Brush's is [$DA_BRUSH]"
for da_i in 1 2 3; do
    hover $(( CANVAS_CX + da_i * 12 )) "$CANVAS_CY"; wait_for 0.5 "moved inside the canvas"
done
da_now=$(da_cursor)
[[ "$da_now" == "$DA_BRUSH" ]] && pass "it stays while the mouse moves inside the canvas" || fail "after moving inside the canvas it shows [$da_now], the Brush's is [$DA_BRUSH]"
assert_no_crash
