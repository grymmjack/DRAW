#!/bin/bash
# =============================================================================
# code-effect-size.sh - the CODE EFFECT window can be sized (Rick 2026-12-27: "code effect windows
# should be resizable - here you can see that it's cutting off tooltip"): one effect's window
#   1. its hint / status line is a row of its own over the whole width; hints show in it
#   2. the corner makes it bigger, the preview with it; the right edge only wider; never too small
#   3. closed and opened again: the size it was left in, also after a restart
# Dump <dump>.codefx: CFXW w h (dialog px) x y w h (viewport px), CFXH hint, CFXB ID x y w h
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== CODE EFFECT: its size ==="
CZ_F="$DRAW_ROOT/QA/.dock-dump.txt.codefx"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=/none/qb64pe" # (no compiler needed: the window is what is tested)
rd() { sleep 0.15; read -r _ W H X Y VW VH <<< "$(grep -m1 '^CFXW ' "$CZ_F")"; read -r _ _ PX PY PW PH <<< "$(grep -m1 '^CFXB PREVIEW ' "$CZ_F")"; }
opened() { [[ "$(head -c 5 "$CZ_F" 2>/dev/null)" == "CFX 1" ]]; }
open_it() { local i; rm -f "$CZ_F"; dk_park; key question; wait_for 0.6 "palette"; type_text "effect: texture > brick"; wait_for 0.5 "filter"; key Return; for i in $(seq 1 30); do sleep 0.2; opened && break; done; wait_for 0.4 "the window"; rd; opened; }
shut() { key Escape; wait_for 0.5 "closed"; }
near() { (( ${1:-0} - ${2:-0} <= $3 && ${2:-0} - ${1:-0} <= $3 )); }
up() { draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; }
up; open_it && pass "BRICK WALL alone: $W x $H" || { fail "it did not open"; return 0 2>/dev/null || exit 0; }
read -r _ _ BX BY BW BH <<< "$(grep -m1 '^CFXB SAVE ' "$CZ_F")"; hover $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "on SAVE"
grep -q '^CFXH SAVE THESE VALUES' "$CZ_F" && pass "SAVE's hint is in the line" || fail "hint: $(grep '^CFXH' "$CZ_F")"; screenshot "cfxsize-hint"
W0=$W; H0=$H; PW0=$PW; PH0=$PH
drag $(( X + VW - 3 )) $(( Y + VH - 3 )) $(( X + VW - 3 + 60 )) $(( Y + VH - 3 + 40 )); wait_for 0.4 "bigger"; rd
(( W > W0 && H > H0 && PW > PW0 + 40 && PH > PH0 + 20 )) && pass "the corner: $W0 x $H0 -> $W x $H, the preview $PW0 x $PH0 -> $PW x $PH" || fail "the corner: $W x $H, preview $PW x $PH (was $W0 x $H0, $PW0 x $PH0)"; screenshot "cfxsize-bigger"
W1=$W; H1=$H
drag $(( X + VW - 2 )) $(( Y + VH / 2 )) $(( X + VW - 2 - 20 )) $(( Y + VH / 2 + 30 )); wait_for 0.4 "narrower"; rd
(( W < W1 )) && [[ $H == $H1 ]] && pass "the right edge: only the width ($W1 -> $W)" || fail "the right edge: $W x $H (was $W1 x $H1)"
W1=$W; shut; open_it; near $W $W1 2 && near $H $H1 2 && pass "opened again: $W x $H" || fail "opened again: $W x $H, left at $W1 x $H1"
shut; draw_quit; draw_settle; up; open_it; near $W $W1 2 && near $H $H1 2 && pass "after a restart: $W x $H" || fail "after a restart: $W x $H, left at $W1 x $H1"
drag $(( X + VW - 3 )) $(( Y + VH - 3 )) $(( X + 30 )) $(( Y + 30 )); wait_for 0.4 "as small as it goes"; rd
(( W == W0 && H >= 200 && H < H0 )) && pass "never too small: $W x $H" || fail "smallest: $W x $H"; screenshot "cfxsize-small"
shut; assert_no_crash
