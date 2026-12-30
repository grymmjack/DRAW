#!/bin/bash
# =============================================================================
# walkthrough-panel-buttons.sh - QA test: a panel's own button has no command name; a walkthrough shows the
#   click and not "COMMAND 3429" (TOOLS/WALK WALK_did)
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_COUNTDOWN=0 WALK_HOLD_FILES=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/art-window-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"; source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== A walkthrough: buttons without a name ==="
WB_DIR="$(mktemp -d /tmp/draw-qa-walkb-XXXXXX)"
DRAW_EXTRA_ARGS="--new ansi-80x25"; draw_launch 15; DRAW_EXTRA_ARGS=""; dk_begin; wait_for 1.5 "launched"
txp_tab FILL
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 1.0 "it records"
txp_click GCURVE2; wait_for 0.5 "a curve"; txp_click GRULE1; wait_for 0.5 "a dither"; dk_settle
l="$(grep -m1 '^WALK ' "$DK_DUMP" | tr -d '\r')"; W_PATH="${l#*|}"; read -r _ W_ON _ _ _ _ _ _ _ S1 S2 WY _ <<< "${l%%|*}"
[[ "$W_ON" == 1 ]] && pass "it records" || fail "not recording: $l"
click $(( (S1 + S2) / 2 )) "$WY"; aw_wait WALKTHROUGH; aw_click OK; wait_for 0.6 "stopped"
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$W_PATH" "$WB_DIR/last.png" > "$WB_DIR/look.txt" 2>&1 || fail "it does not read: $(tail -1 "$WB_DIR/look.txt")"
n=$(grep -c '^IN' "$WB_DIR/look.txt"); (( n > 2 )) && pass "$n lines of input" || fail "only $n lines of input"
grep -iE '^IN.*Command [0-9]' "$WB_DIR/look.txt" > "$WB_DIR/bad" && fail "a number for a name: $(head -3 "$WB_DIR/bad" | tr '\n' ' ')" || pass "no command by its number"
assert_no_crash
rm -rf -- "${WB_DIR:?}"
info "=== done ==="
