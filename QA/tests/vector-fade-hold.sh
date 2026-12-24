#!/bin/bash
# =============================================================================
# vector-fade-hold.sh - QA test: BOTH / FILL / STROKE in Tool Options hold the Transparency tool
#   to one side (TOOLS/VECTOR-SIDE), pressed again lets go; BOTH fades the object as one and it
#   stays that way; a group too; REMOVE takes the held side's
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a fade of the fill's and the stroke's own ==="
cat > "$VX/f.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="12" draw:alpha-fill="L50 60 130 60 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF 0.5|1 #00FFFFFF 0.5" draw:alpha-stroke="L38 60 38 88 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF 0.5|1 #00FFFFFF 0.5"/>
<rect x="180" y="30" width="100" height="60" fill="#00ff00" stroke="#ff00ff" stroke-width="12"/>
<g><rect x="60" y="120" width="60" height="50" fill="#ffff00" stroke="#000000" stroke-width="8"/></g>
</svg>
S
v() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f2,4,6; }         # what kind n
side() { grep -m1 '^VGRF ' "$VX_DUMP" | cut -d' ' -f2; }         # 0 the object's, 1 the fill's, 2 the stroke's
at() { { vn_at $1 $2; hover $AX $AY; wait_for 0.3 "there"; hover $(( AX + 1 )) $AY; wait_for 0.3 "there"; } >&2; grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f3; } # what a press would change
chip() { local a; read -r -a a <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "${a[1]}" ]] || { fail "no control $1 on the bar"; return; }; click $(( a[2] + a[4] / 2 )) $(( a[3] + 7 )); wait_for 0.6 "chip"; vx_settle; }
SD=$(sed -n 's/^CONST SBC_SD_ON0 *= *\([0-9]*\).*/\1/p' "$DRAW_ROOT/GUI/SEL-BAR.BI")
DOC="$VX/doc.draw"; vx_run mk --new vga --vector-svg "$VX/f.svg" --export "$DOC"; w "$(vx_rc mk)" "0" "a document"
vx_relaunch "$DOC"; key alt+t; vx_settle

chip $SD; w "$(grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f2)" "3" "BOTH"; w "$(at 230 60)" "3" "the mark: both"
m 190 60 270 60; w "$(side)" "0" "the object as one"
chip $SD; w "$(grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f2)" "0" "BOTH again: let go"; w "$(at 230 75)" "3" "that object stays faded as one"
w "$(at 90 145)" "3" "a group too"
chip $(( SD + 2 )); w "$(at 90 60)" "2" "STROKE: the stroke wherever it is"; c 90 60; w "$(side)" "2" "its handles"
vx_cmd "Remove Transparency Gradient"; vx_settle; w "$(v)" "2 0" "REMOVE: the stroke's is gone"
chip $(( SD + 1 )); c 90 60; w "$(v) $(side)" "2 1 2 1" "FILL: the fill's is still there"; undo
chip $(( SD + 1 )); w "$(grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f2)" "0" "let go"

assert_no_crash
vx_done
