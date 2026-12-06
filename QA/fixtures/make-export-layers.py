#!/usr/bin/env python3
"""Write QA/fixtures/export-layers.aseprite for QA/tests/export-layers.sh: 32x24, RGBA, one frame.

Layers, bottom first (Aseprite order; DRAW puts a group's header above its children):
  bg            full 32x24 dark blue
  Hero          group
    Body        red 6x8 at (4,10)
    Head        yellow 4x3 at (5,6), 50 % opacity  (as seen: alpha 128)
    FX          group (nested)
      Sparks    white 2x2 at (20,2)
  Layer 6       auto-named: green 2x2 at (28,20), Multiply (NAMED skips it; as seen: green x bg = 0,32,0)
  Hidden thing  hidden: magenta 3x3 at (12,12)     (VISIBLE skips it)
  Empty         no pixels                          (SKIP EMPTY skips it)
  Bob's hat?    cyan 1x1 at (0,0)                  (the ? becomes _ in its file name)
Re-run to regenerate.
"""
import struct, zlib, os
W, H = 32, 24
here = os.path.dirname(os.path.abspath(__file__))

def chunk(ctype, data): return struct.pack('<IH', 6 + len(data), ctype) + data
def layer(name, ltype=0, child=0, flags=3, blend=0, opacity=255):  # flags 1 = visible, 2 = editable; blend 1 = Multiply
    n = name.encode()
    return chunk(0x2004, struct.pack('<HHHHHHB3s', flags, ltype, child, 0, 0, blend, opacity, b'\0' * 3) + struct.pack('<H', len(n)) + n)
def cel(li, x, y, w, h, rgba):
    px = bytes(list(rgba) * (w * h))
    return chunk(0x2005, struct.pack('<HhhBHh5s', li, x, y, 255, 2, 0, b'\0' * 5) + struct.pack('<HH', w, h) + zlib.compress(px))

layers = [layer('bg'), layer('Hero', 1, 0), layer('Body', 0, 1), layer('Head', 0, 1, opacity=128), layer('FX', 1, 1),
          layer('Sparks', 0, 2), layer('Layer 6', blend=1), layer('Hidden thing', flags=2), layer('Empty'), layer("Bob's hat?")]
cels = [cel(0, 0, 0, W, H, (16, 32, 96, 255)), cel(2, 4, 10, 6, 8, (255, 0, 0, 255)), cel(3, 5, 6, 4, 3, (255, 255, 0, 255)),
        cel(5, 20, 2, 2, 2, (255, 255, 255, 255)), cel(6, 28, 20, 2, 2, (0, 255, 0, 255)), cel(7, 12, 12, 3, 3, (255, 0, 255, 255)),
        cel(9, 0, 0, 1, 1, (0, 255, 255, 255))]
chunks = layers + cels
body = b''.join(chunks)
fr = struct.pack('<IHHH2sI', 16 + len(body), 0xF1FA, len(chunks), 100, b'\0\0', len(chunks)) + body
hdr = struct.pack('<IHHHHHIHII', 128 + len(fr), 0xA5E0, 1, W, H, 32, 1, 100, 0, 0)
hdr += struct.pack('<B3sH', 0, b'\0' * 3, 0) + struct.pack('<BBhhHH', 1, 1, 0, 0, 0, 0)
hdr += b'\0' * (128 - len(hdr))
open(os.path.join(here, 'export-layers.aseprite'), 'wb').write(hdr + fr)
print("wrote export-layers.aseprite")
