#!/bin/bash
# =============================================================================
# workspace-missing-panels.sh — QA test: a workspace whose [DOCK] leaves a
# classic panel out (TXW-1, Rick 2026-12-12: "in textmode it isn't allowing me to
# show the organizer or drawer"). The TEXTMODE workspace's tree had no
# organizer / drawer and no advbar, six others no charmap: a dock panel with no
# slot is never drawn, so its View toggle did nothing.
# GUI/DOCK.BM DOCK_adopt_new_panels now places each one: organizer under the
# toolbox, drawer under the organizer, the others a column on their side.
#
# Dump: P name shown live x y w h slot ... (QA/dock-lib.sh)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=/tmp/draw-qa-ws-missing STOCK_DEFAULT_LAYOUT=0 WORKSPACE_SAVE_PROMPT=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
WSD="/tmp/draw-qa-ws-missing"
mkdir -p "$WSD"; rm -f "$WSD"/*.workspace
cat > "$WSD/ws-missing.workspace" <<'EOF'
; QA fixture: a tree without organizer / drawer / advbar / charmap
[WORKSPACE]
NAME=WS Missing
[CHROME]
TOOLBOX=SHOW
ORGANIZER=HIDE
DRAWER=HIDE
ADVANCED_BAR=HIDE
CHARMAP=HIDE
LAYER_PANEL=SHOW
[DOCK]
LEFT.1=AUTO; toolbox
RIGHT.1=AUTO; layers
EOF

pal() { # QUERY - run a command palette entry
    local try
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" && break
    done
    type_text "$1"; wait_for 1.2 "filtered"; key Return; wait_for 1.5 "$1"; dk_settle
}
wsa() { awk '$1=="WSA" {print $2}' "$DK_DUMP"; }
shows() { # NAME LABEL - docked, laid out, with a size
    if dk_visible "$1" && (( P_W > 0 && P_H > 0 )); then
        pass "$2: $1 shows (${P_W}x${P_H} at $P_X,$P_Y)"
    else
        dk_p "$1"; fail "$2: $1 not shown (shown $P_SHOWN slot $P_SLOT ${P_W}x${P_H}); tree: $(dk_tree)"
    fi
}

info "=== a workspace tree missing classic panels ==="
dk_begin
pal "reload workspaces"
wait_for 1.0 "the reload's slow frames"; dk_park; dk_settle
pal "workspace: ws missing"
w=$(wsa); [[ "$w" == ws-missing ]] && pass "in WS Missing" || fail "workspace '$w' (want ws-missing)"

pal "toggle organizer"; shows organizer "View > Organizer"
dk_p toolbox; tbs=$P_SLOT; dk_p organizer
if (( tbs > 0 && P_SLOT > 0 )); then
    dk_slot "$tbs"; tcol=$S_COL; tord=$S_ORD; dk_slot "$P_SLOT"
    (( S_COL == tcol && S_ORD == tord + 1 )) && pass "the organizer sits under the toolbox" \
        || fail "organizer at col $S_COL ord $S_ORD, toolbox col $tcol ord $tord"
fi
pal "toggle drawer"; shows drawer "View > Drawer"
pal "toggle advanced bar"; shows advbar "View > Advanced Bar"
pal "toggle character map"; shows charmap "View > Character Map"

pal "toggle drawer"
dk_p drawer; (( P_SHOWN == 0 )) && pass "View > Drawer again hides it" || fail "drawer still shown ($P_SHOWN)"
assert_no_crash
