#!/bin/bash
# =============================================================================
# general-settings-markup.sh — QA test: Settings > GENERAL drawn from markup
# (ASSETS/UI/settings-general.html + GUI/SETTINGS-UX):
#   - the page shows the cfg's values (SETUXV GENERAL KEY=value)
#   - APRON SIZE % (APRON_SIZE_RATIO .5 in the cfg) shows as 50: the wheel down = 49,
#     a middle-click DRAW's default (50)
#   - FPS LIMIT: the wheel up = one more, a middle-click its default (30)
#   - LAYER drop result (a dropdown, 2 / 3): the wheel down = FLOATING SELECTION (3)
#   - Esc = CANCEL: the changes dropped
#   - SAVE .DRAW BESIDE IMAGES toggled + a CAPTURE COMMAND with a literal {file} typed,
#     Enter = OK: both saved
#
# Dump: <dump>.settings (SETTAB, SETUXV GENERAL KEY=value, SETTMB key x y w h).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > GENERAL from markup (ASSETS/UI) ==="
su_init GENERAL 0

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_AP=$(cfgv APRON_SIZE_RATIO); Q_FPS=$(cfgv FPS_LIMIT); Q_SC=$(cfgv SAVE_DRAW_SIDECAR)
Q_APP=$(awk -v r="${Q_AP:-.5}" 'BEGIN { printf "%d", r * 100 + 0.5 }')

su_open
screenshot "general-settings-markup"
[[ "$(uname)" == Darwin ]] || { grep -q "^SETTMB .*TRACKPAD_" "$DRAW_ROOT"/QA/.dock-dump.txt.settings && fail "a TRACKPAD row where DRAW has no trackpad gestures" || pass "no TRACKPAD row here (only on a Mac)"; }
[[ "$SU_TAB" == 0 ]] && pass "the GENERAL tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
[[ "$(su_v FPS_LIMIT)|$(su_v APRON_SIZE_RATIO)" == "$Q_FPS|$Q_APP" ]] && pass "the page shows the cfg's values (FPS $Q_FPS, apron $Q_APP %)" || fail "values: fps '$(su_v FPS_LIMIT)' apron '$(su_v APRON_SIZE_RATIO)' (want $Q_FPS|$Q_APP)"

# -- FPS LIMIT: one more, then 30 --
su_wheel_middle FPS_LIMIT up $(( Q_FPS < 120 ? Q_FPS + 1 : 120 )) 30 "FPS LIMIT"

# -- APRON SIZE %: one less, then 50 --
su_wheel_middle APRON_SIZE_RATIO down $(( Q_APP > 0 ? Q_APP - 1 : 0 )) 50 "APRON SIZE %"

# -- LAYER drop result: FLOATING SELECTION --
if su_show DROP_LAYER; then
    D0=$(su_v DROP_LAYER)
    su_wheel down $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v DROP_LAYER)" == 3 ]] && pass "LAYER drop result: the wheel down = FLOATING SELECTION (3, was $D0)" || fail "drop layer '$(su_v DROP_LAYER)' (want 3)"
else fail "no DROP_LAYER box"; fi

# -- Esc = CANCEL --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
[[ "$(su_v FPS_LIMIT)|$(su_v DROP_LAYER)" == "$Q_FPS|$D0" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: fps '$(su_v FPS_LIMIT)' drop layer '$(su_v DROP_LAYER)'"

# -- SAVE .DRAW BESIDE IMAGES toggled, a CAPTURE COMMAND typed, then OK --
[[ "$Q_SC" == FALSE ]] && { W_SC=-1; W_SCS=TRUE; } || { W_SC=0; W_SCS=FALSE; }
if su_show SAVE_DRAW_SIDECAR; then
    su_click $(( BX + 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v SAVE_DRAW_SIDECAR)" == "$W_SC" ]] && pass "SAVE .DRAW BESIDE IMAGES toggled in the copy ($W_SC)" || fail "sidecar '$(su_v SAVE_DRAW_SIDECAR)' (want $W_SC)"
else fail "no SAVE_DRAW_SIDECAR box"; fi
CAP="qa-grab -o {file}"
su_type CAPTURE_COMMAND "$CAP"
[[ "$(su_v CAPTURE_COMMAND)" == "$CAP" ]] && pass "CAPTURE COMMAND typed ('$CAP')" || fail "capture command '$(su_v CAPTURE_COMMAND)'"
su_blur; park_mouse; key Return; wait_for 1.5 "OK" # (Tab left the keyboard in the next field: leave it first)
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has "^SAVE_DRAW_SIDECAR=$W_SCS" && pass "saved: SAVE_DRAW_SIDECAR=$W_SCS" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^SAVE_DRAW_SIDECAR')"
cfg_has "^CAPTURE_COMMAND=qa-grab -o {file}" && pass "saved: CAPTURE_COMMAND=$CAP" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^CAPTURE_COMMAND')"
assert_no_crash
