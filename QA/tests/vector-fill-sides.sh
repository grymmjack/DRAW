#!/bin/bash
# =============================================================================
# vector-fill-sides.sh - QA test: the Fill tool colours the side under the pointer (TOOLS/VECTOR-SIDE):
#   a click on the stroke the stroke, inside the fill; BOTH does both in one step; a gradient bin
#   lands on the stroke
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the Fill tool: the fill, the stroke or both ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="12"/>
<rect x="180" y="30" width="100" height="60" fill="#00ff00" stroke="#ff00ff" stroke-width="12"/>
<g><rect x="60" y="120" width="60" height="50" fill="#ffff00" stroke="#000000" stroke-width="8"/></g>
</svg>
S
at() { { vn_at $1 $2; hover $AX $AY; wait_for 0.3 "there"; hover $(( AX + 1 )) $AY; wait_for 0.3 "there"; } >&2; grep -m1 '^VSD ' "$VX_DUMP" | cut -d' ' -f3; } # what a press would change
chip() { local a; read -r -a a <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "${a[1]}" ]] || { fail "no control $1 on the bar"; return; }; click $(( a[2] + a[4] / 2 )) $(( a[3] + 7 )); wait_for 0.6 "chip"; vx_settle; }
SD=$(sed -n 's/^CONST SBC_SD_ON0 *= *\([0-9]*\).*/\1/p' "$DRAW_ROOT/GUI/SEL-BAR.BI")
draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
o() { vx_obj 1; }
k f; w "$(at 90 60) $(at 40 60)" "1 2" "the Fill tool's marks"
A="$(o)"; c 40 60; [[ "$(o)" != "$A" && "$(o)" == *FFFF0000* ]] && pass "a click on the stroke: the fill stays" || fail "on the stroke: $A -> $(o)"
undo; w "$(o)" "$A" "Ctrl+Z"; c 90 60; [[ "$(o)" != "$A" && "$(o)" == *FF0000FF* ]] && pass "a click inside: the stroke stays" || fail "inside: $A -> $(o)"
undo; chip $SD; c 90 60; [[ "$(o)" != *FFFF0000* && "$(o)" != *FF0000FF* ]] && pass "BOTH: the two of them" || fail "BOTH: $(o)"
undo; w "$(o)" "$A" "in one step"
AU=$(sed -n 's/^CONST SBC_SD_AUTO *= *\([0-9]*\).*/\1/p' "$DRAW_ROOT/GUI/SEL-BAR.BI")
chip $(( SD + 1 )); w "$(at 40 60)" "1" "FILL lit: the fill even on the stroke"
chip $AU; w "$(at 40 60) $(at 90 60)" "2 1" "AUTO: the side under the pointer again"
at 40 60 >/dev/null; screenshot "vector-fill-sides-mark"
k F2; vx_settle; c 40 60; w "$(grep -m1 '^VFL ' "$VX_DUMP" | cut -d' ' -f4)" "1" "a gradient bin on the stroke"
assert_no_crash
vx_done
