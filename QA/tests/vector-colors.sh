#!/bin/bash
# =============================================================================
# vector-colors.sh - QA test: colours on a vector layer (TOOLS/VECTOR-STYLE)
#   1. Fill tool: click = the BG colour as fill (BG none: says so), right-click = FG,
#      Shift+click = the stroke = FG
#   2. the Picker takes the object's stroke and fill
#   3. a selected object: X swaps its stroke and fill; the status bar's none chip takes the
#      stroke / fill away; a palette chip sets it; one undo step each
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: colours ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="20.5" y="40.5" width="40" height="20" fill="none" stroke="#ff0000"/>
<rect x="100" y="40" width="40" height="20" fill="#00ff00" stroke="#0000ff"/>
<rect x="180" y="40" width="40" height="20" fill="#ffff00"/>
</svg>
S
at() { read -r AX AY <<< "$(vx_xy $1 $2)"; }
paint() { vx_obj $1 | awk '{print $9, $10}'; }
wp() { local h; h=$(paint $1); [[ "$h" == "$2" ]] && pass "$3: $h" || { fail "$3: object $1 is '$h', wanted '$2'"; screenshot "vector-colors-fail"; }; }
undo() { park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 3 ]] || { fail "the SVG's 3 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
wp 1 "- FFFF0000" "as read"
key f; wait_for 0.4 "Fill"
at 40 50; click $AX $AY; wait_for 0.6 "fill"; vx_settle; wp 1 "- FFFF0000" "BG none, a click: nothing to fill with"
right_click $AX $AY; wait_for 0.6 "fill"; vx_settle; wp 1 "FFFFFFFF FFFF0000" "right-click inside it: fill = FG"
undo; wp 1 "- FFFF0000" "Ctrl+Z"
at 120 50; shift_click $AX $AY; wait_for 0.6 "stroke"; vx_settle; wp 2 "FF00FF00 FFFFFFFF" "Shift+click: stroke = FG"
undo; wp 2 "FF00FF00 FF0000FF" "Ctrl+Z"
key i; wait_for 0.4 "Picker"; click $AX $AY; wait_for 0.6 "picked"; key f; wait_for 0.4 "Fill"; vx_settle
at 200 50; click $AX $AY; wait_for 0.6 "fill"; vx_settle; wp 3 "FF00FF00 -" "the Picker took the fill into BG: a click fills with it"
shift_click $AX $AY; wait_for 0.6 "stroke"; vx_settle; wp 3 "FF00FF00 FF0000FF" "... and the stroke into FG"
key v; wait_for 0.4 "Move"; at 120 50; click $AX $AY; wait_for 0.6 "select"; vx_settle
key x; wait_for 0.6 "swap"; vx_settle; wp 2 "FF0000FF FF00FF00" "X: stroke and fill swapped"
wp 1 "- FFFF0000" "only the selected one"
undo; wp 2 "FF00FF00 FF0000FF" "one Ctrl+Z"; key b; wait_for 0.4 "a tool with the chips in the status bar"
SB=($(grep -m1 '^STCHIP ' "$VX_DUMP"))
if [[ -n "${SB[1]}" ]]; then
    click $(( SB[1] + 5 )) $(( SB[2] + 5 )); wait_for 0.6 "none"; vx_settle; wp 2 "FF00FF00 -" "the none chip, click: no stroke"
    right_click $(( SB[1] + 5 )) $(( SB[2] + 5 )); wait_for 0.6 "none"; vx_settle; wp 2 "- -" "right-click: no fill"
    undo; undo; wp 2 "FF00FF00 FF0000FF" "two Ctrl+Z"
else fail "no STCHIP in the dump"; fi
screenshot "vector-colors"
assert_no_crash
vx_done
