#!/bin/bash
# =============================================================================
# grid-settings-markup.sh — QA test: Settings > GRID & GUIDES drawn from markup
# (ASSETS/UI/settings-grid.html + GUI/SETTINGS-UX):
#   - the page shows the cfg's values (SETUXV GRID KEY=value); the square
#     preset row (GRID_SQUARE) is lit at the square size
#   - the preset row's 64: width and height 64; RESET GRID TO DEFAULTS: 10 x 10
#   - GRID OPACITY: the wheel -1, a middle-click the theme's (a "0 = theme" key)
#   - GRID MODE's last segment: HEX (3); SNAP DEGREES: the wheel +1, middle 45
#   - Esc = CANCEL: the changes dropped; GRID ON TOP off, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTAB, SETUXV GRID KEY=value, SETTMB key x y w h).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > GRID & GUIDES from markup (ASSETS/UI) ==="
su_init GRID 1
T_OP=$(tr -d '\r' < "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/THEME.CFG" | grep -m1 '^GRID_OPACITY' | sed 's/.*= *//')

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_X=$(cfgv GRID_SIZE_X); Q_Y=$(cfgv GRID_SIZE_Y); Q_SNAP=$(cfgv ANGLE_SNAP_DEGREES)

su_open
screenshot "grid-settings-markup"
[[ "$SU_TAB" == 1 ]] && pass "the GRID & GUIDES tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
[[ "$(su_v GRID_SIZE_X) $(su_v GRID_SIZE_Y) $(su_v ANGLE_SNAP_DEGREES)" == "$Q_X $Q_Y $Q_SNAP" ]] && pass "the page shows the cfg's values (grid $Q_X x $Q_Y, snap $Q_SNAP)" || fail "values: $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
[[ "$Q_X" != "$Q_Y" || "$(su_v GRID_SQUARE)" == "$Q_X" ]] && pass "the square preset row shows $Q_X" || fail "GRID_SQUARE '$(su_v GRID_SQUARE)' (want $Q_X)"
Q_OP=$(su_v GRID_OPACITY)

# -- the square presets: 64 = both; RESET = 10 x 10 --
if su_show GRID_SQUARE; then
    su_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_SIZE_X) $(su_v GRID_SIZE_Y) $(su_v GRID_SQUARE)" == "64 64 64" ]] && pass "the preset 64: width and height 64" || fail "after the preset: $(su_v GRID_SIZE_X) x $(su_v GRID_SIZE_Y) ($(su_v GRID_SQUARE))"
else fail "no GRID_SQUARE box"; fi
if su_show GRID_RESET; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_SIZE_X) $(su_v GRID_SIZE_Y) $(su_v GRID_ON_TOP)" == "10 10 -1" ]] && pass "RESET GRID TO DEFAULTS: 10 x 10, on top" || fail "after RESET: $(su_v GRID_SIZE_X) x $(su_v GRID_SIZE_Y) top $(su_v GRID_ON_TOP)"
else fail "no GRID_RESET box"; fi

su_wheel_middle GRID_OPACITY down $(( Q_OP - 1 )) "$T_OP" "GRID OPACITY"

if su_show GRID_MODE; then
    su_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_MODE)" == 3 ]] && pass "GRID MODE: HEX (3)" || fail "grid mode '$(su_v GRID_MODE)' (want 3)"
else fail "no GRID_MODE box"; fi

su_wheel_middle ANGLE_SNAP_DEGREES up $(( Q_SNAP + 1 )) 45 "SNAP DEGREES"

# -- Esc = CANCEL --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
Q_MODE=$(cfgv GRID_MODE)
[[ "$(su_v GRID_MODE) $(su_v GRID_SIZE_X)" == "${Q_MODE:-0} $Q_X" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: mode $(su_v GRID_MODE) size $(su_v GRID_SIZE_X)"

# -- GRID ON TOP off, then OK --
if su_show GRID_ON_TOP; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v GRID_ON_TOP)" == 0 ]] && pass "GRID ON TOP off in the copy" || fail "on top '$(su_v GRID_ON_TOP)' (want 0)"
else fail "no GRID_ON_TOP box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has '^GRID_ON_TOP=0' && pass "saved: GRID_ON_TOP=0" || fail "saved: $(grep '^GRID_ON_TOP' "$QA_CFG")"
cfg_has "^GRID_SIZE_X=$Q_X" && pass "... the grid size still $Q_X" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^GRID_SIZE_X')"
assert_no_crash
