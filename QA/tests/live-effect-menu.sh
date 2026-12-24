#!/bin/bash
# =============================================================================
# live-effect-menu.sh - QA test: the layer menu's ADD LIVE EFFECT always brings the panel up
#   (GUI/LAYER-FX-PANEL): the first time, again while it is up, collapsed, switched off, on a
#   layer that is not current, on a vector layer
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE LAYER_PROPS_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== ADD LIVE EFFECT ==="
menu() { read -r _ M_OPEN M_THUMB M_X M_Y M_W M_N <<< "$(grep -m1 '^LPMENU ' "$DK_DUMP")"; }
add() { # ROW: right-click it, ADD LIVE EFFECT
    local ry
    dk_p layers; read -r _ G_HDR G_ROW _ <<< "$(grep -m1 "^LPGEO " "$DK_DUMP")"
    right_click $(( P_X + P_W / 2 )) $(( P_Y + G_HDR + $1 * G_ROW + G_ROW / 2 )); wait_for 0.6 "the layer menu"; dk_settle; menu
    for _ in 1 2 3 4 5 6; do [[ "$M_OPEN" == -1 ]] && break; sleep 0.3; menu; done
    dk_lpmenu_show 3940; ry=$DK_MR_Y; [[ -n "$ry" ]] || { fail "no ADD LIVE EFFECT row"; key Escape; return; }
    click $(( M_X + M_W / 2 )) $(( ry + DK_MR_H / 2 )); wait_for 0.8 "ADD LIVE EFFECT"; dk_park; dk_settle
}
up() { # WHAT: the panel is on the screen, on the effects page
    dk_p layerprops; local t; t=$(grep -m1 '^LPP ' "$DK_DUMP")
    (( P_LIVE != 0 && P_W > 0 )) && [[ "${t##* }" == -5 ]] && pass "$1: the panel is up" || { fail "$1: shown $P_SHOWN live $P_LIVE w $P_W ($t)"; screenshot "fxmenu-fail"; }
}
dk_begin
add 0; up "the first time"
add 0; up "again, while it is up"
vx_cmd "New Vector Layer"; dk_settle; add 0; up "a vector layer"
key ctrl+z; wait_for 0.6 "undo"; dk_settle; add 0
dk_p layerprops; click $(( P_X + 5 )) $(( P_Y + 6 )); wait_for 0.6 "collapsed"; dk_settle; dk_slot $P_SLOT
(( S_COLL )) && pass "the panel collapsed" || fail "not collapsed: slot $P_SLOT"
add 0; dk_p layerprops; dk_slot $P_SLOT; (( ! S_COLL )) && pass "it opens a collapsed panel" || fail "still collapsed"; up "after that"
park_mouse; key ctrl+shift+n; wait_for 0.6 "layer 2"; dk_settle
add 0; up "a new layer"
add 1; up "a layer that is not current"
vx_cmd "Layer Properties"; dk_settle; dk_p layerprops; (( P_LIVE == 0 )) && pass "the panel switched off" || fail "still on"
add 1; up "with the panel off"
assert_no_crash
