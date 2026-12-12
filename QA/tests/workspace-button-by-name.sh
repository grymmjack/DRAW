#!/bin/bash
# =============================================================================
# workspace-button-by-name.sh — QA test (WS-2, 2026-12-12): a "Workspace: X"
# button on a toolbar is the workspace by NAME (ws:<id>), not by its place in
# the workspace list. Before, the toolbar editor saved cmd:2412 - action
# WS_ACT_SLOT0 + the list index - so a workspace file added / removed / renamed
# re-pointed the button at another workspace.
#   1. [TOOLBOX] BUTTONS=...,ws:zz-target reads back as a button named ws:zz-target
#   2. a new workspace (aa-new, sorts before zz-target) + Reload Workspaces: the
#      button keeps its name and its action follows the list (+1)
#   3. clicking it switches to ZZ Target
# Dump: BTN <panel> <i> <kind> <id> <name> x y w h (viewport px), WSA <active id>.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=/tmp/draw-qa-ws-btn STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
WSD="/tmp/draw-qa-ws-btn"
mkdir -p "$WSD"; rm -f "$WSD"/*.workspace
printf '; QA fixture\n[WORKSPACE]\nNAME=WSB Base\n[TOOLBOX]\nOWN_BUTTONS=TRUE\nCOLUMNS=1\nBUTTONS=move,brush,ws:zz-target\n' > "$WSD/wsb-base.workspace"
printf '; QA fixture\n[WORKSPACE]\nNAME=ZZ Target\n' > "$WSD/zz-target.workspace"

pal() { # QUERY - run a command palette entry
    local try
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" && break
    done
    type_text "$1"; wait_for 1.2 "filtered"; key Return; wait_for 1.5 "$1"; dk_settle
}
wsa() { awk '$1=="WSA" {print $2}' "$DK_DUMP"; }
btn() { grep -m1 '^BTN [A-Za-z]* [0-9]* [0-9]* [0-9]* ws:zz-target ' "$DK_DUMP"; }

info "=== a workspace button by name ==="
dk_begin
pal "reload workspaces" # (the WORKSPACES_DIR folder is read after startup's scan)
pal "workspace: wsb base"
W=$(wsa); [[ "$W" == "wsb-base" ]] && pass "starts in WSB Base" || fail "started in '$W' (want wsb-base)"

B=$(btn)
read -r _ _ _ _ A1 _ BX BY BW BH <<< "$B"
[[ -n "$B" ]] && pass "ws:zz-target is a toolbox button (action $A1)" || { fail "no ws:zz-target button: $(grep '^BTN' "$DK_DUMP" | head -5)"; assert_no_crash; exit 0; }

printf '; QA fixture\n[WORKSPACE]\nNAME=AA New\n' > "$WSD/aa-new.workspace"
pal "reload workspaces"
wait_for 1.0 "buttons re-read"; dk_park; dk_settle
B=$(btn)
read -r _ _ _ _ A2 _ BX BY BW BH <<< "$B"
if [[ -z "$B" ]]; then
    fail "after a new workspace + reload the button is gone: $(grep '^BTN' "$DK_DUMP" | head -5)"
elif (( A2 == A1 + 1 )); then
    pass "a workspace added before it: still ws:zz-target, action $A1 -> $A2"
else
    fail "after a new workspace + reload: action $A1 -> $A2 (want $((A1 + 1)))"
fi

click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 1.5 "the ZZ Target button"; dk_park; dk_settle
W=$(wsa); [[ "$W" == "zz-target" ]] && pass "the button switches to ZZ Target" || fail "after the button: '$W' (want zz-target)"

assert_no_crash
