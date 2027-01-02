#!/usr/bin/env python3
"""The Atari ST's system fonts as DRAW's: python3 DEV/fonts/atari-st.py FOLDER
FOLDER has 6x6/system.fnt, 8x8/system.fnt and 8x16/system.fnt (GEM fonts, gathered by Josh Renaud).
Writes ASSETS/FONTS/ATARI/ATARI-ST-<size>PT.psf: the three, and each doubled (IGS's 16, 18 and 20 points).

The characters are in the ST's order, but for four pairs that trade places, so that text in DRAW's codes
(CP437) finds them: see PAIRS, native/igs_script.h st_at() and native/atari_text.h st_in()."""
import pathlib, struct, sys
OUT = pathlib.Path(__file__).resolve().parents[2] / "ASSETS/FONTS/ATARI"
PAIRS = ((20, 188), (21, 221), (197, 187), (236, 223))  # pilcrow, section, dagger, infinity

def read(f):
    """a GEM font's 256 characters, each a list of rows (a number, the left dot its highest bit)"""
    b = f.read_bytes(); w = struct.unpack(">H", b[52:54])[0]; data = struct.unpack(">I", b[76:80])[0]; fw, h = struct.unpack(">HH", b[80:84])
    assert struct.unpack(">HH", b[36:40]) == (0, 255) and fw * 8 == w * 256, f
    line = [int.from_bytes(b[data + r * fw:data + (r + 1) * fw], "big") for r in range(h)]
    return w, h, [[l >> (255 - c) * w & (1 << w) - 1 for l in line] for c in range(256)]

def write(points, w, h, g, twice=False):
    if twice:
        wide = lambda v: sum(3 << 2 * i for i in range(w) if v >> i & 1)
        g = [[wide(v) for v in c for _ in (0, 1)] for c in g]; w *= 2; h *= 2
    n = (w + 7) // 8
    p = struct.pack("<8I", 0x864AB572, 0, 32, 0, 256, n * h, h, w) + b"".join((v << n * 8 - w).to_bytes(n, "big") for c in g for v in c)
    (OUT / f"ATARI-ST-{points:02}PT.psf").write_bytes(p); print(points, w, h, len(p))

for points, name in ((8, "6x6"), (9, "8x8"), (10, "8x16")):
    w, h, g = read(pathlib.Path(sys.argv[1]) / name / "system.fnt")
    for a, b in PAIRS: g[a], g[b] = g[b], g[a]
    write(points, w, h, g); write({8: 16, 9: 18, 10: 20}[points], w, h, g, True)
