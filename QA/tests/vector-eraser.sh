#!/bin/bash
# =============================================================================
# vector-eraser.sh - QA test: the Eraser on a vector layer, VECT > PATH > OUTLINE STROKE (TOOLS/VECTOR-OUTLINE)
#   1. a stroke across a box: two objects, one undo step; a bite; all of an object
#   2. a line is cut with the eraser's whole width between; a thick line gets a bite as a shape
#   3. in a marquee selection only; Esc in the stroke; two layers with SCOPE = VECTOR
#   4. OUTLINE STROKE: a line, a box with a fill (a group), dashes
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DEFAULT_BRUSH_SIZE=6 DEFAULT_BRUSH_SHAPE=0 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: eraser, outline stroke ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="box" x="20" y="20" width="60" height="40" fill="#ff0000"/>
<path id="line" d="M100.5 40.5L180.5 40.5" fill="none" stroke="#ffffff" stroke-width="1" stroke-linecap="square"/>
<path id="fat" d="M100 80L180 80" fill="none" stroke="#00ff00" stroke-width="20"/>
<rect id="both" x="200" y="20" width="60" height="40" fill="#0000ff" stroke="#ffff00" stroke-width="4"/>
<path id="dash" d="M20 150L120 150" fill="none" stroke="#ffffff" stroke-width="10" stroke-dasharray="20 10"/>
</svg>
S
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
box() { vx_obj $1 | cut -d' ' -f5-8; }
px() { at $1 $2; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "px"; PX="$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)"; w "$PX" $3 "pixel $1,$2"; }
gone() { at $1 $2; hover $(( AX + 200 )) $AY; snap_region $AX $AY 1 1 "px"; PX="$(magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: | cut -c1-6)"; [[ "$PX" == "${PX:0:2}${PX:0:2}${PX:0:2}" && "$PX" != FFFFFF ]] && pass "pixel $1,$2 is clear" || fail "pixel $1,$2: $PX, wanted none"; }
kinds() { grep '^VECO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $4}'; }
HOLD=""
stroke() { local p n=0; for p in "$@"; do at ${p%,*} ${p#*,}; if (( n++ == 0 )); then mouse_down $AX $AY; else hover $AX $AY; fi; sleep 0.04; done; [[ -n "$HOLD" ]] || mouse_up; wait_for 0.6 "stroke"; [[ -n "$HOLD" ]] || vx_settle; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 5 ]] || { fail "the SVG's 5 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }
k e

info "--- 1. fills ---"
HOLD=1; stroke 50,10 50,30 50,50; gone 50 40; px 30 40 FF0000; w "$(vx_objs)" 5 "drawn: the pixels first"; HOLD=""; mouse_up; vx_settle
info "$(vx_obj 1) / $(vx_obj 2)"; undo; w "$(vx_objs) $(box 1)" "5 20 20 80 60" "undone"
stroke 50,10 50,40 50,70; w "$(vx_objs)" 6 "across the box: two objects"; said "ERASED FROM 1 OBJECT"; info "$(box 1) | $(box 2)"; gone 50 40; px 30 40 FF0000; px 70 40 FF0000; screenshot "vector-eraser-box"
undo; w "$(vx_objs)" 5 "one undo"; k ctrl+y; w "$(vx_objs)" 6 "redo"; undo
stroke 150,150 180,150; w "$(vx_objs)" 5 "nothing there: nothing done"

info "--- 2. lines ---"
stroke 140,30 140,40 140,50; w "$(vx_objs)" 6 "the thin line: two"; info "$(box 2) | $(box 3)"; px 110 40 FFFFFF; gone 140 40; undo
stroke 130,71 135,71 140,71; info "$(kinds) $(vx_obj 3)"; w "$(vx_objs)" 5 "the thick line: a bite"; w "$(vx_obj 3 | cut -d' ' -f9,10)" "FF00FF00 -" "it is a shape now"; gone 135 71; px 135 85 00FF00; screenshot "vector-eraser-bite"; undo

info "--- 3. limits ---"
k m; at 20 20; X1=$AX; Y1=$AY; at 49 39; drag $X1 $Y1 $AX $AY; vx_settle; k e
stroke 30,10 30,40 30,70; w "$(vx_objs)" 5 "only in the selection"; gone 30 30; px 30 50 FF0000; undo; k ctrl+d
HOLD=1; stroke 50,10 50,30 50,50; key Escape; wait_for 0.5 "Esc"; HOLD=""; mouse_up; vx_settle; w "$(vx_objs)" 5 "Esc: whole"; px 50 40 FF0000
k ctrl+d; vx_cmd "New Vector Layer"; vx_settle; k r; m 30 90 70 130; w "$(vx_objs)" 1 "a second vector layer with a box"
k e; stroke 50,10 50,60 50,128; L2=$(vx_objs); undo; vx_cmd "Selection Scope All Vector"; vx_settle; stroke 50,10 50,60 50,128; said "ERASED FROM 2 OBJECTS"; F="$(grep -m1 '^FLASH ' "$VX_DUMP")"; info "$L2 objects, alone; $F"
gone 50 40; k v; c 30 40; w "$(vx_objs)" 6 "with SCOPE = VECTOR the layer below too"; undo; k v; c 30 40; vx_cmd "Selection Scope This"; vx_settle; w "$(vx_objs)" 5 "one undo for both"

info "--- 4. outline stroke ---"
k v; c 140 80; vx_cmd "Outline Stroke (strokes"; vx_settle; said "OUTLINE STROKE: 1 OBJECT"; w "$(box 3)" "100 70 180 90" "a thick line: its box"; w "$(vx_obj 3 | cut -d' ' -f9,10)" "FF00FF00 -" "filled with the stroke's colour"; undo
k Escape; c 230 40; vx_cmd "Outline Stroke (strokes"; vx_settle; w "$(vx_objs) $(kinds)" "7 rect path path group rect path path" "a filled one: the fill, the stroke on it, grouped"; w "$(box 4)" "198 18 262 62" "the group's box"; k Escape; px 230 40 0000FF; px 200 40 FFFF00; undo
k Escape; c 30 150; vx_cmd "Outline Stroke (strokes"; vx_settle; w "$(box 5)" "20 145 120 155" "dashes"; k Escape; px 30 150 FFFFFF; gone 45 150; screenshot "vector-outline-dash"
k v; c 30 40; vx_cmd "Outline Stroke (strokes"; vx_settle; said "NO STROKE THERE"
assert_no_crash
vx_done
