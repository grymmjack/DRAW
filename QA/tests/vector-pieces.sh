#!/bin/bash
# =============================================================================
# vector-pieces.sh - QA test: Direct Select + Alt+click takes one piece of a smart shape (a pill's
# segment, a pie's slice), Alt+Shift+click more or fewer (TOOLS/VECTOR-DIRECT VECD_pick_piece,
# VSH_split%). Rick, 2026-12-23: "draw out a pill smart shape, segment into 4, then be able to choose
# pill 3, pill 4, etc. while holding alt, and shift to add/remove, etc. like illustrator".
# Picking changes nothing; a color makes the shape a group of its pieces, one undo step back.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: a piece of a smart shape ==="
vx_cmd "New Vector Layer"; vx_settle; key ctrl+0; wait_for 0.6 "fit"; vx_settle
chip() { local a; read -r -a a <<< "$(grep -m1 '^PSTRIPG ' "$VX_DUMP")"
    if (( a[8] )); then CHX=$(( a[1] + a[3] / 2 )); CHY=$(( a[2] + $1 * a[4] + a[4] / 2 )); else CHX=$(( a[1] + $1 * a[3] + a[3] / 2 )); CHY=$(( a[2] + a[4] / 2 )); fi; }
bar() { local id x y cw; read -r _ id x y cw _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$id" ]] || { fail "no control $1 in the bar"; return; }
    click $(( x + cw / 2 )) $(( y + 7 )); wait_for 0.5 "bar $1"; vx_settle; }
ap() { vn_at $2 $3; with_mods "$1" click $AX $AY; wait_for 0.6 "$1 click"; vx_settle; }
picked() { grep '^VECO ' "$VX_DUMP" | awk '$6 == 1 {printf "%s%d-%d", (n++ ? " " : ""), $7, $9}'; }     # left - right of each selected object
fills() { grep '^VECO ' "$VX_DUMP" | grep -v ' group ' | awk '{printf "%s%s", (n++ ? " " : ""), $11}'; }
kinds() { grep '^VECO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $4}'; }
sm() { grep '^VSM ' "$VX_DUMP" | cut -d' ' -f3-; }

chip 4; right_click $CHX $CHY; wait_for 0.4 "BG"; park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 70
m 40 40 120 80; S0="$(sm)"; info "the pill: $S0, $(kinds), $(picked), $(fills)"
SEG=$(sed -n 's/.*SEGMENTS=\([0-9]*\).*/\1/p' <<< "$S0"); k a; W=$(( 80 / SEG ))
[[ "$SEG" == 4 ]] || { k Escape; c 80 60; read -r _ _ x y pw ph <<< "$(grep -m1 '^LPPB N_SEGMENTS ' "$VX_DUMP")"; [[ -n "$ph" ]] && for i in $(seq 40); do SEG=$(sed -n 's/^LPPV N_SEGMENTS=//p' "$VX_DUMP"); (( SEG == 4 )) && break
    (( SEG < 4 )) && scroll_up $(( x + pw / 2 )) $(( y + ph / 2 )) || scroll_down $(( x + pw / 2 )) $(( y + ph / 2 )); wait_for 0.3 "SEGMENTS"; vx_settle; done; }
S0="$(sm)"; w "$(sed -n 's/.*SEGMENTS=\([0-9]*\).*/\1/p' <<< "$S0")" 4 "a pill of four segments"; screenshot "vector-pieces-pill"
ap alt 90 60; w "$(picked)" "80-100" "Alt+click: the third segment"; screenshot "vector-pieces-one"
ap alt 70 60; w "$(picked)" "60-80" "Alt+click: the second in its place"
ap alt+shift 110 60; w "$(picked)" "60-80 100-120" "Alt+Shift+click: the last one with it"; screenshot "vector-pieces-two"
ap alt+shift 70 60; w "$(picked)" "100-120" "Alt+Shift+click: the second out again"
k Escape; w "$(kinds) $(sm)" "smart $S0" "Esc: the pill as it was"
ap alt 90 60; F0="$(fills)"; chip 2; right_click $CHX $CHY; wait_for 0.6 "BG chip"; park_mouse; vx_settle
read -r -a f <<< "$(fills)"; [[ ${#f[@]} == 4 && "${f[0]}" == "${f[1]}" && "${f[0]}" == "${f[3]}" && "${f[2]}" != "${f[0]}" ]] && pass "a color: on the third only (${f[*]})" || fail "the fills: ${f[*]} (before: $F0)"
w "$(kinds)" "group path path path path" "the pill is a group of its segments"; screenshot "vector-pieces-color"
undo; w "$(kinds) $(sm)" "smart $S0" "one Ctrl+Z: the pill"
c 80 60; w "$(picked)" "40-120" "a plain click: the whole pill"
ap alt 50 60; vn_at 50 60; m 50 60 50 90; [[ "$(picked)" == "40-60" && "$(kinds)" == group* ]] && pass "the first segment dragged away" || fail "dragged: $(picked), $(kinds)"; screenshot "vector-pieces-drag"
undo; w "$(kinds) $(sm)" "smart $S0" "one Ctrl+Z"
assert_no_crash
vx_done
