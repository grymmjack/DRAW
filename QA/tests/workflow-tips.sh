#!/bin/bash
# =============================================================================
# workflow-tips.sh — QA test: the workflow buttons tip their workspace (WF-TIP, Rick
# 2026-12-12: "we also need tooltips when hovering over the workspace switcher buttons
# - no one will know what S A S A means"). In a narrow column each button shows only
# its workspace's first letter (WF_shown_label$); the tooltip (WF_tip_at%, 8000 + n)
# names it: "WORKSPACE: TITLE (HOTKEY)", its DESCRIPTION, click / right-click.
# Before: no tooltip at all.
# Dump: TIP active source idx |text (lines joined by " / "); WFB i x y w h lit id label shown.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKFLOW_BAR=1 WORKSPACES_DIR=/tmp/draw-qa-ws-wftip TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Workflow buttons: tooltips ==="
# the classic workspaces (as workflow-panel.sh), sprite with a hotkey
mkdir -p /tmp/draw-qa-ws-wftip; rm -f /tmp/draw-qa-ws-wftip/*.workspace
cp "$DRAW_ROOT"/QA/fixtures/workspaces-classic/*.workspace /tmp/draw-qa-ws-wftip/
sed -i 's/^\(NAME=Sprite.*\)$/\1\nHOTKEY=ctrl+shift+f10/' /tmp/draw-qa-ws-wftip/sprite.workspace
grep -q '^HOTKEY=' /tmp/draw-qa-ws-wftip/sprite.workspace || fail "fixture: no HOTKEY in sprite.workspace"
key question; wait_for 1.0 "palette"; type_text "reload workspaces"; wait_for 1.2 "filtered"; key Return; wait_for 1.5 "reloaded"
dk_begin

tip_on() { # VX VY -> TIP_TXT (the tooltip resting there)
    dk_park; wait_for 0.3 "off"
    hover "$1" "$2"; wait_for 0.3 "rest"; hover $(( $1 + 1 )) "$2"; wait_for 2.0 "tooltip delay"; dk_settle
    TIP_RAW=$(grep -m1 '^TIP ' "$DK_DUMP"); TIP_TXT=$(sed -n 's/^[^|]*|//p' <<< "$TIP_RAW")
}
for n in 1 2; do
    read -r _ _ B_X B_Y B_W B_H _ B_ID B_LBL B_SHOWN <<< "$(grep -m1 "^WFB $n " "$DK_DUMP")"
    if [[ -z "$B_ID" || "$B_W" -le 0 ]]; then fail "no workflow button $n ($(grep -m1 '^WF ' "$DK_DUMP"))"; continue; fi
    tip_on $(( B_X + B_W / 2 )) $(( B_Y + B_H / 2 ))
    read -r _ T_ACT _ T_IDX _ <<< "$TIP_RAW"
    (( T_ACT != 0 && T_IDX == 8000 + n )) && pass "button $n ($B_SHOWN): a tooltip shows" || fail "button $n: TIP '$TIP_RAW' (want active, idx $(( 8000 + n )))"
    [[ "$TIP_TXT" == "WORKSPACE: $B_LBL"* ]] && pass "button $n names its workspace: \"$TIP_TXT\"" || fail "button $n: \"$TIP_TXT\" (want WORKSPACE: $B_LBL ...)"
    [[ "$TIP_TXT" == *"CLICK: SWITCH TO IT"* ]] && pass "button $n says what a click does" || fail "button $n: no click hint in \"$TIP_TXT\""
    if [[ "$B_ID" == sprite ]]; then
        [[ "$TIP_TXT" == *"(CTRL+SHIFT+F10)"* ]] && pass "button $n names its workspace's HOTKEY" || fail "button $n: no (CTRL+SHIFT+F10) in \"$TIP_TXT\""
    fi
done

assert_no_crash
