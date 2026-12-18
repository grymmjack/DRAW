#!/bin/bash
# =============================================================================
# chord-marquee-expand.sh — QA test: M+= / M+- grow / shrink the selection by 1 px,
# M+Shift+= / M+Shift+- by NUDGE_N px (actions 1410-1413, CTX_M_HELD chord).
#
# Reads the selection's box from the dock dump (MARQ active made x y w h selection): until
# 2026-12-18 this compared pictures, the marching ants made every pair differ, and
# the two Shift chords had never fired on any OS (bound to 61 / 45; Shift makes the
# keys + and _).
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt NUDGE_N=10
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

# chord INITIATOR SECONDARY [shift] - held down in that order, let go in reverse
chord() {
    draw_focus
    dbg "chord $1+${3:+$3+}$2"
    raw_key down "$1";            sleep 0.15
    [[ -n "${3-}" ]] && { raw_key down "$3"; sleep 0.10; }
    raw_key down "$2";            sleep 0.20
    raw_key up "$2";              sleep 0.05
    [[ -n "${3-}" ]] && { raw_key up "$3"; sleep 0.05; }
    raw_key up "$1";              sleep 0.15
}
sel() { # -> S_ON S_X S_Y S_W S_H (a hover makes DRAW render, so the dump is current)
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ _ _ S_X S_Y S_W S_H S_ON _ <<< "$(grep -m1 '^MARQ ' "$DK_DUMP")"
}
grown() { # N WHAT - the box is the one at the start, N px larger on every side
    sel
    [[ "$S_X $S_Y $S_W $S_H" == "$(( X0 - $1 )) $(( Y0 - $1 )) $(( W0 + 2 * $1 )) $(( H0 + 2 * $1 ))" ]] \
        && pass "$2: $S_W x $S_H at $S_X,$S_Y" \
        || fail "$2: $S_W x $S_H at $S_X,$S_Y (from $W0 x $H0 at $X0,$Y0, wanted $1 px more a side)"
}

info "=== M+= / M+- Selection Expand/Contract Chord Test ==="
canvas_focus b
wait_for 0.3 "Brush tool ready"
key m
wait_for 0.3 "Marquee tool"
drag $(( CANVAS_CX - 15 )) $(( CANVAS_CY - 10 )) $(( CANVAS_CX + 15 )) $(( CANVAS_CY + 10 ))
wait_for 0.4 "Marquee created"
sel; X0=$S_X; Y0=$S_Y; W0=$S_W; H0=$S_H
[[ "${W0:-0}" -gt 4 && "${H0:-0}" -gt 4 ]] && pass "a selection: $W0 x $H0 at $X0,$Y0" || fail "no selection: $(grep -m1 '^MARQ ' "$DK_DUMP")"

chord m equal;       grown 1  "M+= grows it by 1 px"
chord m minus;       grown 0  "M+- shrinks it back"
chord m equal shift; grown 10 "M+Shift+= grows it by NUDGE_N"
chord m minus shift; grown 0  "M+Shift+- shrinks it back"

key ctrl+d
wait_for 0.3 "Deselect"
chord m equal shift
sel
[[ "$S_ON" == 0 ]] && pass "no selection: the chord does nothing" || fail "a selection out of nothing: $S_ON $S_W x $S_H"
assert_window_exists
