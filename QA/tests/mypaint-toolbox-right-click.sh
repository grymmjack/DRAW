#!/bin/bash
# =============================================================================
# mypaint-toolbox-right-click.sh - QA test: a right-click on the toolbox's MyPaint brush shows /
#   hides the MyPaint brushes (Rick 2026-12-25), whichever tool is in use; the tool stays
# Dump: BTN toolbox slot kind action name x y w h; P mypaint shown ...; MYP tool ...; TBED ...
# QA-OPTIONS: WORKSPACE=default-2 WORKSPACE_HOME=default-2 WORKSPACES_DIR=/tmp/draw-qa-ws-mprc STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE MYPAINT_PANEL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== right-click on the MyPaint brush ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "mprc-fail"; }; }
pal() { dk_p mypaint; echo "$(( ${P_SHOWN:-0} != 0 ? -1 : 0 ))"; } # (switched on: beside the Mac's big toolbox it has no room to show)
tool() { grep -m1 '^MYP ' "$DK_DUMP" | cut -d' ' -f2; }
btn() { awk '$1 == "BTN" && $2 == "toolbox" && $5 == 2680 {print int($(NF-3) + $(NF-1) / 2), int($(NF-2) + $NF / 2); exit}' "$DK_DUMP"; }
rc() { right_click $(btn); wait_for 0.8 "right-click"; dk_park; dk_settle; }
dk_begin; dk_park; dk_settle
[[ -n "$(btn)" ]] && pass "the button at $(btn)" || fail "no MyPaint button in the toolbox"
is "$(pal) $(tool)" "0 0" "no brushes, another tool"
rc; is "$(pal) $(tool)" "-1 0" "right-click: the brushes, the tool stays"; screenshot "mprc-on"
rc; is "$(pal) $(tool)" "0 0" "again: gone"
click $(btn); wait_for 0.8 "click"; dk_park; dk_settle; is "$(pal) $(tool)" "-1 -1" "a click: the tool and its brushes"
rc; is "$(pal) $(tool)" "0 -1" "right-click: gone, MyPaint stays the tool"
key b; wait_for 0.5 "Brush"; rc; is "$(pal) $(tool)" "-1 0" "from the Brush: the brushes"; rc; is "$(pal)" 0 "and gone"
grep -q '^MYPAINT_PANEL=FALSE' "$QA_CFG" && pass "saved" || fail "saved '$(grep '^MYPAINT_PANEL=' "$QA_CFG")'"
assert_no_crash
