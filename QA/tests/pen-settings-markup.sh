#!/bin/bash
# =============================================================================
# pen-settings-markup.sh — QA test: Settings > PEN CONTROL drawn from markup
# (ASSETS/UI/settings-pen.html + GUI/SETTINGS-UX):
#   - the page shows the cfg's values (SETUXV PEN KEY=value)
#   - its sections are jump marks (SETUX_jumps$ -> SETTINGS_jump_mark): the
#     dump's SETTINGS line names the last one, Position Smoothing
#   - SMOOTHING MODE's last segment: INERTIA (4); MOUSE PRESSURE's: WHEEL (3)
#   - FAST SPEED: the wheel steps 50 (step="50"), a middle-click its factory
#   - Esc = CANCEL: the changes dropped; PEN PRESSURE off, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTINGS tab scroll sectionY section, SETTAB, SETUXV PEN
# KEY=value, SETTMB key x y w h).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > PEN CONTROL from markup (ASSETS/UI) ==="
su_init PEN 10
F_FAST=$(grep -m1 '^PEN_SPEED_FAST_AT=' "$DRAW_ROOT/DRAW.cfg.default" | cut -d= -f2 | tr -d '\r ')

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_STAB=$(cfgv PEN_STAB_MODE); Q_MOUSE=$(cfgv PEN_MOUSE); Q_FAST=$(cfgv PEN_SPEED_FAST_AT)
Q_PP=$(cfgv PEN_PRESSURE); [[ "${Q_PP^^}" == TRUE || "$Q_PP" == -1 || "$Q_PP" == 1 ]] && Q_PP=-1 || Q_PP=0

su_open
screenshot "pen-settings-markup"
[[ "$SU_TAB" == 10 ]] && pass "the PEN CONTROL tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
V="$(su_v PEN_PRESSURE) $(su_v PEN_STAB_MODE) $(su_v PEN_MOUSE) $(su_v PEN_SPEED_FAST_AT)"
[[ "$V" == "$Q_PP $Q_STAB $Q_MOUSE $Q_FAST" ]] && pass "the page shows the cfg's values (pressure $Q_PP, smoothing $Q_STAB, mouse $Q_MOUSE, fast $Q_FAST)" || fail "values: [$V] want [$Q_PP $Q_STAB $Q_MOUSE $Q_FAST]"
L=$(grep -m1 '^SETTINGS ' <<< "$S")
[[ "$L" == *" Position Smoothing" ]] && pass "the sections are jump marks ($L)" || fail "SETTINGS line '$L' (want ... Position Smoothing)"

if su_show PEN_STAB_MODE; then
    su_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(su_v PEN_STAB_MODE)" == 4 ]] && pass "SMOOTHING MODE: INERTIA (4)" || fail "smoothing '$(su_v PEN_STAB_MODE)' (want 4)"
else fail "no PEN_STAB_MODE box"; fi
su_wheel_middle PEN_SPEED_FAST_AT up $(( Q_FAST + 50 )) "$F_FAST" "FAST SPEED"
if su_show PEN_MOUSE; then
    su_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(su_v PEN_MOUSE)" == 3 ]] && pass "MOUSE PRESSURE: WHEEL (3)" || fail "mouse '$(su_v PEN_MOUSE)' (want 3)"
else fail "no PEN_MOUSE box"; fi

park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
V="$(su_v PEN_STAB_MODE) $(su_v PEN_MOUSE) $(su_v PEN_SPEED_FAST_AT)"
[[ "$V" == "$Q_STAB $Q_MOUSE $Q_FAST" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$V]"

if su_show PEN_PRESSURE up; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v PEN_PRESSURE)" != "$Q_PP" ]] && pass "PEN PRESSURE switched in the copy" || fail "pen pressure '$(su_v PEN_PRESSURE)'"
else fail "no PEN_PRESSURE box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
W=$([[ "$Q_PP" == -1 ]] && echo FALSE || echo TRUE)
cfg_has "^PEN_PRESSURE=$W" && pass "saved: PEN_PRESSURE=$W" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^PEN_PRESSURE=')"
cfg_has "^PEN_STAB_MODE=$Q_STAB" && pass "... smoothing still $Q_STAB" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^PEN_STAB_MODE=')"
assert_no_crash
