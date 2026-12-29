#!/usr/bin/env python3
"""Puts frames, a soundtrack, form values and keyframes into a .draw with a code layer.
Used by balldrop-demo.sh:  balldrop-demo.py IN.draw OUT.draw   (prints nothing)
           balldrop-demo.py --shrink FILE.draw   its picture packed again
           balldrop-demo.py --args        the form values as NAME=value, for BALLDROP --wav
The show: 30 seconds, CLOCK -5 to 25, at 8 frames a second: a sheet holds 240 frames of this
size, and the last volley (to 19.5), HAPPY NEW YEAR again and the end of the tune must fit."""
import struct, sys, zlib
FPS, SECS, FROM, W, H, COLS = 8, 30, -5, 320, 200, 12
N = FPS * SECS
# what is not the form's default (the whole show squeezed into half a minute)
VALUES = dict(CLOCK=str(FROM), FINAL='5', DROPLEN='5', PRELEN='5', SHOWLEN='4.5', FINALE='2.5', RATE='2.5', MSGFOR='2.2',
              DRONELEN='10', ROUTINE='OUTLINE LOGO GALAXY LOGO', WORDSEVERY='0', MUSICAT='.5', TEMPO='160', LIGHTS='SPIRAL',
              WAVFROM=str(FROM), WAVLEN=str(SECS))
LINEAR, IN, OUT, INOUT, HOLD = 0, 1, 2, 3, 4
f = lambda clock: round((clock - FROM) * FPS)          # the clock -> frame - 1
# lane: name, step, kind (0 number, 1 checkbox, 2 choice), min, max, choices (one a line), keys (frame - 1, value, ease)
LANES = [
    ('CLOCK', .05, 0, -60, 120, '', [(0, FROM, LINEAR), (N - 1, FROM + (N - 1) / FPS, LINEAR)]),
    ('BALLSIZE', 1, 0, 4, 60, '', [(f(-.3), 16, OUT), (f(.3), 26, INOUT), (f(1.6), 16, LINEAR)]),
    ('GLOW', 5, 0, 0, 200, '', [(0, 20, IN), (f(0), 180, OUT), (f(3), 60, LINEAR)]),
    ('LIGHTS', 1, 2, 0, 0, 'RAINBOW\nSPIRAL\nRINGS\nSPARKLE\nPULSE\nWHITE\nOFF', [(0, 1, HOLD), (f(0), 0, HOLD), (f(6), 3, HOLD)]),
    ('WIND', 5, 0, -100, 100, '', [(f(1.5), 0, INOUT), (f(3.5), 55, INOUT), (f(5.5), 0, LINEAR)]),
]
SOUND = 'BALLDROP-DEMO.ogg'
if sys.argv[1:] == ['--args']:
    print('\n'.join(f'{k}={v}' for k, v in VALUES.items())); sys.exit()

def lp(b): return struct.pack('<i', len(b)) + b
def chunks(d):
    p = 8
    while p < len(d):
        n, = struct.unpack('>I', d[p:p + 4]); yield d[p + 4:p + 8], d[p + 8:p + 8 + n]; p += 12 + n
def rd(s, p): n, = struct.unpack('<i', s[p:p + 4]); return s[p + 4:p + 4 + n], p + 4 + n

anim = struct.pack('<10h', 7, W, H, 0, 0, N, 1, FPS, 0, 0) + struct.pack('<4h', 0, 0, 0, 0)
snd = struct.pack('<h', len(SOUND)) + SOUND.encode()
anim += snd + struct.pack('<i', 0) + struct.pack('<h', 1) + struct.pack('<hiii', 1, 0, 0, 0) + snd
if sys.argv[1] == '--shrink':  # the picture in the file packed again, without loss: half the size
    import subprocess
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'png_pipe', '-i', sys.argv[2], '-f', 'rawvideo', '-pix_fmt', 'rgba', '-'], capture_output=True, check=True).stdout
    w = struct.unpack('>I', open(sys.argv[2], 'rb').read(20)[16:])[0] * 4
    idat = zlib.compress(b''.join(b'\0' + raw[i:i + w] for i in range(0, len(raw), w)), 9)
    d = open(sys.argv[2], 'rb').read(); out = d[:8]; done = False
    for t, b in chunks(d):
        if t == b'IHDR': assert b[8:13] == bytes([8, 6, 0, 0, 0]), b
        if t == b'IDAT':
            if done: continue
            b = idat; done = True
        out += struct.pack('>I', len(b)) + t + b + struct.pack('>I', zlib.crc32(t + b))
    open(sys.argv[2], 'wb').write(out); sys.exit()
d = open(sys.argv[1], 'rb').read(); out = d[:8]
for t, b in chunks(d):
    if t == b'drAn': continue
    if t == b'drCd':
        s = zlib.decompress(b[4:]); ver, n = struct.unpack('<2h', s[:4]); assert n == 1 and ver >= 2, (ver, n)
        ident = s[4:8]; p = 20; parts = []
        for _ in range(5): x, p = rd(s, p); parts.append(x)
        src = open(sys.argv[3], 'rb').read()
        import hashlib
        parts = [hashlib.md5(src).hexdigest().encode(), b'BALLDROP.draw.bas', b'BALLDROP.draw.bas', src, b'']
        vals, _ = rd(s, p + 4)
        v = dict(l.split('=', 1) for l in open(sys.argv[4]).read().split('\n') if '=' in l and l[0] != '#'); v.update(VALUES)
        vals = '\n'.join(f'{k}={x}' for k, x in v.items()).encode()
        ln = b''.join(lp(a.encode()) + struct.pack('<fhff', st, kd, lo, hi) + lp(b''.join(struct.pack('<hfh', *k) for k in ks)) + lp(op.encode()) for a, st, kd, lo, hi, op, ks in LANES)
        s = struct.pack('<2h', 4, 1) + s[4:20] + b''.join(map(lp, parts)) + ident + lp(vals) + ident + lp(ln) + ident + struct.pack('<h', 0)
        b = struct.pack('<i', len(s)) + zlib.compress(s, 9)
    if t == b'IEND': out += struct.pack('>I', len(anim)) + b'drAn' + anim + struct.pack('>I', zlib.crc32(b'drAn' + anim))
    out += struct.pack('>I', len(b)) + t + b + struct.pack('>I', zlib.crc32(t + b))
open(sys.argv[2], 'wb').write(out)
