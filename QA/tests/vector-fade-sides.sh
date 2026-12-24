#!/bin/bash
# =============================================================================
# vector-fade-sides.sh - QA test: the fill's and the stroke's own transparency
#   (TOOLS/VECTOR-SIDE, TOOLS/VECTOR-GRAD): the mark over the fill, the stroke, nothing; a drag
#   that starts on the fill fades only the fill, one on the stroke only the stroke; a click shows
#   the fade of the side it is on; the pixels; opened again
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a fade of the fill's and the stroke's own ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="12"/>
<rect x="180" y="30" width="100" height="60" fill="#00ff00" stroke="#ff00ff" stroke-width="12"/>
<g><rect x="60" y="120" width="60" height="50" fill="#ffff00" stroke="#000000" stroke-width="8"/></g>
</svg>
S
v() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f2,4,6; }         # what kind n
side() { grep -m1 '^VGRF ' "$VX_DUMP" | cut -d' ' -f2; }         # 0 the object's, 1 the fill's, 2 the stroke's
at() { { vn_at $1 $2; hover $AX $AY; wait_for 0.3 "there"; hover $(( AX + 1 )) $AY; wait_for 0.3 "there"; } >&2; grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f3; } # what a press would change
chip() { local a; read -r -a a <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "${a[1]}" ]] || { fail "no control $1 on the bar"; return; }; click $(( a[2] + a[4] / 2 )) $(( a[3] + 7 )); wait_for 0.6 "chip"; vx_settle; }
al() { python3 -c 'import sys; print(int(sys.argv[1][6:8], 16))' "$(vx_px "$1" $2)"; }  # a pixel's alpha
near() { (( $1 >= $2 - 12 && $1 <= $2 + 12 )) && pass "$3: $1" || fail "$3: $1, wanted about $2"; }
SD=$(sed -n 's/^CONST SBC_SD_ON0 *= *\([0-9]*\).*/\1/p' "$DRAW_ROOT/GUI/SEL-BAR.BI")
DOC="$VX/doc.draw"; vx_run mk --new vga --vector-svg "$VX/a.svg" --export "$DOC"; w "$(vx_rc mk)" "0" "a document"
vx_relaunch "$DOC"; key alt+t; vx_settle

w "$(at 90 60) $(at 40 60) $(at 160 60)" "1 2 0" "the pointer: the fill, the stroke, nothing"
vn_at 90 60; hover $AX $AY; wait_for 0.3 "mark"; screenshot "vector-fade-mark-fill"; vn_at 40 60; hover $AX $AY; wait_for 0.3 "mark"; screenshot "vector-fade-mark-stroke"
m 50 60 130 60; w "$(v) $(side)" "2 1 2 1" "a drag that starts on the fill: the fill's"
m 38 60 38 88; w "$(v) $(side)" "2 1 2 2" "one that starts on the stroke: the stroke's"
undo; w "$(side)" "1" "Ctrl+Z: the fill's again"; k ctrl+y; c 90 70; w "$(side)" "1" "a click inside: the fill's handles"
c 90 30; w "$(side)" "2" "a click on the stroke: the stroke's"
key ctrl+s; wait_real 1.5 "saved"; vx_settle; vx_run a "$DOC" --export "$VX/a.png"
near "$(al "$VX/a.png" 90,60)" 128 "the fill half clear in the middle"; near "$(al "$VX/a.png" 126,60)" 12 "and nearly clear at the end"
near "$(al "$VX/a.png" 142,40)" 255 "the stroke beside it is solid at the top"; near "$(al "$VX/a.png" 142,74)" 128 "and half clear half way down"

key ctrl+s; wait_real 1.5 "saved"; vx_relaunch "$DOC"; key alt+t; vx_settle; c 90 60; w "$(side)" "1" "opened again: the fill's"; c 40 60; w "$(side)" "2" "and the stroke's"
assert_no_crash
vx_done
