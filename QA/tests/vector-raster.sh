#!/bin/bash
# =============================================================================
# vector-raster.sh - QA test: DRAW's own drawing of vector layers (TOOLS/VECTOR-RASTER,
# native/vector_geom.h; the geometry itself: DEV/vector/unit.cpp)
#   1. Pixel-Perfect: only the pure colours, a 1 px stroke has no corner pixels, a
#      translucent fill stays translucent, a stroke 3 wide is 3 pixels
#   2. a gradient that repeats, a conical one, a focus off the middle, group opacity:
#      anti-aliased and Pixel-Perfect
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: DRAW's own drawing ==="
is() { [[ "$2" == "$3" ]] && pass "$1: $2" || fail "$1: '$2', wanted '$3'"; }
S='<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="64" height="48">'
echo "$S<rect x=\"0\" y=\"0\" width=\"64\" height=\"48\" fill=\"#000000\"/><circle cx=\"16.5\" cy=\"16.5\" r=\"10\" fill=\"#00ff00\" stroke=\"#0000ff\"/>
<path d=\"M40.5 5.5L60.5 5.5L60.5 20.5\" fill=\"none\" stroke=\"#ff0000\" stroke-width=\"3\"/><path d=\"M4 36L60 40L30 46Z\" fill=\"#ffff00\"/></svg>" > "$VX/a.svg"
echo "$S<rect x=\"0\" y=\"0\" width=\"64\" height=\"48\" fill=\"#000000\"/><rect x=\"4\" y=\"4\" width=\"8\" height=\"8\" fill=\"#ffffff\" fill-opacity=\"0.5\"/>
<g opacity=\"0.5\"><rect x=\"20\" y=\"4\" width=\"16\" height=\"8\" fill=\"#ff0000\"/><rect x=\"20\" y=\"4\" width=\"8\" height=\"8\" fill=\"#00ff00\"/></g></svg>" > "$VX/b.svg"
echo "$S<defs><linearGradient id=\"r\" gradientUnits=\"userSpaceOnUse\" x1=\"0\" y1=\"0\" x2=\"16\" y2=\"0\" spreadMethod=\"repeat\"><stop offset=\"0\" stop-color=\"#000000\"/><stop offset=\"1\" stop-color=\"#ff0000\"/></linearGradient>
<linearGradient id=\"c\" gradientUnits=\"userSpaceOnUse\" x1=\"16\" y1=\"32\" x2=\"32\" y2=\"32\" draw:kind=\"conical\"><stop offset=\"0\" stop-color=\"#000000\"/><stop offset=\"1\" stop-color=\"#0000ff\"/></linearGradient>
<radialGradient id=\"f\" gradientUnits=\"userSpaceOnUse\" cx=\"48\" cy=\"32\" r=\"12\" fx=\"40\" fy=\"32\"><stop offset=\"0\" stop-color=\"#ffffff\"/><stop offset=\"1\" stop-color=\"#000000\"/></radialGradient></defs>
<rect x=\"0\" y=\"0\" width=\"64\" height=\"16\" fill=\"url(#r)\"/><rect x=\"0\" y=\"16\" width=\"32\" height=\"32\" fill=\"url(#c)\"/><rect x=\"32\" y=\"16\" width=\"32\" height=\"32\" fill=\"url(#f)\"/></svg>" > "$VX/g.svg"
P=()
for n in a b g; do for aa in TRUE FALSE; do
    vx_run $n$aa "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=$aa --vector-svg "$VX/$n.svg" --export "$VX/$n$aa.png" & P+=($!)
done; done
wait "${P[@]}"
is "every run ended well" "$(for n in a b g; do printf '%s%s' "$(vx_rc ${n}TRUE)" "$(vx_rc ${n}FALSE)"; done)" 000000
is "Pixel-Perfect: only the five colours" "$(vx_colors "$VX/aFALSE.png")" 5
(( $(vx_colors "$VX/aTRUE.png") > 12 )) && pass "anti-aliased: more ($(vx_colors "$VX/aTRUE.png"))" || fail "anti-aliased has $(vx_colors "$VX/aTRUE.png") colours"
is "the circle's box" "$(vx_box "$VX/aFALSE.png" 0000FFFF)" "6 6 26 26"
is "a corner of the 3 px stroke" "$(vx_box "$VX/aFALSE.png" FF0000FF)" "40 4 61 20"
CORNERS=$(python3 - "$VX/aFALSE.png" "$VX/px.py" <<'PY'
import sys
exec(open(sys.argv[2]).read().split("h8 =")[0]); img = png(sys.argv[1]); b = (0, 0, 255, 255)
print(sum(1 for y in range(30) for x in range(30) if sum(img[y + j][x + i] == b for i in (0, 1) for j in (0, 1)) > 2))
PY
)
is "the 1 px circle has no corner pixels" "$CORNERS" 0
for aa in TRUE FALSE; do
    is "aa $aa: half clear white on black; a half clear group shows its top colour only" "$(vx_px "$VX/b$aa.png" 8,8 22,8 32,8)" "808080FF 008000FF 800000FF"
    read -r A B C D <<< "$(vx_px "$VX/g$aa.png" 1,4 17,4 33,4 15,4)"
    [[ "$A" == "$B" && "$B" == "$C" && "$A" != "$D" ]] && pass "aa $aa: the gradient repeats ($A ... $D)" || fail "aa $aa repeat: $A $B $C $D"
    read -r A B C <<< "$(vx_px "$VX/g$aa.png" 28,33 2,32 28,30)"
    (( 0x${A:4:2} < 0x20 && 0x${B:4:2} > 0x70 && 0x${B:4:2} < 0x90 && 0x${C:4:2} > 0xE0 )) && pass "aa $aa: conical ($A $B $C)" || fail "aa $aa conical: $A $B $C"
    read -r A B <<< "$(vx_px "$VX/g$aa.png" 40,31 48,31)"
    (( 0x${A:0:2} > 0xE0 && 0x${B:0:2} < 0xA8 )) && pass "aa $aa: the focus is off the middle ($A $B)" || fail "aa $aa focus: $A $B"
done
# a gradient's dither (draw:dither = GJ_IMGADJ_DITHER_* + 1, how strong)
dg() { echo "$S<defs><linearGradient id=\"d\" gradientUnits=\"userSpaceOnUse\" x1=\"0\" y1=\"0\" x2=\"64\" y2=\"0\"$2><stop offset=\"0\" stop-color=\"#000000\"/><stop offset=\"1\" stop-color=\"#ffffff\"/></linearGradient></defs><rect x=\"0\" y=\"0\" width=\"64\" height=\"48\" fill=\"url(#d)\"/></svg>" > "$VX/$1.svg"
    vx_run $1 "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=$3 --vector-svg "$VX/$1.svg" --export "$VX/$1.png"; }
P=(); dg d1 ' draw:dither="1 1"' TRUE & P+=($!); dg d2 ' draw:dither="3 1"' FALSE & P+=($!); dg d3 ' draw:dither="1 .5"' TRUE & P+=($!); dg d4 '' TRUE & P+=($!); wait "${P[@]}"
is "a 2x2 dither: the stops' colours only, soft edges or hard" "$(vx_colors "$VX/d1.png") $(vx_colors "$VX/d2.png")" "2 2"
is "2x2, before the middle: two of four" "$(vx_px "$VX/d1.png" 28,20 29,20 28,21 29,21 | tr ' ' '\n' | sort | uniq -c | awk '{printf "%s ", $1}')" "2 2 "
(( $(vx_colors "$VX/d3.png") > 40 && $(vx_colors "$VX/d4.png") > 40 )) && [[ "$(vx_px "$VX/d3.png" 36,20 37,21)" != "$(vx_px "$VX/d4.png" 36,20 37,21)" ]] && pass "half strong: blended with the smooth one" || fail "half strong: $(vx_colors "$VX/d3.png") $(vx_colors "$VX/d4.png")"
rm -rf "$VX"
