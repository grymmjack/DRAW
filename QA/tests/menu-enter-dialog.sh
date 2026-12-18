#!/bin/bash
# =============================================================================
# menu-enter-dialog.sh — QA test: Enter on a menu row opens its dialog, and the
# dialog stays up (INPUT/KEYBOARD.BM KEYBOARD_handle_menubar%, CMD_drop_enter).
#
# An open menu takes its keys from INKEY$; the same press also waits in _KEYHIT, which
# a dialog's loop reads: an Enter that came after the frame's one _KEYHIT read ran the
# row and was then the dialog's OK - it closed in its first frame (2026-12-18; the
# command palette had the same, see gui-dialog.sh).
#
#   - FILE, Down, Enter: NEW IMAGE is up, and still up half a second later; Esc
#     closes it and the document is untouched - five times over (the fault was a race)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
info "=== Enter on a menu row: the dialog it opens stays up ==="
ME_F="$DRAW_ROOT/QA/.dock-dump.txt"
me_open() { local o; read -r _ o _ <<< "$(grep -m1 '^NEWIMG ' "$ME_F.newimg" 2>/dev/null)"; [[ "$o" == 1 ]]; }
me_canvas() { grep -m1 '^CANVAS ' "$ME_F" 2>/dev/null; }

rm -f "$ME_F.newimg"
hover 300 250; wait_for 0.4 "the dump"
ME_C0=$(me_canvas)
read -r _ _ ME_X ME_W <<< "$(grep -m1 '^MROOT file ' "$ME_F" 2>/dev/null)"
[[ -n "$ME_W" ]] || fail "no FILE root in the dump (MROOT file)"
ME_UP=0 ME_SHUT=0
for ((me_i = 1; me_i <= 5; me_i++)); do
    rm -f "$ME_F.newimg"
    click $(( ${ME_X:-111} + ${ME_W:-24} / 2 )) 6; wait_for 0.4 "the FILE menu"
    key Down; wait_for 0.2 "its first row"
    key Return; wait_real 0.6 "NEW IMAGE, and time to close by itself"
    if me_open; then ME_UP=$((ME_UP + 1)); else info "pass $me_i: $(grep -m1 '^NEWIMG ' "$ME_F.newimg" 2>/dev/null || echo 'no NEW IMAGE')"; fi
    key Escape; wait_for 0.4 "the dialog closed"
    me_open || ME_SHUT=$((ME_SHUT + 1))
    hover $((300 + me_i)) 250; wait_for 0.2 "render"
done
(( ME_UP == 5 )) && pass "Enter on FILE > NEW: the dialog stayed up 5 of 5 times" || fail "Enter on FILE > NEW: the dialog stayed up $ME_UP of 5 times (its own Enter closed it?)"
(( ME_SHUT == 5 )) && pass "Esc closed it 5 of 5 times" || fail "Esc closed it $ME_SHUT of 5 times"
[[ -n "$ME_C0" && "$(me_canvas)" == "$ME_C0" ]] && pass "the document is the one before ($ME_C0)" || fail "the document changed: '$ME_C0' -> '$(me_canvas)'"
