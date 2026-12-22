#!/bin/bash
# =============================================================================
# settings-browse-held.sh — QA test: a click that closes a dialog opened from Settings does not
# reach Settings behind it (Rick 2026-12-22: "when i went to settings and changed to file type
# font, it somehow landed on pen control - maybe a click pierced through the browse dialog").
# Settings reads its own mouse (DIALOG_poll_mouse); a dialog over it that closed while the button
# was still down (the file browser's double-click on a file) left Settings a fresh press under
# the pointer. MOUSE_cleanup_after_dialog now sets DIALOG_DISARM%: the dialog polled next waits
# for the button to come up first (inputArmed).
#   1. Settings > CODE, FONT: FILE, the FONT FILE's "..." opens DRAW's file dialog
#   2. the button pressed over where the PEN CONTROL tab is, the file dialog closed (Esc) while
#      it is held, then released: Settings is still on CODE
# Dump: the .settings dump (SETTINGS tab ..., SETTAB, SETTMB, SETUXV).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"

TAB_CODE=$(awk '$1=="CONST" && $2=="SETTINGS_TAB_CODE" {print $4; exit}' "$DRAW_ROOT/GUI/SETTINGS.BI")
TAB_PEN=10
su_init CODE "$TAB_CODE"
info "=== a click closing a dialog over Settings stays out of Settings ==="
dk_begin
su_open || { assert_no_crash; exit 0; }
su_show CODE_VIEW_FONT || { fail "no CODE_VIEW_FONT box"; assert_no_crash; exit 0; }
su_click $(( BX + BW * 7 / 8 )) $(( BY + BH / 2 )) # FILE (the 4th of 4)
[[ "$(su_v CODE_VIEW_FONT)" == 0 ]] && pass "FONT: FILE" || fail "FONT '$(su_v CODE_VIEW_FONT)' (want 0 = FILE)"
su_show CODE_VIEW_FONT_FILE || { fail "no CODE_VIEW_FONT_FILE box"; assert_no_crash; exit 0; }
read -r _ _ PX PY PW PH <<< "$(grep -m1 "^SETTAB $TAB_PEN " <<< "$S")"
[[ -n "$PX" ]] || { fail "no SETTAB $TAB_PEN"; assert_no_crash; exit 0; }
click $(( BX + BW + 12 )) $(( BY + BH / 2 )); wait_for 1.5 "the file dialog"
screenshot "settings-browse-held-dialog"
# the press that closes it: over the PEN CONTROL tab, held while the dialog goes
mouse_down $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.3 "held"
key Escape; wait_real 1.0 "the file dialog closed, the button still down"
mouse_up; wait_for 0.5 "released"
rm -f "$SU_DUMPF.settings"; hover $(( PX + PW + 40 )) $(( PY + 3 )); wait_for 0.5 "redraw"; su_read
screenshot "settings-browse-held-after"
[[ "$(su_dlg)" == "DLG 1"* ]] && pass "Settings is still open" || fail "after the file dialog: [$(su_dlg)]"
[[ "$SU_TAB" == "$TAB_CODE" ]] && pass "still on CODE (tab $SU_TAB): the held press that closed the file dialog did not pick PEN CONTROL" || fail "tab $SU_TAB after the file dialog closed under a held button (want $TAB_CODE; PEN CONTROL is $TAB_PEN)"
# a real click on a tab still works afterwards
su_click $(( PX + PW / 2 )) $(( PY + PH / 2 ))
[[ "$SU_TAB" == "$TAB_PEN" ]] && pass "a click on PEN CONTROL after it: tab $SU_TAB" || fail "a click on PEN CONTROL: tab '$SU_TAB'"
key Escape; wait_for 0.8 "Settings closed"
assert_no_crash
info "=== done ==="
