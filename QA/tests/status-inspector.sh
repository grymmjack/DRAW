#!/bin/bash
# =============================================================================
# status-inspector.sh — QA test: the INSPECTOR's button in the status bar (GUI/STATUS): left of
# the palette name over the color strip and the status bar, a click shows / hides the panel, it is
# lit while it shows, its tooltip; the color strip at the top = the thin one at the bar's right end,
# with the badges left of it.
# Dump: SINS x1 y1 x2 y2 tall lit
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the INSPECTOR's button in the status bar ==="
si() { read -r _ X1 Y1 X2 Y2 TALL LIT _ <<< "$(grep -m1 '^SINS ' "$DK_DUMP")"; }
go() { DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; dk_begin; dk_park; dk_settle; si; }
press() { click $(( ${2:-(X1 + X2) / 2} )) $(( $1 )); wait_for 0.8 "the button"; dk_park; dk_settle; si; }
shot() { snap_region "$X1" "$Y1" $(( X2 - X1 + 1 )) $(( Y2 - Y1 + 1 )) "$1"; }
# [macOS] the bar's end keeps clear of the window's round corner, where a press is a resize
CORNER=0; [[ "$(uname)" == Darwin ]] && CORNER=10
go
fx="$TALL $LIT $(( X2 - X1 + 1 ))x$(( Y2 - Y1 + 1 ))"
[[ "$fx" == "1 0 20x22" ]] && pass "over both rows, 20 x 22, not lit" || fail "tall lit size: $fx"
screenshot "status-inspector-off"; shot "si-off"; A="$SNAP_RESULT"
press "Y1 + 4"; [[ "$LIT" == 1 ]] && pass "a click in the color strip's row: the INSPECTOR shows" || fail "lit $LIT"
grep -q '^INSP ' "$DK_DUMP" && pass "the panel is there" || fail "no INSP line"
screenshot "status-inspector-on"; shot "si-on"; assert_regions_differ "$A" "$SNAP_RESULT" "lit"
press "Y2 - 3"; [[ "$LIT" == 0 ]] && pass "a click in the status bar's row: gone again" || fail "lit $LIT"
shot "si-off2"; assert_regions_same "$A" "$SNAP_RESULT" "as it was"
hover $(( X1 + 9 )) $(( Y1 + 9 )); wait_real 1.6; dk_settle
grep -m1 '^TIP ' "$DK_DUMP" | grep -qi 'inspector' && pass "its tooltip" || fail "tip: $(grep -m1 '^TIP ' "$DK_DUMP")"
screenshot "status-inspector-tip"; dk_park; dk_settle
read -r _ _ _ _ _ _ _ _ C2 _ <<< "$(grep -m1 '^CREC ' "$DK_DUMP")"
(( C2 <= VIEWPORT_W - 2 - CORNER )) && pass "REC stays out of the window's corner ($C2)" || fail "REC ends at $C2 of $VIEWPORT_W"
draw_quit; draw_settle; rm -f "$DK_DUMP"
go --option PALETTE_STRIP_EDGE=TOP
[[ "$TALL $(( Y2 - Y1 + 1 )) $X2" == "0 $STATUS_H $(( VIEWPORT_W - 1 - CORNER ))" ]] && pass "the strip at the top: the thin button at the right end" || fail "tall h x2: $TALL $(( Y2 - Y1 + 1 )) $X2"
read -r _ _ _ _ _ _ _ C1 C2 _ <<< "$(grep -m1 '^CREC ' "$DK_DUMP")"
(( C2 < X1 )) && pass "REC ends left of it ($C2 < $X1)" || fail "REC $C1-$C2, button $X1"
screenshot "status-inspector-thin"
press "Y1 + 3"; [[ "$LIT" == 1 ]] && pass "the thin one works too" || fail "lit $LIT"
assert_no_crash
