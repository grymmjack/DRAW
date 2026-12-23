#!/bin/bash
# =============================================================================
# vector-pdf.sh - QA test: PDF and EPS export (TOOLS/VECTOR-PDF, VSV_print%)
#   1. the PDF's insides: every xref offset, objects, page size, paths / shadings / opacity, /Thumb
#   2. rendered by poppler and Ghostscript: the same colours as DRAW's own PNG, place by place
#   3. the EPS: header, bounding box, preview, rendered by Ghostscript
#   4. pixel layers with blend modes as pictures; --export-set VECTOR=1 leaves them out; nothing
#      visible is an error
# (2 and 3's pictures are skipped where pdftoppm / gs are missing.)
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: PDF, EPS ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
cat > "$VX/a.svg" <<'E'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="320" height="200">
<defs>
<linearGradient id="a" gradientUnits="userSpaceOnUse" x1="10" y1="0" x2="60" y2="0"><stop offset="0" stop-color="#f00"/><stop offset="0.5" stop-color="#ff0" draw:mid="0.8"/><stop offset="1" stop-color="#00f"/></linearGradient>
<radialGradient id="b" gradientUnits="userSpaceOnUse" cx="100" cy="35" r="25" fx="92" fy="28"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#080"/></radialGradient>
<linearGradient id="c" gradientUnits="userSpaceOnUse" x1="140" y1="0" x2="160" y2="10" spreadMethod="reflect"><stop offset="0" stop-color="#f0f"/><stop offset="1" stop-color="#0ff"/></linearGradient>
<linearGradient id="e" gradientUnits="userSpaceOnUse" x1="260" y1="0" x2="310" y2="0"><stop offset="0" stop-color="#f00"/><stop offset="1" stop-color="#f00" stop-opacity="0"/></linearGradient>
<linearGradient id="k" draw:kind="conical" gradientUnits="userSpaceOnUse" x1="220" y1="35" x2="240" y2="35"><stop offset="0" stop-color="#f00"/><stop offset="0.4" stop-color="#ff0"/><stop offset="1" stop-color="#00f"/></linearGradient>
</defs>
<rect x="0" y="100" width="320" height="40" fill="#ccc"/>
<rect x="10" y="10" width="50" height="50" fill="url(#a)"/>
<ellipse cx="100" cy="35" rx="25" ry="25" fill="url(#b)" stroke="#000" stroke-width="2"/>
<rect x="135" y="10" width="50" height="50" fill="url(#c)"/>
<rect x="195" y="10" width="50" height="50" fill="url(#k)"/>
<rect x="260" y="10" width="50" height="50" fill="url(#e)"/>
<path d="M10 80 L60 80 L20 120 L35 65 L50 120 Z" fill="#a0f" fill-rule="evenodd"/>
<path d="M80 130 C80 60 130 60 130 130" fill="none" stroke="#063" stroke-width="8" stroke-linecap="round" stroke-dasharray="12 12"/>
<g opacity="0.5"><rect x="150" y="80" width="40" height="40" fill="#f00"/><rect x="170" y="95" width="40" height="40" fill="#00f"/></g>
<rect x="230" y="80" width="40" height="40" rx="10" fill="#0a0" stroke="#000" stroke-width="6" opacity="0.5"/>
<rect x="280" y="80" width="30" height="50" fill="#0000ff" fill-opacity="0.5" transform="rotate(20 295 105)"/>
<path d="M20 180 L40 150 L60 180" fill="none" stroke="#000" stroke-width="6" stroke-linejoin="round"/>
<rect x="100" y="150" width="100" height="40" fill="#00f" draw:alpha="L100 0 200 0 0 0 0 1 0 0 1 0 0|0 #00ffffff .5|1 #ffffffff .5"/>
</svg>
E
cat > "$VX/pdf.py" <<'P'
import sys, re, zlib, base64
b = open(sys.argv[1], "rb").read()
if b.startswith(b"%PDF-1.4"):
    at = int(re.search(rb"startxref\n(\d+)\n%%EOF\n$", b).group(1)); assert b[at:at + 5] == b"xref\n", "startxref"
    lines = b[at:].split(b"\n"); n = int(lines[1].split()[1]); bad = 0
    for i in range(1, n):
        o = int(lines[2 + i][:10]); bad += not b[o:].startswith(b"%d 0 obj\n" % i)
    lens = sum(b[m.end():][int(re.search(rb"/Length (\d+) >>$", m.group(0)[:-8]).group(1)):][:10] != b"\nendstream" for m in re.finditer(rb"<< [^\n]*(?:\n[^\n]*)*? >>\nstream\n", b) if b"/Length" in m.group(0))
    txt = b"".join(zlib.decompress(m.group(1)) for m in re.finditer(rb"stream\n(.*?)\nendstream", b, re.S))
    t = re.search(rb"/DRAWThumb true /Width (\d+) /Height (\d+)[^\n]*\nstream\n(.*?)\nendstream", b, re.S); tw, th = int(t.group(1)), int(t.group(2))
    print("bad", bad, "lens", lens, "thumb", tw, th, len(zlib.decompress(t.group(3))) - tw * th * 3, "curves", txt.count(b" c\n") > 4, "re", b" re\n" in txt, "types", *sorted(set(re.findall(rb"/ShadingType (\d)", b)), key=int))
else:
    h = b.split(b"%%EndComments")[0].decode(); m = re.search(rb"%%BeginDRAWPreview: (\d+) (\d+)\n(.*?)%%EndDRAWPreview", b, re.S)
    raw = zlib.decompress(base64.b64decode(re.sub(rb"[%\n]", b"", m.group(3)))); tw, th = int(m.group(1)), int(m.group(2))
    print(h.split("\n")[0], "|", re.search("%%BoundingBox.*", h).group(0), "| preview", tw, th, len(raw) - tw * th * 3, "| longest", max(map(len, b.split(b"\n"))) < 256, "| ends", b.endswith(b"%%EOF\n"))
P
cat > "$VX/near.py" <<'P'
# near.py DRAW.png OTHER.png x,y ...: the places where they differ by more than 14 (DRAW's over white)
import sys
sys.argv, a = ["", "colors", sys.argv[1]], sys.argv
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): exec(open(a[0].rsplit("/", 1)[0] + "/px.py").read())
p, q = png(a[1]), png(a[2]); out = []
for s in a[3:]:
    x, y = map(int, s.split(",")); r, g, b, al = p[y][x]; w = [round((c * al + 255 * (255 - al)) / 255) for c in (r, g, b)]; v = q[y][x][:3]
    if max(abs(i - j) for i, j in zip(w, v)) > 14: out.append(f"{s}:{w}/{list(v)}")
print("same" if not out else " ".join(out))
P
near() { python3 "$VX/near.py" "$@" 2>&1 | tail -1; }
# the edges are left out: renderers cover them differently
AT="5,105 15,20 30,20 45,20 55,20 92,28 100,45 115,35 140,20 155,40 180,50 235,30 220,50 205,30 235,45 230,20 265,30 285,30 305,30 25,84 35,90 35,74 80,125 105,74 90,95 155,90 180,105 180,130 200,130 230,100 250,90 250,110 295,95 295,120 40,151 30,166 110,170 150,170 190,170"
# 1
vx_run a "$VX/a.svg" --export "$VX/a.png" --export "$VX/a.pdf" --export "$VX/a.eps"
is "$(vx_rc a)" 0 "exported"
is "$(python3 "$VX/pdf.py" "$VX/a.pdf" 2>&1 | tail -1)" "bad 0 lens 0 thumb 128 80 0 curves True re True types b'2' b'3' b'4'" "the PDF's insides"
grep -aq "MediaBox \[0 0 320 200\]" "$VX/a.pdf" && pass "a page the canvas's size" || fail "another page size"
# 2
if command -v pdftoppm >/dev/null; then
    pdftoppm -r 72 -png "$VX/a.pdf" "$VX/p" 2>"$VX/p.err"; is "$(cat "$VX/p.err")" "" "poppler has nothing to say"
    is "$(near "$VX/a.png" "$VX"/p-1.png $AT)" same "poppler shows it as DRAW does"
else info "no pdftoppm: skipped"; fi
gsr() { gs -q -dBATCH -dNOPAUSE -dEPSCrop -sDEVICE=png16m -r72 -dGraphicsAlphaBits=4 -sOutputFile="$2" "$1" 2>&1 | head -3; }
if command -v gs >/dev/null; then
    is "$(gsr "$VX/a.pdf" "$VX/g.png")" "" "Ghostscript reads the PDF"
    is "$(near "$VX/a.png" "$VX/g.png" $AT)" same "Ghostscript shows it as DRAW does"
else info "no gs: skipped"; fi
# 3
is "$(python3 "$VX/pdf.py" "$VX/a.eps" 2>&1 | tail -1)" "%!PS-Adobe-3.0 EPSF-3.0 | %%BoundingBox: 0 0 320 200 | preview 128 80 0 | longest True | ends True" "the EPS's insides"
is "$(vx_said a)" "*transparency mixed with white*" "it says what EPS cannot do"
if command -v gs >/dev/null; then
    is "$(gsr "$VX/a.eps" "$VX/e.png")" "" "Ghostscript reads the EPS"
    is "$(near "$VX/a.png" "$VX/e.png" 5,105 15,20 30,20 45,20 55,20 92,28 100,45 140,20 155,40 180,50 235,30 220,50 205,30 235,45 230,20 265,30 285,30 305,30 25,84 35,90 35,74 105,74 155,90 250,90 40,151 110,170 150,170 190,170)" same "... as DRAW does, over white"
fi
# 4
python3 - "$DRAW_ROOT/QA/fixtures/make-export-layers.py" "$VX" <<'P'
import sys
t = open(sys.argv[1]).read(); v = sys.argv[2]; a, b = t.index("layers = ["), t.index("chunks = layers")
t = t[:a] + """layers = [layer('bg')] + [layer('b%d' % i, blend=i) for i in (1, 2, 3, 6, 7, 10)] + [layer('half', opacity=128)]
cels = [cel(0, 0, 0, W, H, (200, 120, 60, 255))] + [cel(1 + i, 4 + i * 10, 10, 8, 60, (90, 200, 120, 255)) for i in range(6)] + [cel(7, 0, 30, W, 8, (0, 0, 255, 255))]
""" + t[b:]
open(v + "/mk.py", "w").write(t.replace("os.path.join(here, 'export-layers.aseprite')", repr(v + "/m.aseprite")).replace("W, H = 32, 24", "W, H = 80, 80"))
P
python3 "$VX/mk.py" >/dev/null
echo '<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80"><circle cx="70" cy="60" r="8" fill="#0a0"/></svg>' > "$VX/b.svg"
vx_run m "$VX/m.aseprite" --vector-svg "$VX/b.svg" --export "$VX/m.png" --export "$VX/m.pdf" --export "$VX/m.eps"; is "$(vx_rc m)" 0 "a layered document exported"
is "$(grep -a -c "/BM /" "$VX/m.pdf")" 6 "a blend mode each"
is "$(vx_said m)" "*1 vector layer, 8 pictures*blend modes left out*" "it says what it wrote"
MT="1,1 8,15 18,15 28,15 38,15 48,15 58,15 8,34 18,34 28,34 38,34 48,34 58,34 75,34 70,60 8,60 75,75"
if command -v pdftoppm >/dev/null; then
    pdftoppm -r 72 -png "$VX/m.pdf" "$VX/mp"; is "$(near "$VX/m.png" "$VX/mp-1.png" $MT)" same "pictures, blend modes and opacity as in DRAW"
fi
if command -v gs >/dev/null; then
    is "$(gsr "$VX/m.eps" "$VX/me.png")" "" "Ghostscript reads the EPS with pictures"
    is "$(near "$VX/m.png" "$VX/me.png" 1,1 70,60 75,75 75,15)" same "its pictures"
    is "$(vx_px "$VX/me.png" 75,34)" "7F7FFF??" "a picture's opacity mixed with white"
fi
vx_run v "$VX/m.aseprite" --vector-svg "$VX/b.svg" --export-set VECTOR=1 --export "$VX/v.pdf"; is "$(vx_said v)" "*1 vector layer)" "VECTOR=1: only the shapes"
is "$(grep -a -c "/Subtype /Image" "$VX/v.pdf")" 0 "no picture in it"
vx_run n --new vga --export-set VECTOR=1 --export "$VX/n.pdf"; is "$(vx_rc n)" "[1-9]*" "nothing to export: an error"
is "$(vx_said n)" "*nothing visible to export*" "it says so"
vx_done
