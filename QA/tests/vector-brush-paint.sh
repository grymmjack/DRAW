#!/bin/bash
# =============================================================================
# vector-brush-paint.sh - QA test: BRUSH in FILL AND STROKE's PAINT lists (TOOLS/VECTOR-PAT's
#   mark, native/vector_geom.h's along)
#   1. command line: a brush along the line - hard pixels keep the brush's own colours, a smooth
#      layer mixes them; plain SVG and PDF get a picture of it
#   2. PAINT: BRUSH takes the custom brush, on the fill and on the stroke, each with its own scale
#   3. LAID ALONG, GAP, FACING; the stroke as wide as its brush; undo
#   4. a click on another brush in the Drawer swaps the tab's one, laid as it was; one undo step
#   5. saved and opened again it is the same
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DRAWER_MINI_PALETTE=0 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: a brush as paint ==="

# 1: a 4 x 2 brush, red over blue
PNG=$(python3 - <<'P'
import zlib, struct, base64
c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
raw = b"\0" + b"\xff\0\0\xff" * 4 + b"\0" + b"\0\0\xff\xff" * 4
print(base64.b64encode(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", 4, 2, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw)) + c(b"IEND", b"")).decode())
P
)
cat > "$VX/ring.svg" <<S
<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="64" height="48">
<defs><pattern id="t1" patternUnits="userSpaceOnUse" width="4" height="2" draw:brush="1 2 0"><image width="4" height="2" href="data:image/png;base64,$PNG"/></pattern></defs>
<ellipse cx="32" cy="24" rx="16" ry="16" fill="none" stroke="url(#t1)" stroke-width="3"/>
</svg>
S
vx_run hard "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/ring.svg" --export "$VX/hard.png"
vx_run soft "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=TRUE --vector-svg "$VX/ring.svg" --export "$VX/soft.png"
read -r _ T0 _ _ <<< "$(vx_box "$VX/hard.png" FF0000FF)"
w "$T0 $(vx_px "$VX/hard.png" 32,7 32,8)" "7 FF0000FF 0000FFFF" "at the top: level, red outside"
w "$(vx_px "$VX/hard.png" 32,40 32,39)" "FF0000FF 0000FFFF" "at the bottom: upside down, turned with the line"
H=$(vx_colors "$VX/hard.png"); S=$(vx_colors "$VX/soft.png")
w "$H" 3 "hard pixels: the brush's two colors"; (( S > 10 )) && pass "smooth: $S colors" || fail "smooth: $S colors"
vx_run plain "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/ring.svg" --export "$VX/plain.svg"
[[ $(grep -c "<image" "$VX/plain.svg" 2>/dev/null) == 1 ]] && ! grep -q "draw:" "$VX/plain.svg" && pass "plain SVG: a picture of it" || fail "plain SVG: $(vx_said plain) $(head -c 400 "$VX/plain.svg")"
vx_run back "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/plain.svg" --export "$VX/back.png"
cmp -s "$VX/hard.png" "$VX/back.png" && pass "and it looks the same" || w "$(vx_count "$VX/back.png" FF0000FF)" "$(vx_count "$VX/hard.png" FF0000FF)" "and it looks the same"
vx_run pdf "${VX_NEW[@]}" --vector-svg "$VX/ring.svg" --export "$VX/ring.pdf"
grep -aq "/Subtype /Image" "$VX/ring.pdf" && pass "PDF: a picture of it" || fail "PDF: $(vx_said pdf)"

# 2
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="20" y="40" width="80" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="2"/>
</svg>
S
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BW" ]] || { fail "no box for $1"; return 1; }; }
press() { box $1 || return; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "$1"; vx_settle; }
turn() { box $1 || return; local n; hover $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "over $1"; for (( n = 0; n < ${3:-1}; n++ )); do $2 $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; done; vx_settle; }
mark() { grep -m1 "^VECB 1 $1 " "$VX_DUMP" | cut -d' ' -f4-; }
pat() { grep -m1 "^VECP 1 $1 " "$VX_DUMP" | cut -d' ' -f4-; }   # w h alpha a b c d e f
hist() { grep -m1 '^HIST ' "$VX_DUMP" | awk '{print $2}'; }
row() { click $(( LP_X + LP_W / 2 )) $(( LP_Y + 26 + 20 * $1 )); wait_for 0.4 "layer row $1"; vx_settle; }
binxy() { # SLOT -> BX BY (it has to be in view)
    local cols row0 cx cy bw bh gx gy i=$(( $1 - 1 )) a; read -r -a a <<< "$(grep -m1 '^DRAWERL ' "$VX_DUMP")"
    cols=${a[1]}; cx=${a[7]}; cy=${a[8]}; bw=${a[9]}; bh=${a[10]}; gx=${a[11]}; gy=${a[12]}; row0=$(grep -m1 '^DRAWERR ' "$VX_DUMP" | awk '{print $2}')
    BX=$(( cx + i % cols * (bw + gx) + bw / 2 )); BY=$(( cy + (i / cols - row0) * (bh + gy) + bh / 2 )); }
grab() { vn_at $1 $2; local x=$AX y=$AY; vn_at $3 $4; k m; drag $x $y $AX $AY; wait_for 0.4 "marquee"; k ctrl+b; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
row 1; k F1; k b; m 197 97 207 100; m 207 100 197 103; m 237 97 243 103
grab 194 94 210 106; binxy 1; shift_click $BX $BY; wait_for 0.4 "stored"
k ctrl+b; grab 236 96 244 104; binxy 2; shift_click $BX $BY; wait_for 0.4 "stored"; vx_settle
read -r _ B1 B2 _ <<< "$(grep -m1 '^DRAWERB' "$VX_DUMP")"; B1=${B1#*:}; B2=${B2#*:}
[[ -n "$B2" && "$B1" != "$B2" ]] && pass "two brushes in the Drawer: $B1, $B2" || fail "the bins: '$B1' '$B2'"
binxy 1; click $BX $BY; wait_for 0.4 "the first"; row 0; k v; c 40 60; press TAB1; H0=$(hist)
turn F_KIND scroll_down 5; w "$(v F_KIND) $(mark 0)" "BRUSH B0" "PAINT: BRUSH on the fill, in tiles"
w "$(pat 0 | cut -d' ' -f1,2 | tr ' ' x)" "$B1" "the custom brush"
press TAB2; turn S_KIND scroll_down 5; w "$(v S_KIND) $(v S_LAID) $(mark 1)" "BRUSH TILE B0" "and on the stroke"
turn S_PSCALE scroll_up; w "$(pat 1 | cut -d' ' -f4) $(pat 0 | cut -d' ' -f4)" "2 1" "the stroke's twice as big, the fill's not"
screenshot "vector-brush-paint-tile"

# 3
turn S_LAID scroll_down; w "$(v S_LAID) $(v S_GAP) $(v S_FACE) $(mark 1)" "ALONG 0 FOLLOW B1 0 0" "LAID ALONG"
screenshot "vector-brush-paint-along"
turn S_GAP scroll_up 3; w "$(v S_GAP) $(mark 1)" "3 B1 3 0" "GAP 3"
turn S_FACE scroll_down; w "$(v S_FACE) $(mark 1)" "UPRIGHT B1 3 1" "FACING UPRIGHT"
screenshot "vector-brush-paint-upright"
press TAB3; screenshot "vector-brush-paint-style"; press TAB2

# 4
H1=$(hist); binxy 2; click $BX $BY; wait_for 0.6 "the second brush"; vx_settle
w "$(pat 1 | cut -d' ' -f1,2 | tr ' ' x) $(mark 1) $(pat 1 | cut -d' ' -f4)" "$B2 B1 3 1 2" "a click in the Drawer: the other brush, laid as it was"
w "$(pat 0 | cut -d' ' -f1,2 | tr ' ' x)" "$B1" "the fill keeps its own"; w "$(hist)" $(( H1 + 1 )) "one undo step"
undo; w "$(pat 1 | cut -d' ' -f1,2 | tr ' ' x)" "$B1" "Ctrl+Z: the first brush"
turn S_KIND scroll_up; w "$(v S_KIND) $(mark 1)" "PATTERN " "PAINT: PATTERN is the Drawer's pattern bin"; undo; w "$(v S_KIND)" BRUSH "undone"

# 5
Z="$VX/z.draw"
vx_run round "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/ring.svg" --export "$Z"
vx_run again "$Z" --export "$VX/again.png"; cmp -s "$VX/hard.png" "$VX/again.png" && pass "a .draw of it opens the same" || w "$(vx_count "$VX/again.png" FF0000FF)" "$(vx_count "$VX/hard.png" FF0000FF)" "a .draw of it opens the same"
assert_no_crash
vx_done
