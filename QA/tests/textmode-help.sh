#!/bin/bash
# =============================================================================
# textmode-help.sh — QA test: TEXTMODE HELP (GUI/TEXTMODE-HELP; Rick 2026-12-25: help that
# stays open, with its own scale, a window that lays its sections out by its size).
#   1. HELP on the TEXTMODE panel opens it, floating; the layer is still typed on. At each Scale
#      it is as large as its longest tab needs (nothing scrolls), over the middle of the canvas,
#      with a note at the top; its [x] is in the title, as large as the title is high
#   2. narrow and low: a tab each; a tab click shows it; the wheel scrolls a long one
#   3. made wide: every section at once, side by side, no tabs; smaller again: tabs
#   4. Scale 1x from its title's menu: smaller, saved; HELP again closes it
#   5. opened again it is where it was left (TEXTMODE_HELP_PLACED); its [x] closes it
# Dump: TMH vis x y w h cols tab scroll contentH viewH noteH two; TMHT i x y w h (its units).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
DP_TMHELP=$(awk '$1=="CONST" && $2=="DP_TMHELP" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
tmh() { dk_settle; read -r _ H_VIS H_X H_Y H_W H_H H_COLS H_TAB H_SC H_CH H_VH H_NOTE H_TWO <<< "$(grep -m1 '^TMH ' "$DK_DUMP")"; }
hx() { surf "$DP_TMHELP"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
hy() { surf "$DP_TMHELP"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
size_to() { # W H (viewport px): its corner dragged there
    dk_p textmodehelp; local cx=$(( P_FX + P_FW - 2 )) cy=$(( P_FY + P_FH - 2 ))
    dk_drag "$cx" "$cy" $(( P_FX + $1 )) $(( P_FY + $2 )); dk_park; tmh; dk_p textmodehelp
}
tab() { # N: its tab clicked
    local TX TY TW TH; read -r _ _ TX TY TW TH <<< "$(grep -m1 "^TMHT $1 " "$DK_DUMP")"
    click "$(hx $(( TX + TW / 2 )))" "$(hy $(( TY + TH / 2 )))"; wait_for 0.5 "tab $1"; tmh
}
set_scale() { # its title's menu: 20 = the UI's, 20 + k = kx
    dk_grab_point textmodehelp || fail "it has no title to right-click"
    right_click "$GX" "$GY"; wait_for 0.6 "its menu"; menu_pick "$1"; tmh
}
as_it_opens() { # WHAT: nothing to scroll on any tab, the middle of the canvas, the note
    local t cx cy cw ch px py bad=""
    for t in 1 2 3 4 5 6 7; do
        tab $t; [[ "$H_TAB" == "$t" ]] || bad+="tab $t did not open; "
        (( H_CH <= H_VH )) || bad+="tab $t: $H_CH in $H_VH; "
    done
    [[ -z "$bad" && "$H_COLS" == 0 ]] && pass "$1: no tab scrolls (${H_W}x$H_H units, two columns: $H_TWO)" || fail "$1: $bad (columns $H_COLS, ${H_W}x$H_H)"
    (( H_NOTE > 0 )) && pass "$1: the note is at the top" || fail "$1: no note"
    dk_p textmodehelp; read -r _ cx cy cw ch _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    local cr=$(( cx + cw )); dk_p textmode; (( P_X > cx && P_X < cr )) && cw=$(( P_X - cx )) # (what shows of it: the TEXTMODE panel is on the rest)
    dk_p textmodehelp
    px=$(( P_FX + P_FW / 2 - cx - cw / 2 )); py=$(( P_FY + P_FH / 2 - cy - ch / 2 ))
    (( px >= -3 && px <= 3 && py >= -3 && py <= 3 )) && pass "$1: over the middle of the canvas ($px, $py off)" || fail "$1: $px, $py off the canvas' middle (panel $P_FX $P_FY $P_FW $P_FH, canvas $cx $cy $cw $ch)"
    screenshot "textmode-help-default-$2"; tab 1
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
as_it_opens "as it opens" ui
if [[ "${QA_DRAW_DS:-2}" != 1 ]]; then
    set_scale 21; as_it_opens "at 1x" 1x
    set_scale 23; as_it_opens "at 3x" 3x
    set_scale 20
fi
# --- where there is room to size it: near the canvas' top left (nearer the edge it would dock)
dk_p textmodehelp; dk_drag $(( P_FX + 40 )) $(( P_FY + 2 )) 200 60; dk_park; tmh
dk_floating textmodehelp && pass "moved, still floating" || fail "it docked"
# --- 2 ---
size_to 220 160
[[ "$H_COLS" == 0 ]] && pass "small: tabs ($H_W x $H_H)" || fail "small: $H_COLS columns in ${H_W}x$H_H"; screenshot "textmode-help-tabs"
tab 4
[[ "$H_TAB" == 4 ]] && pass "a click on BLOCK shows it" || fail "tab $H_TAB"; screenshot "textmode-help-block"
(( H_CH > H_VH )) && { scroll_down "$(hx $(( H_X + H_W / 2 )))" "$(hy $(( H_Y + H_H - 20 )))"; wait_for 0.4 "wheel"; tmh; (( H_SC > 0 )) && pass "longer than the window: the wheel scrolls ($H_SC of $(( H_CH - H_VH )))" || fail "wheel: $H_SC"; } || fail "BLOCK fits: $H_CH in $H_VH"
if [[ "${QA_DRAW_DS:-2}" == 1 ]]; then # (a Retina Mac run: DRAW is at 1x already, there is no smaller scale)
    info "DISPLAY_SCALE 1: no smaller scale to look at"
else
# --- 4, before 3: at 1x there is room for all of it ---
set_scale 21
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
# --- 5 ---
grep -q '^TEXTMODE_HELP_PLACED=TRUE' "$QA_CFG" && pass "moved and sized: saved so" || fail "saved: $(grep '^TEXTMODE_HELP_PLACED' "$QA_CFG")"
dk_p textmodehelp; W0="$P_FX $P_FY $P_FW $P_FH"
txp_click HELP; tmh; dk_p textmodehelp
[[ "$H_VIS" != 0 && "$P_FX $P_FY $P_FW $P_FH" == "$W0" ]] && pass "opened again: where it was left ($W0)" || fail "opened again: vis $H_VIS, $P_FX $P_FY $P_FW $P_FH, was $W0"
surf "$DP_TMHELP"; HH=11; [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]] && HH=$(( 11 * S_VW / S_UW ))
click $(( P_FX + P_FW - 1 - HH / 2 )) $(( P_FY + 6 + HH / 2 )); wait_for 0.6 "its [x]"; dk_park; tmh
[[ "$H_VIS" == 0 ]] && pass "its [x], in the title, closes it" || fail "the [x] did not close it"
assert_no_crash
