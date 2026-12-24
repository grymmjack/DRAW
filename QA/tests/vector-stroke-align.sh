#!/bin/bash
# =============================================================================
# vector-stroke-align.sh - QA test: a stroke on, outside or inside its outline (VECT > STROKE,
#   the FILL AND STROKE panel's ALIGN)
#   1. the commands, undo; the panel shows and sets it; an open line stays on its outline
#   2. the pixels of an exported picture (smooth, and hard ones on pixel middles); an SVG saved and read again
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: stroke align ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="40" width="80" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="8"/>
<path d="M200 80L220 40L240 80" fill="none" stroke="#00ff00" stroke-width="4"/>
</svg>
S
al() { grep -m1 "^VECAL $1 " "$VX_DUMP" | cut -d' ' -f3-; } # wanted used ("" = on)
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k v; c 80 70; w "$(al 1) $(v ALIGN)" " ON" "on its outline"
vx_cmd "Vector: Stroke Outside"; vx_settle; w "$(al 1) $(v ALIGN)" "1 1 OUTSIDE" "OUTSIDE"; screenshot "vector-stroke-outside"
vx_cmd "Vector: Stroke Inside"; vx_settle; w "$(al 1) $(v ALIGN)" "2 2 INSIDE" "INSIDE"; screenshot "vector-stroke-inside"
undo; w "$(al 1)" "1 1" "Ctrl+Z"; undo; w "$(al 1)" "" "and on it again"
read -r _ _ TX TY TW TH <<< "$(grep -m1 '^LPPB TAB3 ' "$VX_DUMP")"; click $(( TX + TW / 2 )) $(( TY + TH / 2 )); wait_for 0.6 "STYLE"; vx_settle
read -r _ _ TX TY TW TH <<< "$(grep -m1 '^LPPB ALIGN ' "$VX_DUMP")"; hover $(( TX + TW / 2 )) $(( TY + TH / 2 )); wait_for 0.3 "over"; scroll_down $(( TX + TW / 2 )) $(( TY + TH / 2 )); wait_for 0.6 "wheel"; vx_settle
w "$(al 1) $(v ALIGN)" "1 1 OUTSIDE" "the panel's ALIGN"; screenshot "vector-stroke-align-panel"
c 210 60; vx_cmd "Vector: Stroke Inside"; vx_settle; w "$(al 2)" "2 0" "an open line: kept for when it is closed, drawn on it"
assert_no_crash

one() { echo '<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="64" height="48"><rect x="20" y="16" width="20" height="16" fill="none" stroke="#0000ff" stroke-width="4" '"$2"'/></svg>' > "$VX/$1.svg"; vx_run $1 "${VX_NEW[@]}" --vector-svg "$VX/$1.svg" --export "$VX/$1.png"; }
one on "" & P1=$!; one out 'draw:align="outside"' & P2=$!; one in 'draw:align="inside"' & P3=$!
wait $P1 $P2 $P3
w "$(vx_box "$VX/on.png" 0000FFFF)" "18 14 41 33" "on: 2 pixels each side"
w "$(vx_box "$VX/out.png" 0000FFFF) $(vx_px "$VX/out.png" 20,16)" "16 12 43 35 00000000" "outside: all 4 beyond the edge"
w "$(vx_box "$VX/in.png" 0000FFFF) $(vx_px "$VX/in.png" 24,20)" "20 16 39 31 00000000" "inside: all 4 within it"
# (hard pixels, the path on pixel middles as SNAP TO PIXELS puts it: 1 pixel on every side)
hard() { echo '<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="64" height="48"><rect x="20.5" y="16.5" width="20" height="14" fill="none" stroke="#0000ff" stroke-width="1" draw:align="'$2'"/></svg>' > "$VX/$1.svg"; vx_run $1 "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/$1.svg" --export "$VX/$1.png"; }
hard hout outside & P1=$!; hard hin inside & P2=$!; wait $P1 $P2
w "$(vx_box "$VX/hout.png" 0000FFFF) $(vx_count "$VX/hout.png" 0000FFFF)" "19 15 41 31 76" "hard pixels, outside: a ring 1 pixel wide"
w "$(vx_box "$VX/hin.png" 0000FFFF) $(vx_count "$VX/hin.png" 0000FFFF)" "20 16 40 30 68" "hard pixels, inside: a ring 1 pixel wide"
vx_done
