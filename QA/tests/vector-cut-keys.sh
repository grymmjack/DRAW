#!/bin/bash
# =============================================================================
# vector-cut-keys.sh - QA test: cuts with the keys, OBJECT mode, SELECTION SCOPE (TOOLS/VECTOR-CUT)
#   4. nudge, Delete, Cut, Copy; whole objects inside stay as they are; a group; a line
#   5. OBJECT mode picks; 6. scope: all vector layers, pixel layers too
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

k m
info "--- 4. keys ---"
k ctrl+d; sel 60,20 99,59; k Delete; w "$(vx_objs) $(box 1)" "$N0 30 30 90 90" "Delete: a bite out of the disc"; undo
k ctrl+d; sel 60,20 99,59; k ctrl+c; w "$(vx_objs)" "$((N0 + 1))" "Copy: cut apart"; k ctrl+d; k ctrl+v; w "$(vx_objs)" "$((N0 + 2))" "Paste: the quarter"; undo; undo; undo; w "$(vx_objs)" "$N0" "undone"
k ctrl+d; sel 60,20 99,59; k ctrl+x; w "$(vx_objs) $(box 1)" "$N0 30 30 90 90" "Cut"; undo; w "$(vx_objs) $(vx_obj 1 | cut -d" " -f2)" "$N0 ellipse" "one step back: whole"; k ctrl+d; k ctrl+v; w "$(vx_objs)" "$((N0 + 1))" "Paste after Cut"; undo
k ctrl+d; sel 60,20 99,59; k ctrl+Right; w "$(vx_objs) | $(box 2)" "$((N0 + 1)) | 61 30 91 60" "Ctrl+arrow: cut and moved by 1"; undo
k ctrl+d; sel 190,10 249,69; sel 220,40 230,50; w "$(vx_objs) $(kinds)" "$N0 $K0" "a whole object inside: moved as it is"; w "$(box 2)" "210 30 250 70" "its box"; undo
k ctrl+d; sel 215,90 249,109; sel 230,100 230,110; w "$(vx_objs)" "$((N0 + 1))" "a line: cut, the rest one object"; undo
k ctrl+d; sel 190,120 235,170; sel 210,140 210,150; w "$(vx_objs) $(kinds)" "$((N0 + 1)) ellipse rect path group rect group rect" "a group: parted in two groups"; undo
k ctrl+d; sel 60,20 99,59; k v; sel 70,40 90,30; w "$(vx_objs) | $(box 2)" "$((N0 + 1)) | 80 20 110 50" "the arrow tool cuts too"; undo
k ctrl+d; k m; sel 60,20 99,59; HOLD=1; stroke 1 70,40 80,40 90,40; w "$(vmc | cut -d' ' -f2)" 2 "in the drag"; key Escape; wait_for 0.5 "Esc"; HOLD=""; mouse_up; vx_settle; w "$(vx_objs) $(box 1)" "$N0 $B0" "Esc: nothing cut"

info "--- 5. object mode ---"
k ctrl+d; vx_cmd "Vector: Drawing Mode Object"; vx_settle; info "$(grep -m1 '^FLASH' "$VX_DUMP")"
k m; sel 190,10 249,69; w "$(picked)" "2" "a marquee picks the box"; w "$(vmc | cut -d' ' -f3)" 0 "no selection left"
sel 220,40 230,50; w "$(box 2)" "210 30 250 70" "dragged with the marquee tool"; undo; k ctrl+d

info "--- 6. scope ---"
vx_cmd "Vector: Drawing Mode Merge"; vx_settle
vx_cmd "New Vector Layer"; vx_settle; info "$(grep '^VEC' "$VX_DUMP" | head -3)"
k r; m 110 60 150 90; w "$(vx_objs)" 1 "a second vector layer with a box"
vx_cmd "Selection Scope All Vector"; vx_settle; k m; sel 65,55 129,74; sel 70,65 70,75; w "$(vx_objs)" 2 "a cut through both layers: the box in two"; screenshot "vector-cut-layers"
undo; w "$(vx_objs)" 1 "one undo here"; info "$(grep '^LAYER' "$VX_DUMP" | head -4)"

info "--- 7. vector + pixel ---"
px() { at $1 $2; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "px"; w "$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)" $3 "pixel $1,$2"; }
magick -size 320x200 xc:none -fill '#00FFFF' -draw 'rectangle 40,120 119,159' "$VX/p.png"
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="$VX/p.png --vector-svg $VX/a.svg --option VECTOR_SCOPE=ALL"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle; w "$(vx_objs)" "$N0" "the objects over the picture"
k m; sel 60,50 100,139; px 80 130 00FFFF; sel 80,70 100,70; k Escape; px 110 145 00FFFF; w "$(vx_objs)" "$((N0 + 1))" "the disc cut"; at 65 130; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "hole"; x="$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)"; [[ -n "$x" && "$x" != 00FFFF ]] && pass "a hole in the pixels: $x" || fail "no hole in the pixels: $x"; screenshot "vector-cut-pixels"
undo; px 65 130 00FFFF; w "$(vx_objs)" "$N0" "one undo for both"
assert_no_crash
vx_done
