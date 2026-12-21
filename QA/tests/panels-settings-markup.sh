#!/bin/bash
# =============================================================================
# panels-settings-markup.sh — QA test: Settings > PANELS drawn from markup
# (ASSETS/UI/settings-panels.html + GUI/SETTINGS-UX):
#   - the page shows the cfg's values (SETUXV PANELS KEY=value)
#   - THUMBNAILS' last segment: MEDIUM (3)
#   - Panel Scale > LAYERS (PSCALE_12, not a key: LAYER_PANEL_SCALE): the wheel
#     down = the next half step, a middle-click DRAW's default (AUTO, 0)
#   - GRADIENT BLEND (a dropdown): the wheel down = the next space
#   - Esc = CANCEL: the changes dropped; FOLLOW POINTER MODE on, Enter = OK: saved
#   - (SET ALL: panel-scale-set-all.sh; the section jump: gui-advcp-quantize-gear.sh)
#
# Dump: <dump>.settings (SETTAB, SETUXV PANELS KEY=value, SETTMB key x y w h).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > PANELS from markup (ASSETS/UI) ==="
su_init PANELS 3

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_W=$(cfgv LAYER_PANEL_WIDTH); Q_LS=$(cfgv LAYER_PANEL_SCALE); Q_FOL=$(cfgv PREVIEW_FOLLOW)

su_open
screenshot "panels-settings-markup"
[[ "$SU_TAB" == 3 ]] && pass "the PANELS tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
[[ "$(su_v LAYER_PANEL_WIDTH)|$(su_v PSCALE_12)" == "$Q_W|${Q_LS:-0}" ]] && pass "the page shows the cfg's values (layer panel $Q_W px, its scale ${Q_LS:-0})" || fail "values: width '$(su_v LAYER_PANEL_WIDTH)' scale '$(su_v PSCALE_12)'"

# -- THUMBNAILS: MEDIUM --
T0=$(su_v LAYER_THUMBNAILS)
if su_show LAYER_THUMBNAILS; then
    su_click $(( BX + BW - 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v LAYER_THUMBNAILS)" == 3 ]] && pass "THUMBNAILS: MEDIUM (3)" || fail "thumbnails '$(su_v LAYER_THUMBNAILS)' (want 3)"
else fail "no LAYER_THUMBNAILS box"; fi

# -- Panel Scale > LAYERS: the next half step, then AUTO --
W_LS=$(awk -v q="${Q_LS:-0}" 'BEGIN { r = (q == 0) ? 1 : q + 0.5; if (r > 8) r = 8; print r }')
su_wheel_middle PSCALE_12 down "$W_LS" 0 "Panel Scale > LAYERS"

# -- GRADIENT BLEND: the next space --
if su_show GRADIENT_BLEND_SPACE; then
    G0=$(su_v GRADIENT_BLEND_SPACE)
    su_wheel down $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    W_G=$(( G0 < 3 ? G0 + 1 : 3 ))
    [[ "$(su_v GRADIENT_BLEND_SPACE)" == "$W_G" ]] && pass "GRADIENT BLEND: the wheel down = $W_G" || fail "gradient blend '$(su_v GRADIENT_BLEND_SPACE)' (want $W_G)"
else fail "no GRADIENT_BLEND_SPACE box"; fi

# -- Esc = CANCEL --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
[[ "$(su_v PSCALE_12)|$(su_v LAYER_THUMBNAILS)" == "${Q_LS:-0}|$T0" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: scale '$(su_v PSCALE_12)' thumbnails '$(su_v LAYER_THUMBNAILS)'"

# -- FOLLOW POINTER MODE toggled, then OK --
W_F=$([[ "$Q_FOL" == 0 || -z "$Q_FOL" ]] && echo -1 || echo 0)
if su_show PREVIEW_FOLLOW; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v PREVIEW_FOLLOW)" == "$W_F" ]] && pass "FOLLOW POINTER MODE toggled in the copy ($W_F)" || fail "follow '$(su_v PREVIEW_FOLLOW)' (want $W_F)"
else fail "no PREVIEW_FOLLOW box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has "^PREVIEW_FOLLOW=$W_F" && pass "saved: PREVIEW_FOLLOW=$W_F" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^PREVIEW_FOLLOW')"
assert_no_crash
