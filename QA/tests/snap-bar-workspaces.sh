#!/bin/bash
# =============================================================================
# snap-bar-workspaces.sh - QA test: the snapping buttons in the Default workspace, whose file has an
#   edit bar list of its own (Rick 2026-12-25: they were missing there)
#   1. the shipped Default has them, SMART GUIDES SNAP once
#   2. a copy of your own with an old shipped list, untouched: it gets today's
#   3. a copy whose list was changed stays as it is
# Dump: BTNS editbar <place> <action> ... (every entry, scrolled away or not)
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default-2 WORKSPACE_HOME=default-2 WORKSPACES_DIR=/tmp/draw-qa-ws-snapbar STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the snapping buttons in the workspaces ==="
W=/tmp/draw-qa-ws-snapbar; mkdir -p "$W"; rm -f "$W/default-2.workspace"
OLD="undo,redo,|,cut,copy,copy-merged,paste,paste-in-place,|,cut-to-layer,copy-to-layer,|,clear,|,fill-fg,fill-bg,stroke,|,flip-h,flip-v,scale-down,scale-up,rotate-cw,rotate-ccw,|,smart-guides,smart-guides-snap,|,edge-mode,|,flip-canvas-h,flip-canvas-v,|,cmd:413,cmd:2400,cmd:2401,cmd:2471"
NOW="${OLD/,smart-guides-snap/}"; NOW="${NOW%,|,cmd:413*},|,cmd:4000,|,cmd:903,cmd:3749,smart-guides-snap,cmd:3750,cmd:2054,cmd:4001,cmd:4002,cmd:3514"
OLD2="${NOW/,|,cmd:4000/,|,cmd:413,cmd:2400,cmd:2401,cmd:2471,|,cmd:4000}" # as shipped until 2026-12-30
SNAPS="1803 1804 4000 903 3749 911 3750 2054 4001 4002 3514"
bar() { draw_quit; draw_settle; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; dk_begin; dk_park; dk_settle; IDS="$(awk '$1 == "BTN" && $2 == "editbar" && $5 != 0 {printf "%s ", $5}' "$DK_DUMP")"; }
copy() { awk -v o="ORDER=$1" '/^\[/ {s = $0} s == "[EDIT_BAR]" && /^ORDER=/ {$0 = o} {print}' "$DRAW_ROOT/ASSETS/WORKSPACES/default-2.workspace" > "$W/default-2.workspace"; }
bar; [[ "$(grep -m1 '^WSA ' "$DK_DUMP")" == *default-2* ]] && pass "the Default workspace" || fail "$(grep '^WSA' "$DK_DUMP")"
[[ " $IDS" == *" $SNAPS " ]] && pass "shipped: the snapping buttons, last on the bar" || fail "shipped: $IDS"
[[ "$(grep -o '\b911\b' <<< "$IDS" | wc -l)" == 1 ]] && pass "SMART GUIDES SNAP once" || fail "911 twice: $IDS"; screenshot "snap-bar-default"
copy "$OLD"; bar; [[ " $IDS" == *" $SNAPS " ]] && pass "your copy with the old list: they are there" || fail "old copy: $IDS"
copy "$OLD2"; bar; [[ " $IDS" == *" $SNAPS " && " $IDS" != *" 2471 "* ]] && pass "your copy with the list of until 2026-12-30: the one of today" || fail "old copy 2: $IDS"
copy "${OLD/,cmd:2400/}"; bar; [[ " $IDS" == *" 413 2401 2471 " && " $IDS" == *" 910 911 "* && " $IDS" != *" 4000 "* ]] && pass "a changed list stays" || fail "changed copy: $IDS"
draw_quit; draw_settle; rm -f "$W/default-2.workspace"; rmdir "$W" 2>/dev/null || true
