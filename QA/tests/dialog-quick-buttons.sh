#!/bin/bash
# =============================================================================
# dialog-quick-buttons.sh — QA test: a dialog takes a right- or middle-click whose
# press and release both fall in one of its frames (GUI/DIALOG DIALOG_poll_mouse:
# ctx.mb2raw / mb3raw are latched during the drain, as button 1 always was).
# Without the latch NEW IMAGE lost such clicks (seen on the Mac, 2026-12-18).
#
#   - NEW IMAGE's FG swatch: right-click = clear (00000000), middle-click = not set.
#     Each is sent as a press + release with no wait between, 12 times over.
#
#   - the colour picker MORE... opens: a quick right-click = its Scale menu, 6 times.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== Dialogs: quick right- and middle-clicks ==="
ns_begin

qb_quick() { driver_input_button down "$1"; driver_input_button up "$1"; wait_for 0.35 "quick button $1"; }

ni_open
[[ "$NI_OPEN" == 1 ]] && pass "NEW IMAGE is open" || fail "no dialog"
ni_xy OPT:FG; hover "$NX" "$NY"; wait_for 0.3 "over FG"
QB_R=0; QB_M=0
for t in 1 2 3 4 5 6 7 8 9 10 11 12; do
    qb_quick 3; [[ "$(no_get FG)" == 00000000 ]] && QB_R=$(( QB_R + 1 ))
    qb_quick 2; [[ -z "$(no_get FG)" ]] && QB_M=$(( QB_M + 1 ))
done
[[ "$QB_R" == 12 ]] && pass "12 quick right-clicks: FG clear every time" || fail "right-clicks taken: $QB_R of 12"
[[ "$QB_M" == 12 ]] && pass "12 quick middle-clicks: FG as it was every time" || fail "middle-clicks taken: $QB_M of 12"

# --- the colour picker (QB64_GJ_LIB CP_INPUT_poll): a quick right-click opens its Scale menu ---
MD="$DK_DUMP.modal"
QB_P=0
ni_xy OPT:PAINT_BG; click "$NX" "$NY"; wait_for 0.6 "the palette's chips"
ni_xy MORE; click "$NX" "$NY"; wait_for 1.5 "MORE...: the picker"
grep -q '^MODAL picker ' "$MD" && pass "the picker is open" || fail "no picker: $(head -1 "$MD" 2>/dev/null)"
hover $(( VP_W / 2 )) $(( VP_H / 2 )); wait_for 0.3 "over the picker"
for t in 1 2 3 4 5 6; do
    rm -f "$MD"; qb_quick 3; wait_for 0.5 "the menu"
    grep -q '^MODAL pickmenu ' "$MD" 2>/dev/null && QB_P=$(( QB_P + 1 ))
    key Escape; wait_for 0.8 "menu closed, the picker again"
done
[[ "$QB_P" == 6 ]] && pass "6 quick right-clicks on the picker: its menu every time" || fail "picker menus: $QB_P of 6"
key Escape; wait_for 0.5 "picker closed"
key Escape; wait_for 0.5 "dialog closed"
ns_end
