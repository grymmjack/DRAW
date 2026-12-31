#!/bin/bash
# =============================================================================
# tooltip-parts.sh - QA test: a tooltip has its name first, the key as a cap at the
# right, then the text, wrapped (Rick signed the mockup off 2026-12-31). The BRUSH
# button of the toolbox: "b - BRUSH - Paint continuously." + a long second line.
#
# Dump: TIP x y w h rows keys | name.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt HELP_CARD_ENABLED=FALSE THEME=DEFAULT
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Tooltip: parts ==="
dk_begin
dk_p toolbar || dk_p toolbox
found=
for (( y = P_Y + 60; y < P_Y + 116; y += 18 )); do
    for (( x = P_X + 8; x < P_X + P_W; x += 17 )); do
        hover "$x" "$y"; wait_for 0.9 "tooltip"
        t="$(command grep '^TIP ' "$DK_DUMP.tip" 2>/dev/null)"
        [[ $t == *"| BRUSH"* ]] && { found=1; break 2; }
    done
done
[[ -n $found ]] && pass "the BRUSH button's tip: $t" || { fail "no tip named BRUSH (last: $t)"; exit; }
read -r _ TX TY TW TH ROWS KEYS _ <<< "$t"
screenshot tooltip-brush
[[ $KEYS == B ]] && pass "its key: B" || fail "its key: '$KEYS'"
(( ROWS >= 3 )) && pass "the text wraps: $ROWS rows" || fail "the text wraps: $ROWS rows"
(( TW < 330 )) && pass "not one very wide line: $TW px" || fail "not one very wide line: $TW px"
(( TX >= 0 && TY >= 0 && TX + TW <= VIEWPORT_W && TY + TH <= VIEWPORT_H )) && pass "all of it in the window" || fail "in the window: $TX $TY $TW $TH"
assert_no_crash
