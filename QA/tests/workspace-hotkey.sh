#!/bin/bash
# =============================================================================
# workspace-hotkey.sh — QA test: a workspace's HOTKEY= (Rick 2026-12-12: "allow
# binding LAYOUTs to hotkeys ... press CTRL+SHIFT+F12 or something to toggle text
# mode"). CFG/WORKSPACE WS_hotkeys_build, GUI/WORKSPACE-APPLY WS_hotkey_at% / _fire.
#   1. Ctrl+Shift+F12 from Default -> HK Alpha; again -> back to Default
#   2. from HK Beta (palette): Ctrl+Shift+F12 -> HK Alpha; again -> back to HK Beta
#   3. Ctrl+Alt+B (HK Beta's own) works from HK Alpha
#   4. refused keys do nothing: HK Dup has Alpha's key (Alpha keeps it),
#      HK Plain has shift+x (a plain key is typing)
#   5. it works while a TEXTMODE layer is being edited (the use it is for)
# Dump: WSA <active workspace id>, TMB ... <edit slot> (9th field).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=/tmp/draw-qa-ws-hotkey STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
WSD="/tmp/draw-qa-ws-hotkey"
mkdir -p "$WSD"; rm -f "$WSD"/*.workspace
fx() { printf '; QA fixture\n[WORKSPACE]\nNAME=%s\nHOTKEY=%s\n[CHROME]\nLAYER_PANEL=%s\n' "$2" "$3" "$4" > "$WSD/$1.workspace"; }
fx hk-alpha "HK Alpha" "ctrl+shift+f12" HIDE
fx hk-beta  "HK Beta"  "Ctrl+Alt+B"     SHOW
fx hk-dup   "HK Dup"   "ctrl+shift+F12" SHOW
fx hk-plain "HK Plain" "shift+x"        SHOW

pal() { # QUERY - run a command palette entry
    local try
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" && break
    done
    type_text "$1"; wait_for 1.2 "filtered"; key Return; wait_for 1.5 "$1"; dk_settle
}
wsa() { awk '$1=="WSA" {print $2}' "$DK_DUMP"; }
hk() { dk_park; key "$1"; wait_for 1.2 "$1"; dk_park; dk_settle; }
want() { # WANT WHAT
    local w; w=$(wsa)
    [[ "$w" == "$1" ]] && pass "$2: $w" || fail "$2: '$w' (want $1)"
}

info "=== workspace HOTKEY= ==="
dk_begin
pal "reload workspaces"
wait_for 1.0 "the reload's slow frames (a key tap inside one frame is never seen down)"; dk_park; dk_settle
want default "starts in Default"

# 1. on and off from Default
hk ctrl+shift+F12; want hk-alpha "Ctrl+Shift+F12 -> HK Alpha"
hk ctrl+shift+F12; want default "pressed again -> back to Default"

# 2. back to the one it came from
pal "workspace: hk beta"; want hk-beta "palette -> HK Beta"
hk ctrl+shift+F12; want hk-alpha "Ctrl+Shift+F12 from HK Beta -> HK Alpha"
hk ctrl+shift+F12; want hk-beta "pressed again -> back to HK Beta (where it came from)"

# 3. another workspace's own hotkey, from inside a workspace
hk ctrl+shift+F12; want hk-alpha "HK Alpha again"
hk ctrl+alt+b; want hk-beta "Ctrl+Alt+B (HK Beta's) from HK Alpha -> HK Beta"
hk ctrl+alt+b; want hk-alpha "Ctrl+Alt+B again -> back to HK Alpha"

# 4. refused keys
hk shift+x; want hk-alpha "shift+x (HK Plain: a plain key is refused) switches nothing"
hk ctrl+shift+F12; want hk-beta "the shared key stays HK Alpha's (HK Dup refused): back to HK Beta, where Alpha came from"

# 5. while a TEXTMODE layer is being edited (an .ans opens being edited)
ANS="$WSD/hk.ans"
printf '\033[0;1;31mHELLO\r\n' > "$ANS"
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$ANS"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened hk.ans"
N=0; while [[ ! -f "$DK_DUMP" && $N -lt 20 ]]; do sleep 0.2; N=$((N + 1)); done
dk_park; dk_settle # (no dk_begin: its Escape would end the editing)
SLOT=$(awk '$1=="TMB" {print $9}' "$DK_DUMP")
[[ -n "$SLOT" && "$SLOT" != 0 ]] || { key t; wait_for 0.8 "the Text tool"; dk_park; dk_settle; SLOT=$(awk '$1=="TMB" {print $9}' "$DK_DUMP"); }
if [[ -n "$SLOT" && "$SLOT" != 0 ]]; then
    pass "a TEXTMODE layer is being edited (slot $SLOT)"
    W0=$(wsa)
    hk ctrl+shift+F12; want hk-alpha "Ctrl+Shift+F12 while editing TEXTMODE -> HK Alpha"
    hk ctrl+shift+F12; want "$W0" "... and back"
    S2=$(awk '$1=="TMB" {print $9}' "$DK_DUMP")
    [[ "$S2" == "$SLOT" ]] && pass "still editing the TEXTMODE layer after the round trip (slot $S2)" || fail "editing slot after the round trip: '$S2' (was $SLOT)"
else
    info "TMB: [$(grep -m1 '^TMB ' "$DK_DUMP")]"
    fail "no TEXTMODE layer being edited - step 5 not run"
fi

assert_no_crash
