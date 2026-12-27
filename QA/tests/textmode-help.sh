#!/bin/bash
# =============================================================================
# textmode-help.sh — QA test: TEXTMODE HELP (GUI/TEXTMODE-HELP; Rick 2026-12-25: help that
# stays open, with its own scale, a window that lays its sections out by its size).
#   1. HELP on the TEXTMODE panel opens it, floating; the layer is still typed on
#   2. narrow and low: a tab each; a tab click shows it; the wheel scrolls a long one
#   3. made wide: every section at once, side by side, no tabs; smaller again: tabs
#   4. Scale 1x from its title's menu: smaller, saved; HELP again closes it
# Dump: TMH vis x y w h cols tab scroll contentH viewH; TMHT i x y w h (its units).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
DP_TMHELP=$(awk '$1=="CONST" && $2=="DP_TMHELP" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
tmh() { dk_settle; read -r _ H_VIS H_X H_Y H_W H_H H_COLS H_TAB H_SC H_CH H_VH <<< "$(grep -m1 '^TMH ' "$DK_DUMP")"; }
hx() { surf "$DP_TMHELP"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
hy() { surf "$DP_TMHELP"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
size_to() { # W H (viewport px): its corner dragged there
    dk_p textmodehelp; local cx=$(( P_FX + P_FW - 2 )) cy=$(( P_FY + P_FH - 2 ))
    dk_drag "$cx" "$cy" $(( P_FX + $1 )) $(( P_FY + $2 )); dk_park; tmh; dk_p textmodehelp
}
info "=== TEXTMODE HELP ==="
tm_layer || exit 0
tmh; [[ "$H_VIS" == 0 ]] && pass "closed at first" || fail "it is open: $H_VIS"
txp_click HELP; tmh
[[ "$H_VIS" != 0 ]] && dk_floating textmodehelp && pass "HELP opens it, floating (${H_W}x$H_H units, $H_COLS columns)" || { fail "HELP: vis $H_VIS"; exit 0; }
screenshot "textmode-help-open"
txc HELP && (( C_ON )) && pass "HELP is lit" || fail "HELP is not lit"
type_text "a"; wait_for 0.4 "typed"; dk_settle
[[ "$(grep -m1 '^TMR 0 ' "$DK_DUMP" | cut -d'|' -f2)" == a* ]] && pass "typing goes on the layer with HELP open" || fail "row 0: $(grep -m1 '^TMR 0 ' "$DK_DUMP")"
# --- where there is room to size it: near the canvas' top left (nearer the edge it would dock)
dk_p textmodehelp; dk_drag $(( P_FX + 40 )) $(( P_FY + 2 )) 200 60; dk_park; tmh
dk_floating textmodehelp && pass "moved, still floating" || fail "it docked"
# --- 2 ---
size_to 220 160
[[ "$H_COLS" == 0 ]] && pass "small: tabs ($H_W x $H_H)" || fail "small: $H_COLS columns in ${H_W}x$H_H"; screenshot "textmode-help-tabs"
read -r _ _ TX TY TW TH <<< "$(grep -m1 '^TMHT 4 ' "$DK_DUMP")"
click "$(hx $(( TX + TW / 2 )))" "$(hy $(( TY + TH / 2 )))"; wait_for 0.5 "STAMPS"; tmh
[[ "$H_TAB" == 4 ]] && pass "a click on STAMPS shows it" || fail "tab $H_TAB"; screenshot "textmode-help-stamps"
(( H_CH > H_VH )) && { scroll_down "$(hx $(( H_X + H_W / 2 )))" "$(hy $(( H_Y + H_H - 20 )))"; wait_for 0.4 "wheel"; tmh; (( H_SC > 0 )) && pass "longer than the window: the wheel scrolls ($H_SC of $(( H_CH - H_VH )))" || fail "wheel: $H_SC"; } || fail "STAMPS fits: $H_CH in $H_VH"
if [[ "${QA_DRAW_DS:-2}" == 1 ]]; then # (a Retina Mac run: DRAW is at 1x already, there is no smaller scale)
    info "DISPLAY_SCALE 1: no smaller scale to look at"
else
# --- 4, before 3: at 1x there is room for all of it ---
dk_grab_point textmodehelp || fail "it has no title to right-click"
right_click "$GX" "$GY"; wait_for 0.6 "its menu"; menu_pick 21; tmh
surf "$DP_TMHELP"; [[ "$S_K" == 1 ]] && pass "Scale 1x: ${H_W}x$H_H units now" || fail "scale: PSURF $S_ON $S_K"
grep -q '^TEXTMODE_HELP_SCALE=1\b' "$QA_CFG" && pass "saved" || fail "saved: $(grep '^TEXTMODE_HELP_SCALE' "$QA_CFG")"
# --- 3 ---
size_to 790 440
(( H_COLS >= 2 )) && pass "wide: all of it in $H_COLS columns, no tabs" || fail "wide: $H_COLS columns in ${H_W}x$H_H (content $H_CH, view $H_VH)"; screenshot "textmode-help-wide"
size_to 330 300
(( H_COLS >= 2 )) && pass "smaller: all of it still, in $H_COLS columns" || fail "smaller: $H_COLS columns in ${H_W}x$H_H (content $H_CH, view $H_VH)"; screenshot "textmode-help-columns-1x"
size_to 230 170
[[ "$H_COLS" == 0 ]] && pass "no room for all of it: tabs again" || fail "small at 1x: $H_COLS columns in ${H_W}x$H_H (content $H_CH, view $H_VH)"; screenshot "textmode-help-tabs-1x"
fi
txp_click HELP; tmh; [[ "$H_VIS" == 0 ]] && pass "HELP again closes it" || fail "still open"
grep -q '^TEXTMODE_HELP=FALSE' "$QA_CFG" && pass "saved closed" || fail "saved: $(grep '^TEXTMODE_HELP=' "$QA_CFG")"
assert_no_crash
