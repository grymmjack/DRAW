#!/usr/bin/env python3
"""ASSETS/FONTS/UNIFONT/unifont-pages.bin: the GNU Unifont glyphs a UNICODE TEXTMODE layer can use
(TOOLS/TEXTMODE-UNI). From the compiled fonts of a release (SIL OFL 1.1):
  python3 DEV/textmode/unifont-pages.py unifont-X.bdf.gz unifont_upper-X.otf
File: "DUF2", INTEGER pages, then per page LONG its codepoint / 256, 32 bytes coverage (bit n: glyph n
is there), 256 x 16 bytes 8 x 16 glyphs (left pixel = bit 7), 32 bytes wide (bit n: Unifont draws it
16 x 16), then the 32 bytes (a big-endian word a row) of each wide one. A wide glyph's 8 x 16 is
halved (2 x 2 -> 1) and centred: for where it has one cell only. Page order = the cell format (TM_code%): only ever ADD pages."""
import gzip, struct, sys, os, unicodedata
from PIL import Image, ImageDraw, ImageFont
PAGES = [0x00,0x01,0x02,0x03,0x04,0x05,0x1E,0x20,0x21,0x22,0x23,0x24,0x25,0x26,0x27,0x28,0x29,0x2A,0x2B,
         0x16,0x1FB,0x1CC,0x1CD,0x1CE,0x1F0,0x1F1,0x1F7,0x1F8,0xFF,0x2E,0x1D7]
assert len(PAGES) == 31
def half(rows16):  # 16 x 16 bits -> 8 x 8, centred in 8 x 16
    out = []
    for y in range(0, 16, 2):
        v = rows16[y] | rows16[y+1]; b = 0
        for x in range(8):
            if v >> (14 - 2*x) & 3: b |= 128 >> x
        out.append(b)
    return bytes([0]*4 + out + [0]*4)
G = {}; W = {}
want = set(PAGES)
cp = bbx = None; bm = None
for l in gzip.open(sys.argv[1], 'rt', encoding='latin1'):
    if l.startswith('ENCODING'): cp = int(l.split()[1])
    elif l.startswith('BBX'): bbx = list(map(int, l.split()[1:]))
    elif l.startswith('BITMAP'): bm = []
    elif l.startswith('ENDCHAR'):
        if cp >> 8 in want:
            w, h, ox, oy = bbx; rows = [0]*16; top = 14 - (oy + h)
            for i, r in enumerate(bm):
                y = top + i
                if 0 <= y < 16: rows[y] = (int(r, 16) << 16 >> (len(r)*4)) >> ox & 0xFFFF
            G[cp] = bytes(r >> 8 for r in rows) if w + ox <= 8 else half(rows)
            if w + ox > 8: W[cp] = struct.pack('>16H', *rows)
        bm = None
    elif bm is not None: bm.append(l.strip())
F = ImageFont.truetype(sys.argv[2], 16)
def render(c):
    im = Image.new('1', (32, 24)); ImageDraw.Draw(im).text((0, 0), chr(c), 1, F); return im
none = render(0x10FFFE).tobytes()
asc = F.getmetrics()[0]
for p in PAGES:
    if p < 0x100: continue
    for c in range(p << 8, (p << 8) + 256):
        im = render(c)
        if im.tobytes() == none or (im.getbbox() is None and c != 0x1FB00 - 1): continue
        px = im.load(); y0 = asc - 14; rows = []
        for y in range(16): rows.append(sum((1 << (15 - x)) for x in range(16) if px[x, y + y0]))
        G[c] = bytes(r >> 8 for r in rows) if F.getlength(chr(c)) <= 8 else half(rows)
        if F.getlength(chr(c)) > 8: W[c] = struct.pack('>16H', *rows)
o = b'DUF2' + struct.pack('<h', len(PAGES))
for p in PAGES:
    cov = bytearray(32); wide = bytearray(32); g = big = b''
    for i in range(256):
        b = G.get((p << 8) + i)
        if b and unicodedata.category(chr((p << 8) + i)) in ('Cn', 'Cc'): b = None  # (Unifont draws a hex box for a code nobody has)
        if b: cov[i >> 3] |= 1 << (i & 7)
        if b and (p << 8) + i in W:
            wide[i >> 3] |= 1 << (i & 7); big += W[(p << 8) + i]
        g += b or bytes(16)
    n = lambda b: sum(bin(x).count('1') for x in b)
    print('U+%04Xxx %3d glyphs, %3d wide' % (p, n(cov), n(wide)))
    o += struct.pack('<l', p) + bytes(cov) + g + bytes(wide) + big
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../ASSETS/FONTS/UNIFONT/unifont-pages.bin'), 'wb').write(o)
