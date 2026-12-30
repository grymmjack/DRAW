#!/bin/bash
# =============================================================================
# vector-convert.sh - QA test: vector layers to the other kinds, and the raster transforms
# on objects (TOOLS/VECTOR-CONVERT, TOOLS/VECTOR-ARROW)
#   1. RASTERIZE TO TEXTMODE LAYER: full cells, half blocks, half covered = a shade, clear
#      cells stay empty; one Ctrl+Z; again onto the grid of the TEXTMODE layer there is
#   2. FLIP, ROTATE 90, SCALE 2X, SHEAR, PERSPECTIVE on objects: exact numbers, still curves
#   3. RASTERIZE TO PIXEL LAYER: the picture stays, the brush paints on it; Ctrl+Z
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: converting, raster transforms ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect id="r1" x="16" y="16" width="32" height="32" fill="#aa0000"/>
<rect id="r2" x="64" y="24" width="32" height="8" fill="#00aa00"/>
<rect id="r3" x="112" y="16" width="32" height="32" fill="#0000aa" opacity="0.5"/>
<rect id="r4" x="164" y="16" width="4" height="32" fill="#aaaaaa"/>
<path id="c1" d="M200 100C220 60 260 60 280 100" fill="#aa5500"/>
</svg>
S
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --new-set TRUE_PIXEL_SHAPE=0 --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "vector-convert-fail"; }; }
cell() { local l; l=$(grep -m1 "^TMCR $2 " "$VX_DUMP"); l="${l#*|}"; echo "${l:$(( $1 * 4 )):4}"; }
hnd() { grep -m1 "^VECT $1 " "$VX_DUMP" | cut -d' ' -f3-; }
box() { vx_obj $1 | awk '{print $5, $6, $7, $8}'; }

# 1
vx_cmd "Rasterize to TEXTMODE"; vx_settle; screenshot "vector-convert-textmode"
A="$(cell 2 1) $(cell 5 2) $(cell 8 1) $(cell 14 1) $(cell 20 1) $(cell 1 1) $(cell 28 5)"
is "$A" "DB40 DB40 DC20 B?10 DE70 .... DB60" "red full, green a lower half, blue half covered, grey a right half, clear, brown"
k Escape; k ctrl+z; vx_settle; [[ -z "$(cell 2 1)" ]] && pass "one Ctrl+Z: no TEXTMODE layer" || fail "after Ctrl+Z: $(cell 2 1)"
[[ -n "$(vx_vec)" ]] || { vx_cmd "Select Layer Below"; vx_settle; }
is "$(vx_objs)" 5 "the vector layer keeps its objects"

# 2
key v; wait_for 0.4 "Move"; c 240 85; is "$(box 5)" "200 70 280 100" "the curve picked"
k greater; vx_settle; is "$(box 5)" "225 45 255 125" "ROTATE 90 CW"; undo; is "$(box 5)" "200 70 280 100" "back"
k ctrl+Home; k ctrl+End; is "$(box 5)" "200 70 360 130" "SCALE 2X across, then down"; undo; undo
key Home; wait_for 0.6 "flip"; vx_settle; is "$(box 5)" "200 70 280 100" "FLIP: its own box"; undo
at 0 0; A=$AX; at 1 0; Z=$(( AX - A ))   # (a canvas pixel on the screen)
c 32 32; vx_cmd "Transform Shear"; vx_settle; read -r HX HY <<< "$(hnd 0)"; drag $HX $HY $(( HX + 16 * Z )) $HY; wait_for 0.5 "corner"; key Return; wait_for 0.8 "commit"; vx_settle
is "$(box 1)" "16 16 6[34]* 48" "SHEAR: the top moved"; k a; c 45 32; is "$(nodes 1 | wc -w)" 4 "still four corners"; undo; key v; wait_for 0.4 "Move"
c 240 85; vx_cmd "Transform Perspective"; vx_settle; read -r HX HY <<< "$(hnd 0)"; drag $HX $HY $(( HX + 20 * Z )) $HY; wait_for 0.5 "corner"; screenshot "vector-convert-perspective"; key Return; wait_for 0.8 "commit"; vx_settle
B="$(box 5)"; k a; c 250 95; (( $(nodes 5 | wc -w) > 2 )) && pass "PERSPECTIVE: more nodes, so the curve bends ($(nodes 5 | wc -w); $B)" || fail "perspective: $(nodes 5) / $B"
undo; key v; wait_for 0.4 "Move"

# 3
k ctrl+d; snap_region 330 160 640 400 "vector"; P1=$SNAP_RESULT
vx_cmd "Rasterize Vector Layer"; vx_settle; [[ -z "$(vx_vec)" ]] && pass "a pixel layer now" || fail "still a vector layer"
snap_region 330 160 640 400 "pixels"; assert_regions_same "$P1" "$SNAP_RESULT" "the same picture"
undo; is "$(vx_objs)" 5 "Ctrl+Z: the objects again"

# onto the grid of the TEXTMODE layer there is (80 x 25; cells 8 or 9 wide)
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--textmode ansi --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key Escape; wait_for 0.5 "no text edit"; key ctrl+0; wait_for 0.6 "fit"; vx_settle; is "$(vx_objs)" 5 "the objects over a TEXTMODE page"
vx_cmd "Rasterize to TEXTMODE"; vx_settle; screenshot "vector-convert-page"
is "$(grep -m1 '^TMHG ' "$VX_DUMP" | cut -d' ' -f3,4)" "80 25" "its grid"; is "$(cell 3 1)" "DB40" "and the red cells"
assert_no_crash
vx_done
