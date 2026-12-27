#!/bin/bash
# =============================================================================
# zoom-wheel-steps.sh - a wheel tick in takes back a tick out (Rick 2026-12-27: "zoom out with wheel,
# tick, tick, tick 3 times, then zoom in once, it zooms in much farther than the ticks")
#   1. an opened image larger than the canvas, whatever zoom it opens at: out 3 ticks, in: the zooms
#      come back in turn
#   2. from 100%: 75, 50, 25 and back; from 300% down and up
# Dump: VIEW zoom% offsetX offsetY tool
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== wheel zoom steps ==="
F="/tmp/draw-qa-zw-$$.png"; magick -size 1400x900 gradient:red-blue "PNG32:$F"
BASE="$DRAW_EXTRA_ARGS"; DRAW_EXTRA_ARGS="$BASE $F"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; DRAW_EXTRA_ARGS="$BASE"
dk_begin; dk_park; dk_settle
CX=480; CY=250
z() { dk_settle >&2; awk '$1=="VIEW" {print $2; exit}' "$DK_DUMP"; }
tick() { { "scroll_$1" "$CX" "$CY"; wait_for 0.3 "a tick $1"; } >&2; z; }
walk() { # WHAT: 3 ticks out, 3 in
    local a b c d r
    a=$(z); b=$(tick down); c=$(tick down); d=$(tick down); info "$1: $a -> $b -> $c -> $d"
    (( a > b && b > c && c >= d )) && pass "$1: out $a, $b, $c, $d" || fail "$1: out $a, $b, $c, $d"
    r=$(tick up); [[ "$r" == "$c" || "$c" == "$d" ]] && pass "$1: one tick in: $r" || fail "$1: one tick in from $d: $r, not $c"
    r=$(tick up); [[ "$r" == "$b" || "$c" == "$d" ]] && pass "$1: the next: $r" || fail "$1: the next: $r, not $b"
}
walk "as it opened"
key ctrl+0; wait_for 0.4 "100%"; for i in $(seq 1 12); do Z=$(z); (( Z == 100 )) && break; (( Z < 100 )) && tick up >/dev/null || tick down >/dev/null; done
[[ "$(z)" == 100 ]] && pass "at 100%" || fail "zoom $(z)"
Q=""; for i in 1 2 3; do Q+="$(tick down) "; done; for i in 1 2 3 4 5; do Q+="$(tick up) "; done; Q+="$(tick down) $(tick down)"
[[ "$Q" == "75 50 25 50 75 100 200 300 200 100" ]] && pass "100%: $Q" || fail "100%: $Q"
draw_quit; draw_settle; rm -f "$F"
