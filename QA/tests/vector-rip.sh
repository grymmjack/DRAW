#!/bin/bash
# =============================================================================
# vector-rip.sh - QA test: RIPscrip in, out and previewed (TOOLS/VECTOR-RIP, native/rip_script.h)
#   1. a .rip opens as a RIP layer, 640 x 350, its commands as they are; --vector-svg: its shapes as objects, in the colours it asks for
#   2. --export x.rip: commands, lines of 80 at most, the palette, a gradient as pattern bands;
#      opened again it looks like the original, place by place
#   2b. a .rip's shapes: pattern fills go out as patterns, no gaps between a fill and its curves
#   3. a document bigger than 640 x 350 is made to fit; pixel layers are left out; none = an error
#   4. GUI: VECT > RIPSCRIP PREVIEW draws the layer as its export shows it, and back
#   5. the NEW IMAGE preset
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: RIPscrip ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }

info "--- 1. reading ---"
printf '%s\r\n' '!|*|w0000000010|Q000102030405140738393A3B3C3D3E3F' '!|S0104|B0A0A2S1E|c0E|S0102|o5K140\' 'U0K|c0F|L8C0AA41E' '!|c0C|=00000003|P038C2SA42S983W' '!|#|#|#' > "$VX/in.rip"
vx_run rl "$VX/in.rip" --export "$VX/rl.png" --export "$VX/rl.rip"
is "$(vx_rc rl)" 0 "a .rip opens"
for w in 'B0A0A2S1E' 'o5K140U0K' 'P038C2SA42S983W'; do tr -d '\\\r\n' < "$VX/rl.rip" | grep -q "|$w" && pass "its command $w as it was" || fail "no $w"; done
is "$(vx_px "$VX/rl.png" 50,30 2,2)" "AA0000FF 000000FF" "its picture"
vx_run open --new ripscrip --vector-svg "$VX/in.rip" --export "$VX/in.png" --export "$VX/in.svg"
is "$(vx_rc open)" 0 "a .rip as a vector layer"
is "$(python3 -c "import struct;print(*struct.unpack('>II',open('$(dk_native "$VX")/in.png','rb').read()[16:24]))")" "640 350" "its size"
is "$(vx_px "$VX/in.png" 50,30 2,2)" "AA0000FF 000000FF" "a bar in colour 4 on colour 0"
grep -q '<ellipse\|<circle' "$VX/in.svg" && pass "the oval is an ellipse" || fail "no ellipse: $(tail -c 600 "$VX/in.svg")"

info "--- 2. writing ---"
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="640" height="350">
<defs><linearGradient id="a" gradientUnits="userSpaceOnUse" x1="20" y1="0" x2="120" y2="0"><stop offset="0" stop-color="#f00"/><stop offset="1" stop-color="#00a"/></linearGradient></defs>
<rect width="640" height="350" fill="#0000aa"/>
<rect x="20" y="20" width="100" height="100" fill="url(#a)"/>
<rect x="140" y="20" width="100" height="100" fill="#aa0000" stroke="#ffff55"/>
<ellipse cx="310" cy="70" rx="50" ry="40" fill="#55ff55"/>
<ellipse cx="430" cy="70" rx="50" ry="38.75" fill="none" stroke="#ffffff" stroke-width="3"/>
<path d="M20 160 L120 160 L40 240 L70 130 L100 240 Z" fill="#ff55ff"/>
<path d="M140 160h80v80h-80z M160 180v40h40v-40z" fill="#aaaaaa" fill-rule="evenodd"/>
<path d="M250 160 L350 160 L350 240 Z" fill="#ff5555"/>
<path d="M380 240 C380 120 480 120 480 240" fill="none" stroke="#55ffff"/>
<path d="M500 160 L600 240" fill="none" stroke="#ffffff" stroke-width="16"/>
<rect x="20" y="260" width="80" height="60" fill="#ff0000" opacity="0.5"/>
<path d="M140 260 L240 260 L240 320 Z" fill="none" stroke="#ffffff" stroke-dasharray="4 4"/>
<rect x="300" y="260" width="100" height="60" fill="#ff5500"/>
</svg>
S
vx_run out "$VX/a.svg" --export "$VX/a.rip" --export "$VX/a.png"; is "$(vx_rc out)" 0 "--export x.rip"
is "$(vx_said out)" "*a.png*" "and a picture after it"
is "$(LC_ALL=C awk '{ sub(/\r$/, ""); if (length($0) > m) m = length($0) } END { print (m <= 80) ? "ok" : m }' "$VX/a.rip")" ok "no line over 80 characters"
R="$(tr -d '\r' < "$VX/a.rip" | sed ':a;/\\$/{N;s/\\\n//;ba}' | tr -d '\n')"
is "$R" '!|\*|1K|w0000000010|Q01*' "starts clean, blue is colour 0"
is "$R" '*|#|#|#' "ends with |#|#|#"
for w in 'B:B3W0K6N3B' 'R:R3W0K6O3C' 'C:C' 'o:o8M' 'Z:Z' 'p:p03' 'pattern:s'; do [[ "$R" == *"|${w#*:}"* ]] && pass "${w%%:*} in it" || fail "no ${w#*:}"; done
is "$R" '*|=041*' "the dashes as a line pattern"
vx_run back --new ripscrip --option VECTOR_ANTIALIAS=TRUE --vector-svg "$VX/a.rip" --export "$VX/b.png"
cat > "$VX/near.py" <<'P'
import sys, runpy
def load(p):
    sys.argv = ["", "colors", p]; return runpy.run_path(sys.argv0)["img"]
sys.argv0 = sys.argv[1]; a, b, tol, at = sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5:]
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): a, b = load(a), load(b)
bad = []
for q in at:
    x, y = map(int, q.split(","))
    if max(abs(i - j) for i, j in zip(a[y][x], b[y][x])) > tol: bad.append(q + ":" + "%02X%02X%02X" % a[y][x][:3] + "/" + "%02X%02X%02X" % b[y][x][:3])
print(*bad or ["same"])
P
near() { python3 "$VX/near.py" "$VX/px.py" "$@" 2>&1 | tail -1; }
is "$(near "$VX/a.png" "$VX/b.png" 1 5,5 190,70 310,70 430,70 380,71 70,200 30,162 180,200 150,200 330,170 260,230 550,200 600,170 390,290 280,200)" same "opened again: flat colours"
is "$(near "$VX/a.png" "$VX/b.png" 45 22,60 40,60 60,60 80,60 100,60 117,60 60,290)" same "a gradient and see-through paint, near"
is "$(vx_px "$VX/b.png" 350,290)" "FF5500FF" "a colour that is none of the usual 16 gets a place in the palette"
[[ "$(vx_px "$VX/b.png" 300,260 399,319 299,259 400,320)" == "FF5500FF FF5500FF 0000AAFF 0000AAFF" ]] && pass "a box to the pixel" || fail "box $(vx_px "$VX/b.png" 300,260 399,319 299,259 400,320)"

info "--- 2b. a .rip's shapes out again; fills and the curves round them ---"
printf '%s\r\n' '!|*|S010B|B0000HR3K|s4Q004Q004Q004Q0005|B00508080' '!|#|#|#' > "$VX/o.rip"
convert -size 640x350 xc:none "PNG32:$VX/none.png"
vx_run again "$VX/none.png" --vector-svg "$VX/o.rip" --export "$VX/o3.rip"
tr -d '\r\n' < "$VX/o3.rip" | grep -q '|s[0-9A-Z]*05|' && pass "a pattern fill goes out as a pattern" || fail "no pattern: $(head -c 300 "$VX/o3.rip")"
# an egg of four curves on blue, filled up to them with their own colour: no blue between
printf '%s\r\n' '!|*|S0101|B0000HR9P|c08|Z2S462S2N411E5K1E1E|Z5K1E731E8C2N8C461E' '!|Z8C468C5P736Y5K6Y1E|Z5K6Y416Y2S5P2S461E|S0108|F5K4608' '!|#|#|#' > "$VX/g.rip"
vx_run gap --new ripscrip --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/g.rip" --export "$VX/g.png"
is "$(vx_rc gap)" 0 "curves and a flood fill"
is "$(magick "$VX/g.png" -alpha off -fill white +opaque '#0000AA' -fill black -opaque '#0000AA' -define connected-components:verbose=true -connected-components 4 null: 2>/dev/null | grep -c 'gray(0)\|srgb(0,0,0)')" 1 "no holes along the curves"

info "--- 3. fitting, other layers ---"
printf '<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="700"><rect x="1000" y="600" width="200" height="60" fill="#a00"/></svg>' > "$VX/big.svg"
vx_run big "$VX/big.svg" --export "$VX/big.rip"
is "$(vx_said big)" "*made to fit, 50%*" "a big one is made smaller"
grep -q '|BDW' "$VX/big.rip" && pass "its box moved along" || fail "$(cat "$VX/big.rip")"
vx_run none "${VX_NEW[@]}" --export "$VX/none.rip"
is "$(vx_said none)" "*no visible vector layer*" "nothing to write is an error"

info "--- 4. the preview ---"
printf '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><rect x="4" y="4" width="40" height="30" fill="#c86432"/></svg>' > "$VX/p.svg"
DRAW_EXTRA_ARGS="$VX/p.svg"; draw_launch 15; wait_for 1.0 "DRAW up"; vx_settle
snap_region 200 60 400 300 "plain"; A=$SNAP_RESULT
vx_cmd "ripscrip preview"; vx_settle; snap_region 200 60 400 300 "preview"; B=$SNAP_RESULT
assert_regions_differ "$A" "$B" "the preview shows the colour an export has"
vx_cmd "ripscrip preview"; vx_settle; snap_region 200 60 400 300 "plain again"; C=$SNAP_RESULT
assert_regions_same "$A" "$C" "off: as before"

info "--- 5. the preset ---"
vx_run preset --new ripscrip --export "$VX/new.png"
is "$(python3 -c "import struct;print(*struct.unpack('>II',open('$(dk_native "$VX")/new.png','rb').read()[16:24]))" 2>&1 | tail -1)" "640 350" "--new ripscrip"
