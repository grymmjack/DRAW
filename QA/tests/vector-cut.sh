#!/bin/bash
# =============================================================================
# vector-cut.sh - QA test: marquees and lassos on a vector layer (TOOLS/VECTOR-CUT)
#   1. MERGE: a marquee over a quarter of a disc, a drag inside it: the quarter comes away, one
#      undo step; selecting alone changes nothing; the pieces can be dragged again
#   2. stroked / bare cut edges, the right button turns it round; a right click opens the menu
#   3. an ellipse, lasso and polygon selection cut with their own curves / corners; add + subtract
#   (keys, OBJECT mode, scope: vector-cut-keys.sh)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: marquees and lassos cut ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<ellipse id="disc" cx="60" cy="60" rx="30" ry="30" fill="#ff0000" stroke="#ffffff" stroke-width="2"/>
<rect id="box" x="200" y="20" width="40" height="40" fill="#00ff00"/>
<path id="line" d="M200 100 L300 100" fill="none" stroke="#ffffff" stroke-width="2"/>
<g id="pair"><rect x="200" y="130" width="30" height="30" fill="#0000ff"/><rect x="240" y="130" width="30" height="30" fill="#ffff00"/></g>
</svg>
S
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
vmc() { grep -m1 '^VMC ' "$VX_DUMP"; }                                      # mode active curves path
box() { vx_obj $1 | cut -d' ' -f5-8; }
picked() { grep '^VECO ' "$VX_DUMP" | awk '$6 == 1 {printf "%s%s", (n++ ? " " : ""), $2}'; }
kinds() { grep '^VECO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $4}'; }
stroke() { local b=$1 p n=0; shift; for p in "$@"; do at ${p%,*} ${p#*,}
    if (( n++ == 0 )); then mouse_down $AX $AY $b; else hover $AX $AY; fi; sleep 0.04; done; [[ -n "$HOLD" ]] || mouse_up $b; wait_for 0.6 "stroke"; [[ -n "$HOLD" ]] || vx_settle; }
sel() { local x=$(( (${1%,*} + ${2%,*}) / 2 )) y=$(( (${1#*,} + ${2#*,}) / 2 )); stroke ${3:-1} "$1" "$x,$y" "$2" "$2"; }   # drag x,y x,y [button]
HOLD=""
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
N0=$(vx_objs); K0="$(kinds)"; B0="$(box 1)"; info "objects: $N0 ($K0), disc $B0"; vx_obj 1 >&2

info "--- 1. merge ---"
k m; sel 60,20 99,59; w "$(vmc)" "VMC 0 1 0 M60 20L100 20L100 60L60 60Z" "a marquee: a selection"; w "$(vx_objs)" "$N0" "nothing cut yet"
sel 70,40 90,30; w "$(vx_objs)" "$((N0 + 1))" "dragged inside: one more object"; said "CUT OUT"
w "$(box 1)" "30 30 90 90" "three quarters stay"; w "$(box 2)" "80 20 110 50" "the quarter moved by 20, -10"; w "$(vmc | cut -d" " -f1-4)" "VMC 0 0 0" "the selection is gone"; screenshot "vector-cut-quarter"
sel 90,40 90,50; w "$(box 2)" "80 30 110 60" "dragged again, still with the marquee"; undo
undo; w "$(vx_objs) $(box 1)" "$N0 $B0" "one undo: whole again"; w "$(vmc | cut -d" " -f1-3)" "VMC 0 1" "the selection is back"
k ctrl+y; w "$(vx_objs)" "$((N0 + 1))" "redo"; undo
sel 70,40 90,30; undo; k ctrl+d; w "$(vmc | cut -d" " -f1-3)" "VMC 0 0" "Ctrl+D: no selection"

info "--- 2. cut edges ---"
sel 60,20 99,59; sel 70,40 90,30 3; said "BARE"; w "$(vx_objs)" "$((N0 + 5))" "right-drag: a fill and a line, grouped, twice"; screenshot "vector-cut-bare"; undo
at 75 45; right_click $AX $AY; wait_for 0.6 "menu"; hover $(( AX - 3 )) $(( AY - 3 )); wait_for 0.3 "dump"; w "$(grep -c '^POPUP' "$VX_DUMP")" 1 "a right click: the menu"; key Escape; wait_for 0.4 "menu shut"; vx_settle; w "$(vx_objs)" "$N0" "nothing cut"

info "--- 3. other shapes ---"
k ctrl+d; vx_cmd "Ellipse Select"; sel 205,25 235,55; w "$(vmc | awk '{print $4}')" 4 "an ellipse: four curves"
sel 220,40 220,80; w "$(vx_objs)" "$((N0 + 1))" "a disc out of the box"; w "$(box 2) | $(box 3)" "200 20 240 60 | 205 65 236 96" "the box with a hole, the disc below"; screenshot "vector-cut-ellipse"; undo
k ctrl+d; vx_cmd "Freehand Select"; stroke 1 60,20 100,20 100,40 100,60 80,60 60,60 60,40 60,20; w "$(vmc | awk '{print $3}')" 1 "a lasso"
sel 75,45 85,45; w "$(vx_objs)" "$((N0 + 1))" "cut by it"; undo
k ctrl+d; vx_cmd "Polygon Select"; c 60 20; c 110 60; c 60 60; at 60 20; right_click $AX $AY; wait_for 0.6 "closed"; vx_settle; info "$(vmc)"
w "$(vmc | awk '{print $3}')" 1 "a polygon"; sel 68,45 68,40; w "$(vx_objs)" "$((N0 + 1))" "cut by its corners"; undo
k ctrl+d; k m; sel 60,20 99,59; HOLD=1; at 40 40; raw_key down shift; sleep 0.2; HOLD=""; stroke 1 20,60 40,80 59,99; raw_key up shift; vx_settle; info "$(vmc)"
sel 75,45 85,45; w "$(vx_objs)" "$((N0 + 1))" "two areas added: one cut (the disc in two)"; w "$(box 2)" "40 30 100 90" "both quarters moved"; undo; k ctrl+d

assert_no_crash
vx_done
