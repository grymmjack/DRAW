#!/usr/bin/env python3
"""ASSETS/FONTS/COMPUTERS/Teletext.ttf and Teletext Double.ttf: the letters and mosaics of DRAW's
teletext pages (native/teletext.h: DRAW's own dots, all seven national sets) as fonts for text layers.
A character is 12 x 20 pixels - crisp at size 20, 40, 60 ... - or, double height, 12 x 40 (size 40, 80 ...).
  uv run -q --with fonttools python DEV/teletext/font.py        (needs g++; run it after a glyph changed)
Mosaics: U+E000 + the six blocks as bits (1 top left, 2 top right, 4, 8, 16, 32), U+E040 + bits separated;
the joined ones at their Unicode places too (U+1FB00 ..., U+2588 / 258C / 2590), separated U+1CE51 ..."""
import os, subprocess, sys, tempfile
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W, H, U = 12, 20, 100                       # a cell in pixels; font units a pixel
AT = '#$@[\\]^_`{|}~'                       # the places a country fills its own way ("." = as it is)
NATIONAL = ['£.@←½→↑#―¼‖¾÷', '#$§ÄÖÜ^_°äöüß', '#¤ÉÄÖÅÜ_éäöåü', '£$é°ç→↑#ùàòèì', 'éïàëêùî#èâôûç', 'ç$¡áéíóú¿üñèà', '#ůčťžýířéáěúš']
SAME = {'’': "'", '‘': "'", '“': '"', '”': '"', '–': '-', '—': '-', '\u00a0': ' ', '−': '-'}

def dots():
    """(set, code) -> 20 rows of 12 bits, from the header itself"""
    with tempfile.TemporaryDirectory() as t:
        src = os.path.join(t, 'g.cpp')
        with open(src, 'w') as f:
            f.write('#include <cstdio>\n#include <cmath>\n#include "%s/native/teletext.h"\nint main(){for(int s=0;s<8;s++)for(int c=32;c<127;c++){printf("%%d %%d",s,c);'
                    'for(int y=0;y<ttx::CH;y++)printf(" %%d",ttx::glyph(s,c).row[y]);puts("");}}\n' % ROOT)
        exe = os.path.join(t, 'g'); subprocess.run(['g++', '-std=c++17', '-w', '-o', exe, src], check=True)
        out = {}
        for line in subprocess.run([exe], capture_output=True, text=True, check=True).stdout.splitlines():
            v = list(map(int, line.split())); out[v[0], v[1]] = v[2:]
        return out

def mosaic(bits, apart):
    rows = []
    for y in range(H):
        band = 0 if y < 6 else 1 if y < 14 else 2; first = (0, 6, 14)[band]; v = 0
        for x in range(W):
            if bits >> (band * 2 + x // 6) & 1 and not (apart and (x % 6 < 2 or y >= (6, 14, 20)[band] - 2)): v |= 1 << (W - 1 - x)
        rows.append(v)
    return rows

def outline(rows, tall):
    """the edge round the pixels: loops, so nothing overlaps (an outline can be stroked)"""
    on = lambda x, y: 0 <= x < W and 0 <= y < H and rows[y] >> (W - 1 - x) & 1
    edge = {}
    for y in range(H):
        for x in range(W):
            if not on(x, y): continue
            for a, b, nx, ny in (((x, y), (x + 1, y), x, y - 1), ((x + 1, y), (x + 1, y + 1), x + 1, y), ((x + 1, y + 1), (x, y + 1), x, y + 1), ((x, y + 1), (x, y), x - 1, y)):
                if not on(nx, ny): edge.setdefault(a, []).append(b)
    pen = TTGlyphPen(None)
    while edge:
        start = min(edge); at = start; way = None; loop = []
        while True:
            nxt = edge[at]
            if len(nxt) > 1 and way: nxt.sort(key=lambda q: (q[0] - at[0], q[1] - at[1]) != (-way[1], way[0]))  # two corners meet: each keeps its own loop
            to = nxt.pop(0)
            if not edge[at]: del edge[at]
            step = (to[0] - at[0], to[1] - at[1])
            if step != way: loop.append(at)
            way = step; at = to
            if at == start: break
        up = 2 if tall else 1
        loop = [(x * U, (BASE - y) * U * up) for x, y in loop]
        pen.moveTo(loop[0])
        for p in loop[1:]: pen.lineTo(p)
        pen.closePath()
    return pen.glyph()

BASE = 16                                   # the rows above the base line (letters sit on dot row 9 of 10)
def build(path, family, tall):
    g = dots(); shapes = {}; cmap = {}
    def add(name, rows, *cps):
        shapes.setdefault(name, rows)
        for c in cps: cmap.setdefault(c, name)
    add('.notdef', mosaic(63, True))
    for c in range(32, 127): add('c%02X' % c, g[7, c], c)
    for s, chars in enumerate(NATIONAL):
        for place, ch in zip(AT, chars):
            if ord(ch) not in cmap: add('u%04X' % ord(ch), g[s, ord(place)], ord(ch))
    for ch, like in SAME.items(): cmap.setdefault(ord(ch), cmap[ord(like)])
    legacy = 0x1FB00
    for b in range(64):
        cps = [0xE000 + b]
        if b in (0, 21, 42, 63): cps += [[], [0x258C], [0x2590], [0x2588]][(0, 21, 42, 63).index(b)]
        else: cps.append(legacy); legacy += 1
        add('m%02d' % b, mosaic(b, False), *cps)
        add('s%02d' % b, mosaic(b, True), 0xE040 + b, *([0x1CE50 + b] if b else []))
    up = 2 if tall else 1; em = H * U * up
    fb = FontBuilder(em, isTTF=True); order = list(shapes)
    fb.setupGlyphOrder(order); fb.setupCharacterMap(cmap)
    fb.setupGlyf({n: outline(shapes[n], tall) for n in order})
    glyf = fb.font['glyf']
    fb.setupHorizontalMetrics({n: (W * U, getattr(glyf[n], 'xMin', 0) or 0) for n in order})
    asc, desc = BASE * U * up, (H - BASE) * U * up
    fb.setupHorizontalHeader(ascent=asc, descent=-desc)
    fb.setupNameTable({'familyName': family, 'styleName': 'Regular', 'uniqueFontIdentifier': 'DRAW ' + family, 'fullName': family, 'psName': family.replace(' ', '') + '-Regular',
                       'version': 'Version 1.0', 'copyright': 'The letters of DRAW\'s teletext pages. MIT license, like DRAW.'})
    fb.setupOS2(sTypoAscender=asc, sTypoDescender=-desc, sTypoLineGap=0, usWinAscent=asc, usWinDescent=desc, sxHeight=10 * U * up, sCapHeight=14 * U * up, xAvgCharWidth=W * U)
    fb.setupPost(isFixedPitch=1, underlinePosition=-2 * U * up, underlineThickness=2 * U)
    fb.font['head'].created = fb.font['head'].modified = 0; fb.font.recalcTimestamp = False
    fb.save(path); print(path, os.path.getsize(path), 'bytes,', len(cmap), 'characters')

out = os.path.join(ROOT, 'ASSETS', 'FONTS', 'COMPUTERS')
build(os.path.join(out, 'Teletext.ttf'), 'Teletext', False)
build(os.path.join(out, 'Teletext Double.ttf'), 'Teletext Double', True)
