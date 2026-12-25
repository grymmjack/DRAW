#!/bin/bash
# =============================================================================
# workspace-configurator.sh - QA test: View > Workspace > Configure Workspaces
# (action 2401), the window WSCW_ in GUI/WORKSPACE-CONFIG.
#   1 it opens on the workspace in use (ANNOTATE), nothing to save; Esc closes it, nothing changed
#   2 PANELS: STATUS BAR to HIDE marks it changed; Esc asks; STAY HERE stays; back to KEEP
#     and to HIDE; SAVE writes the file with that key only added
#   3 OPTIONS: an empty name is refused; the hotkey says which key it is
#   4 KEYS: ADD A LINE, typed, saved; X takes it out
#   5 NEW: a name DRAW ships is refused, another is saved under that name; picking another
#     one with changes asks: DON'T SAVE goes there
#   6 DELETE asks, then the file is gone; a built-in one: AS SHIPPED
#   7 DEFAULT: nothing to edit
# Dump <dock dump>.artw: ARTWX = id changed ask tab keys.
# QA-OPTIONS: WORKSPACE=annotate DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
tb_reset_ws

wx() { aw_read; sed -n 's/^ARTWX //p' <<< "$AW" | cut -d' ' -f"$1"; } # 1 id, 2 changed, 3 ask, 4 tab
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: '$1', wanted '$2'"; }
row_of() { local i=0 f n; for n in $(sed -n 's/^ARTWC \(W_[0-9]*\) .*/\1/p' <<< "$AW"); do echo "$n"; done; }
pick() { # NAME of the file: clicks rows until it is the picked one
    local r; aw_read
    for r in $(row_of); do aw_click "$r"; [[ "$(wx 1)" == "$1" ]] && return 0; done; fail "no workspace $1 in the list"; return 1
}

info "=== Configure Workspaces ==="
wait_for 0.8 "settle"; key Escape; dk_park; dk_settle
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 60 )) 240 120 "before"; S0="$SNAP_RESULT"

# --- 1 -----------------------------------------------------------------------------------
aw_cmd "configure work"; aw_wait CONFIGURE_WORKSPACES
is "$(wx 1) $(wx 2)" "annotate 0" "it opens on the workspace in use, unchanged"
screenshot "workspace-configurator"
key Escape; wait_for 0.5 "closed"; aw_read; is "$AW_ON" 0 "Esc closes it"
dk_park; dk_settle; snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 60 )) 240 120 "after"
assert_regions_same "$S0" "$SNAP_RESULT" "nothing changed"
[[ -z "$(tb_ws_file)" ]] && pass "nothing saved" || fail "saved: $(tb_ws_file)"

# --- 2 -----------------------------------------------------------------------------------
aw_cmd "configure work"; aw_wait CONFIGURE_WORKSPACES
F="$TB_WS_DIR/annotate.workspace"
[[ "$(aw_v CHROME_MENUBAR)" =~ ^(KEEP|SHOW|HIDE)$ ]] && pass "MENU BAR: ${BASH_REMATCH[1]}" || fail "MENU BAR: '$(aw_v CHROME_MENUBAR)'"
W0="$(aw_v CHROME_MENUBAR)"; W1=HIDE; [[ "$W0" == HIDE ]] && W1=SHOW
aw_click "CHROME_MENUBAR_$W1"; is "$(aw_v CHROME_MENUBAR) $(wx 2)" "$W1 1" "MENU BAR: changed, not saved"
key Escape; wait_for 0.3 "asks"; is "$(wx 3)" 1 "Esc asks first"
screenshot "workspace-configurator-ask"
aw_click A_STAY; is "$AW_ON $(wx 3) $(wx 2)" "1 0 1" "STAY HERE: still open, still changed"
aw_click OK "SAVE"; is "$(wx 2)" 0 "SAVE"
grep -qi "^MENUBAR=$W1" "$F" && pass "the file has MENUBAR=$W1" || fail "MENUBAR in $F: $(grep -i menubar "$F")"

# --- 3 -----------------------------------------------------------------------------------
aw_click T_OPTIONS; is "$(wx 4)" 5 "OPTIONS"
N0="$(aw_v WORKSPACE_NAME)"
aw_box WORKSPACE_NAME; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "name"; key ctrl+a; key Delete; key Tab; wait_for 0.3 "empty"; aw_read
[[ "$(aw_err)" == NAME* ]] && pass "no name: $(aw_err)" || fail "no name: err '$(aw_err)'"
aw_click OK; is "$(wx 2)" 1 "... and SAVE waits"
aw_type WORKSPACE_NAME "$N0"; is "$(aw_err)" "" "the name again"
aw_type WORKSPACE_HOTKEY "Ctrl+Shift+F12"; [[ -n "$(aw_v HK)" ]] && pass "HOTKEY: $(aw_v HK)" || fail "HOTKEY: nothing said"
screenshot "workspace-configurator-options"

# --- 4 -----------------------------------------------------------------------------------
aw_click T_KEYS; K0=$(grep -c '^ARTWV KEYS_K' <<< "$AW")
aw_into ADD:KEYS BODY; aw_click ADD:KEYS; K1=$(grep -c '^ARTWV KEYS_K' <<< "$AW"); is "$K1" $(( K0 + 1 )) "ADD A LINE"
type_text "9"; key Tab; type_text "ellipse"; key Tab; wait_for 0.3 "typed"; aw_read
screenshot "workspace-configurator-keys"
aw_click OK; grep -q '^9=ellipse' "$F" && pass "the file has the key 9=ellipse" || fail "[KEYS] in $F: $(grep -A9 '^\[KEYS' "$F" | tr '\n' ' ')"
grep -q '^HOTKEY=Ctrl+Shift+F12' "$F" && pass "... and the hotkey" || fail "HOTKEY: $(grep '^HOTKEY' "$F")"
N=0; for i in $(seq 1 "$K1"); do [[ "$(aw_v "KEYS_K$i")" == 9 ]] && N=$i; done
X=$(sed -n 's/^ARTWC \(X:[0-9]*\) [0-9].*/\1/p' <<< "$AW" | sed -n "${N}p")
aw_into "$X" BODY; aw_click "$X"; is "$(grep -c '^ARTWV KEYS_K' <<< "$AW")" "$K0" "X takes the line out"
aw_click OK; grep -q '^9=ellipse' "$F" && fail "9=ellipse is still in the file" || pass "... and out of the file"

# --- 5 -----------------------------------------------------------------------------------
aw_click NEW; is "$(wx 1) $(wx 4)" "(new) 5" "NEW: a new one, on OPTIONS"
aw_type WORKSPACE_NAME "Photoshop"; [[ "$(aw_err)" == *"BUILT IN"* ]] && pass "refused: $(aw_err)" || fail "a built-in name: '$(aw_err)'"
aw_type WORKSPACE_NAME "Qa Desk"; is "$(aw_err)" "" "QA DESK is free"
aw_click OK; is "$(wx 1) $(wx 2)" "qa-desk 0" "saved as qa-desk"
grep -q '^NAME=Qa Desk' "$TB_WS_DIR/qa-desk.workspace" && pass "qa-desk.workspace" || fail "no qa-desk.workspace: $(command ls "$TB_WS_DIR" | tr '\n' ' ')"
aw_click T_PANELS; aw_click CHROME_STATUS_BAR_HIDE; aw_click W_1; is "$(wx 1) $(wx 3)" "qa-desk 1" "another one clicked: asks first"
aw_click A_DROP; [[ "$(wx 1)" != qa-desk && "$(wx 2)" == 0 ]] && pass "DON'T SAVE: goes to $(wx 1)" || fail "DON'T SAVE: $(wx 1) changed $(wx 2)"
grep -qi '^STATUS' "$TB_WS_DIR/qa-desk.workspace" && fail "qa-desk has the dropped change" || pass "the dropped change is not in the file"

# --- 6 -----------------------------------------------------------------------------------
pick qa-desk && { aw_click DEL; is "$(wx 3)" 2 "DELETE asks"; aw_click A_DEL; [[ ! -f "$TB_WS_DIR/qa-desk.workspace" ]] && pass "DELETE: the file is gone" || fail "qa-desk.workspace is still there"; }
pick annotate && { is "$(aw_v DELT)" "AS SHIPPED" "a built-in one of yours"; aw_click DEL; aw_click A_DEL; [[ ! -f "$F" ]] && pass "AS SHIPPED: your copy is gone" || fail "$F is still there"; is "$(wx 1)" annotate "... and it is still in the list"; }

# --- 7 -----------------------------------------------------------------------------------
pick default && { aw_box T_PANELS && [[ "$BX" -ge 0 && "$BW" -gt 0 ]] && fail "DEFAULT has tabs" || pass "DEFAULT: nothing to edit"; }
screenshot "workspace-configurator-default"
key Escape; wait_for 0.6 "closed"; aw_read; is "$AW_ON" 0 "closed"
assert_no_crash
tb_reset_ws
