#!/usr/bin/env python3
"""walk-look.py FILE [PNG [MS]] - what is in a .walk recording (native/walk_rec.h says how it is laid out).
Prints  LEN ms (-1: it was cut off)  FRAMES n  SIZE w h  HEAD line ...  IN ms KIND ...;
--has=RRGGBB: HAS RRGGBB n = in how many of its parts that color is; with PNG: the picture at MS (the last one without it). Standard library only."""
import struct, sys, zlib
has = [a[6:] for a in sys.argv if a.startswith("--has=")]; sys.argv = [a for a in sys.argv if not a.startswith("--has=")]
b = open(sys.argv[1], 'rb').read()
assert b[:8] == b'DRAWALK1', 'not a .walk file'
at = 8; tiles = {}; frames = []; length = -1; head = ''; inp = ''
def unpack(d, first, n):
    p = 0
    for i in range(n):
        k = d[p]; p += 1
        if k == 0: tiles[first + i] = d[p:p + 12288]; p += 12288; continue
        if k == 255: k += d[p]; p += 1
        col = [d[p + 3 * j:p + 3 * j + 3] for j in range(k)]; p += 3 * k
        if k == 1: tiles[first + i] = col[0] * 4096; continue
        tiles[first + i] = b''.join(col[v] for v in d[p:p + 4096]); p += 4096
while at + 5 <= len(b):
    kind, n = chr(b[at]), struct.unpack_from('<I', b, at + 1)[0]; d = b[at + 5:at + 5 + n]; at += 5 + n
    if len(d) < n: break
    if kind == 'H': head = d.decode()
    elif kind == 'I': inp += d.decode()
    elif kind == 'E': length = struct.unpack('<I', d)[0]
    elif kind == 'T': unpack(zlib.decompress(d[12:]), *struct.unpack_from('<2I', d))
    elif kind == 'F': frames.append((struct.unpack_from('<5I', d), struct.unpack_from('<%dI' % ((n - 20) // 4), d, 20)))
print('LEN', length); print('FRAMES', len(frames))
if frames: print('SIZE', frames[-1][0][1], frames[-1][0][2])
for c in has:
    v = bytes.fromhex(c)[::-1]; print('HAS', c, sum(any(t[i:i + 3] == v for i in range(0, 12288, 3)) for t in tiles.values() if v in t))
for l in head.splitlines(): print('HEAD', l)
for l in inp.splitlines(): print('IN', l)
if len(sys.argv) > 2:
    upto = int(sys.argv[3]) if len(sys.argv) > 3 else 1 << 31; now = {}; w = h = 0
    for (ms, fw, fh, whole, n), v in frames:
        if ms > upto: break
        if (fw, fh) != (w, h): now = {}; w, h = fw, fh
        for i in range(n): now[v[2 * i]] = v[2 * i + 1]
    tw = (w + 63) // 64; rows = []
    for y in range(h):
        r = b''.join(tiles[now[y // 64 * tw + x]][(y % 64) * 192:(y % 64) * 192 + 192] for x in range(tw))[:w * 3]
        a = bytearray(r); a[0::3], a[2::3] = r[2::3], r[0::3]; rows.append(b'\0' + bytes(a))
    def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    open(sys.argv[2], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>2I5B', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(b''.join(rows), 1)) + chunk(b'IEND', b''))
