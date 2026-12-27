#!/usr/bin/env python3
"""Test charts with known colors for trying effects, palettes, dithers and conversions.
   python3 DEV/samples/color-charts.py      -> SAMPLES/COLOR-TEST/CHARTS/*.png   (no libraries)"""
import colorsys, math, pathlib, struct, zlib
OUT = pathlib.Path(__file__).resolve().parents[2] / "SAMPLES/COLOR-TEST/CHARTS"
ROWS = {"0": "75557", "1": "26227", "2": "71747", "3": "71717", "4": "55711", "5": "74717", "6": "74757",
        "7": "71122", "8": "75757", "9": "75717", "A": "25755", "B": "65656", "C": "74447", "D": "65556",
        "E": "74647", "F": "74644", "%": "51245", "#": "57575"}

class Pic:
    def __init__(s, w, h, bg=(0, 0, 0, 255)): s.w, s.h = w, h; s.p = bytearray(bytes(rgba(bg)) * (w * h))
    def put(s, x, y, c): i = (y * s.w + x) * 4; s.p[i:i + 4] = bytes(rgba(c))
    def box(s, x, y, w, h, c):
        row = bytes(rgba(c)) * w
        for j in range(y, y + h): i = (j * s.w + x) * 4; s.p[i:i + 4 * w] = row
    def text(s, x, y, t, c, z=1):
        for ch in t:
            for j, r in enumerate(ROWS.get(ch, "00000")):
                for b in range(3):
                    if int(r) >> (2 - b) & 1: s.box(x + b * z, y + j * z, z, z, c)
            x += 4 * z
    def save(s, name):
        raw = b"".join(b"\0" + bytes(s.p[y * s.w * 4:(y + 1) * s.w * 4]) for y in range(s.h))
        def ch(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
        (OUT / name).write_bytes(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">2I5B", s.w, s.h, 8, 6, 0, 0, 0)) + ch(b"IDAT", zlib.compress(raw, 9)) + ch(b"IEND", b""))
        print(name, s.w, "x", s.h)

def rgba(c): return tuple(max(0, min(255, int(round(v)))) for v in c) + ((255,) if len(c) == 3 else ())
def ink(c): return (0, 0, 0) if .3 * c[0] + .59 * c[1] + .11 * c[2] > 127 else (255, 255, 255)
def hls(h, l, s): return tuple(v * 255 for v in colorsys.hls_to_rgb(h, l, s))
def hexs(c): return "%02X%02X%02X" % rgba(c)[:3]

def gray_steps():                       # every gray once, its value in it
    p = Pic(512, 512)
    for i in range(256): x, y = i % 16 * 32, i // 16 * 32; p.box(x, y, 32, 32, (i,) * 3); p.text(x + 6, y + 11, str(i), ink((i,) * 3), 2 if i < 100 else 1)
    p.save("GRAY-256.png")
def gamma():                            # lines of 0 and 255 beside solid grays: which one looks the same tells the gamma
    p = Pic(640, 400)
    for i in range(640): p.box(i, 0, 1, 100, (i * 255 / 639,) * 3)
    for i in range(16): v = i * 17; p.box(i * 40, 100, 40, 100, (v,) * 3); p.text(i * 40 + 8, 145, str(v), ink((v,) * 3), 2)
    for y in range(200, 400): p.box(0, y, 640, 1, (255 * (y % 2),) * 3)
    for i, v in enumerate((64, 96, 128, 160, 188, 208, 224)): p.box(30 + i * 85, 240, 60, 120, (v,) * 3); p.text(42 + i * 85, 295, str(v), ink((v,) * 3), 3)
    p.save("GAMMA.png")
def rgb_cube():                         # 9 levels a channel: 729 colors, a square of red x green for each blue
    p = Pic(666, 666, (40, 40, 40))
    for b in range(9):
        for g in range(9):
            for r in range(9): p.box(b % 3 * 222 + 3 + r * 24, b // 3 * 222 + 3 + g * 24, 24, 24, (r * 255 / 8, g * 255 / 8, b * 255 / 8))
    p.save("RGB-729.png")
def hues():
    p = Pic(720, 360)
    for y in range(360):
        for x in range(720): p.put(x, y, hls(x / 720, 1 - y / 359, 1))
    p.save("HUE-LIGHTNESS.png")
    p = Pic(720, 360)
    for y in range(360):
        for x in range(720): p.put(x, y, tuple(v * 255 for v in colorsys.hsv_to_rgb(x / 720, 1 - y / 359, 1)))
    p.save("HUE-SATURATION.png")
def swatches():                         # 24 hues x 9 tints and shades, their hex values in them
    p = Pic(24 * 36, 9 * 36)
    for h in range(24):
        for l in range(9):
            c = hls(h / 24, (9 - l) / 10, .85); t = hexs(c); x, y = h * 36, l * 36
            p.box(x, y, 36, 36, c); p.text(x + 7, y + 10, t[:3], ink(c), 2); p.text(x + 7, y + 22, t[3:], ink(c), 2)
    p.save("SWATCHES-216.png")
def bars():                             # full, 75 %, half and quarter strength bars, then every channel alone
    p = Pic(640, 480); C = [(1, 1, 1), (1, 1, 0), (0, 1, 1), (0, 1, 0), (1, 0, 1), (1, 0, 0), (0, 0, 1), (0, 0, 0)]
    for j, v in enumerate((255, 191, 128, 64)):
        for i, c in enumerate(C): p.box(i * 80, j * 60, 80, 60, tuple(k * v for k in c)); p.text(i * 80 + 30, j * 60 + 25, str(v), ink(tuple(k * v for k in c)), 2)
    for j, c in enumerate(C[:7]):
        for x in range(640): p.box(x, 240 + j * 34, 1, 34, tuple(k * x * 255 / 639 for k in c))
    p.save("COLOR-BARS.png")
def soft():                             # slow blends: bands show at once when colors are cut down
    p = Pic(640, 480); q = [(230, 60, 40), (250, 200, 60), (30, 90, 170), (120, 40, 140)]
    for y in range(480):
        for x in range(640):
            u, v = x / 639, y / 479
            p.put(x, y, tuple((q[0][k] * (1 - u) + q[1][k] * u) * (1 - v) + (q[2][k] * (1 - u) + q[3][k] * u) * v for k in range(3)))
    p.save("SOFT-BLEND.png")
def skin():                             # light to deep, each from shade to highlight
    p = Pic(640, 400); T = [(255, 224, 206), (241, 194, 167), (224, 172, 140), (198, 134, 98), (161, 102, 70), (117, 71, 48), (84, 49, 34), (56, 33, 25)]
    for j, t in enumerate(T):
        for i in range(16):
            f = (i - 9) / 9 if i < 9 else (i - 9) / 10
            c = tuple(v * (1 + f * .8) if f < 0 else v + (255 - v) * f for v in t); p.box(i * 40, j * 50, 40, 50, c)
    p.save("SKIN-TONES.png")
def alpha():                            # 100 % to 0 % see-through
    p = Pic(640, 360, (0, 0, 0, 0)); C = [(255, 0, 0), (255, 200, 0), (0, 200, 0), (0, 200, 255), (60, 60, 255), (255, 0, 200), (255, 255, 255), (0, 0, 0)]
    for j, c in enumerate(C):
        for x in range(640): p.box(x, j * 45, 1, 45, c + (255 - x * 255 // 639,))
    p.save("TRANSPARENCY.png")
def detail():                           # lines and checkers of 1, 2, 4, 8 px, rings that get finer: for blur, sharpen, scaling
    p = Pic(640, 480, (255, 255, 255))
    for i, s in enumerate((1, 2, 4, 8)):
        for y in range(160):
            for x in range(160):
                k = (x // s % 2, y // s % 2, (x // s + y // s) % 2)
                p.put(i * 160 + x, y, (0, 0, 0) if (k[0] if y < 54 else k[1] if y < 107 else k[2]) else (255, 255, 255))
    for y in range(320):
        for x in range(640):
            d = (x - 160) ** 2 + (y - 160) ** 2; e = (x - 480, y - 160)
            v = 127.5 + 127.5 * math.cos(d * math.pi / 330) if x < 320 else (0 if int(math.atan2(e[1], e[0]) / math.pi * 36 + 72) % 2 else 255)
            p.put(x, y + 160, (v,) * 3)
    p.save("DETAIL.png")
OUT.mkdir(parents=True, exist_ok=True)
for f in (gray_steps, gamma, rgb_cube, hues, swatches, bars, soft, skin, alpha, detail): f()
