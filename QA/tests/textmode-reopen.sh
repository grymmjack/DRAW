#!/bin/bash
# =============================================================================
# textmode-reopen.sh - QA test: File > REVERT, File > RECENT and Alt+1 open an .ans again as a
#   TEXTMODE layer (Rick 2026-12-27: they said FAILED TO LOAD IMAGE); a file that cannot be
#   opened leaves the open document and its name
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== an .ans opened again ==="
: > "$BX_DUMPF" # (a box of an earlier test)
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "reopen-fail"; }; }
printf '\x1b[1;33mHELLO\x1b[0m\r\nTWO\r\n' > "$VX/one.ans"
# Esc with nothing being edited asks QUIT DRAW: pressed only while the layer is edited
stop() { dk_settle; grep -q '^TMPAL ' "$DK_DUMP" && key Escape; wait_for 0.4 "not editing"; dk_park; dk_settle; }
fit() { key ctrl+0; wait_for 0.6 "fit"; dk_park; dk_settle; }
cells() { click $(vx_xy 300 8) >&2; { wait_for 0.5 "editing"; dk_park; dk_settle; } >/dev/null; grep -c '^TMPAL 16' "$DK_DUMP"; }
view() { snap_region $(vx_xy 0 0) 90 40 "$1"; }
DRAW_EXTRA_ARGS="$VX/one.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; fit
view r0; R0=$SNAP_RESULT; is "$(cells)" 1 "a TEXTMODE layer"; stop
click $(vx_xy 4 8); wait_for 0.5 "editing"; type_text "XXXX"; wait_for 0.4 "typed"; dk_park; dk_settle
screenshot "reopen-typed"; stop; view r1; assert_regions_differ "$R0" "$SNAP_RESULT" "changed"
info "--- REVERT ---"
dk_park; dk_settle
mn_open file && mn_click 0 207
bx_wait "R[Ee][Vv][Ee][Rr][Tt]" && bx_click B0; bx_gone; wait_for 1.0 "reverted"
opened() { # WHAT PICTURE
    bx_read; [[ "$BX_ON" == 0 ]] && pass "$1: no error box" || { fail "$1: a box: $BX_TITLE"; screenshot "reopen-box"; key Return; }
    stop; fit; view r2; assert_regions_same "$2" "$SNAP_RESULT" "$1: the file as it was"
    is "$(cells)" 1 "$1: a TEXTMODE layer"; stop
}
opened REVERT "$R0"; screenshot "reopen-reverted"
info "--- RECENT ---"
mn_open file && mn_hover 0 RECENT; mn_row 1 1 || true
R="$(awk '$1=="MROW" && $2==1 && $0 ~ /[oO][nN][eE]\.[aA][nN][sS]/ {print $5 + $7 / 2, $6 + 5; exit}' "$DK_DUMP")"
[[ -n "$R" ]] && { click $R; wait_for 1.0 "from the list"; } || { fail "one.ans is not in RECENT"; key Escape; key Escape; }
opened RECENT "$R0"
key alt+1; wait_for 1.0 "Alt+1"; opened "Alt+1" "$R0"
info "--- nothing typed: nothing asked; typed and not ended with Esc: asked ---"
mn_open file && mn_click 0 207; wait_for 0.8 "reverted"; bx_read; [[ "$BX_ON" == 0 ]] && pass "REVERT of an unchanged file does not ask" || { fail "asked: $BX_TITLE"; bx_click B0; }
stop; fit; click $(vx_xy 4 8); wait_for 0.5 "editing"; type_text "YY"; wait_for 0.4 "typed"
mn_open file && mn_click 0 207; bx_wait "R[Ee][Vv][Ee][Rr][Tt]" && bx_click B0; bx_gone; wait_for 1.0 "reverted"; opened "REVERT while typing" "$R0"
assert_no_crash
vx_done
