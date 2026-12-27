#!/bin/bash
# =============================================================================
# vector-stroke-wheel.sh - QA test: Ctrl+Shift+wheel over a vector object's stroke (Rick 2026-12-27:
#   "when we are over a stroke and use shift+ctrl+wheel i'd like to adjust the stroke width from none to
#   whatever size") (VECS_wheel%, TOOLS/VECTOR-STYLE)
#   wider, thinner, to none and back with its colour; one undo step a run; from none in FG; several
#   selected; inside or beside an object nothing; the AUTO mark follows
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== Ctrl+Shift+wheel: the stroke's width ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="4"/>
<rect x="180" y="30" width="100" height="60" fill="#00ff00"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
ticks() { local i; for i in $(seq 1 $4); do $3 $1 $2; done; }
wheel() { vn_at $1 $2; hover $AX $AY; wait_for 0.3 "there"; with_mods ctrl+shift ticks $AX $AY $3 $4; wait_real 1.0 "the run is over"; vx_settle; }
o1() { vx_obj 1; }; o2() { vx_obj 2; }
wd() { vx_obj $1 | awk '{print $NF}'; }
key f; A="$(o1)"; B="$(o2)"; info "1: $A"; info "2: $B"; w "$(wd 1)" "4" "4 wide"
wheel 40 60 scroll_up 1; w "$(wd 1)" "5" "up over the stroke: 5"; w "$(o2)" "$B" "the other one stays"
undo; w "$(o1)" "$A" "Ctrl+Z"
vn_at 40 60; hover $AX $AY; wait_for 0.3 "there"
three() { scroll_down $1 $2; scroll_down $1 $2; scroll_down $1 $2; scroll_down $1 $2; scroll_down $1 $2; }
with_mods ctrl+shift three $AX $AY; wait_real 1.0 "the run is over"; vx_settle; N="$(o1)"; [[ "$N" != "$A" && "$N" != *" 4" ]] && pass "five down: none ($N)" || fail "five down: $N"; screenshot "stroke-wheel-none"
undo; w "$(o1)" "$A" "one undo step for the five"
updown() { local i; for i in 1 2 3 4 5; do scroll_down $1 $2; done; scroll_up $1 $2; scroll_up $1 $2; }
with_mods ctrl+shift updown $AX $AY; wait_real 1.0 "the run is over"; vx_settle; w "$(wd 1)" "2" "to none and two up: 2"; [[ "$(o1)" == *FF0000FF* ]] && pass "blue again" || fail "its colour: $(o1)"
undo; wheel 90 60 scroll_up 2; w "$(o1)" "$A" "inside: nothing"
wheel 180 60 scroll_up 3; w "$(wd 2)" "3" "an outline without a stroke: 3"; [[ "$(o2)" != "$B" ]] && pass "in FG: $(o2)" || fail "no stroke: $(o2)"; screenshot "stroke-wheel-new"
undo; key v; vx_settle; key ctrl+a; vx_settle; wheel 40 60 scroll_up 2; w "$(wd 1) $(wd 2)" "6 2" "both selected: both wider"
assert_no_crash
vx_done
