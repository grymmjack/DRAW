#!/usr/bin/env python3
"""The models in SAMPLES/3D (own work, MIT): HOUSE.obj with a picture, SHIP.obj in plain colors. Needs Pillow."""
import os, random
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../SAMPLES/3D")

class Obj:
    def __init__(s, mtl): s.v, s.t, s.f, s.mtl, s.cur = [], [], [], mtl, None
    def face(s, mat, pts, uv=None):
        if mat != s.cur: s.f.append("usemtl " + mat); s.cur = mat
        r = []
        for i, p in enumerate(pts):
            s.v.append("v %g %g %g" % p); a = str(len(s.v))
            if uv: s.t.append("vt %g %g" % uv[i]); a += "/" + str(len(s.t))
            r.append(a)
        s.f.append("f " + " ".join(r))
    def save(s, name, head): open(os.path.join(OUT, name), "w").write("\n".join([head, "mtllib " + s.mtl] + s.v + s.t + s.f) + "\n")

def tile(n): # a quarter of the 32 x 32 picture: 0 wall, 1 front with door, 2 roof, 3 gable
    x, y = (n % 2) / 2, 1 - (n // 2) / 2
    return x, y - .5, x + .5, y
def quad(n): a, b, c, d = tile(n); return [(a, b), (c, b), (c, d), (a, d)]

random.seed(4); im = Image.new("RGB", (32, 32)); d = ImageDraw.Draw(im)
def wall(x, y):
    d.rectangle((x, y, x + 15, y + 15), fill="#D8C8A0")
    for i in range(14): d.point((x + random.randrange(16), y + random.randrange(16)), "#C4B088")
    d.rectangle((x, y, x, y + 15), fill="#7A4A28"); d.rectangle((x + 15, y, x + 15, y + 15), fill="#7A4A28"); d.rectangle((x, y + 14, x + 15, y + 15), fill="#888078")
wall(0, 0); d.rectangle((5, 4, 10, 9), fill="#7A4A28"); d.rectangle((6, 5, 9, 8), fill="#78C8F0"); d.line((6, 7, 9, 7), fill="#7A4A28")
wall(16, 0); d.rectangle((21, 4, 26, 15), fill="#4A2810"); d.rectangle((22, 5, 25, 15), fill="#A85030"); d.point((25, 10), "#F8D040")
for y in range(16): # the roof's tiles
    for x in range(16): d.point((x, 16 + y), "#803028" if y % 4 == 3 or (x + (y // 4) * 2) % 4 == 0 else random.choice(["#C05040", "#B04838"]))
d.rectangle((16, 16, 31, 31), fill="#D8C8A0"); d.rectangle((22, 23, 25, 26), fill="#78C8F0")
im.save(os.path.join(OUT, "HOUSE.png"))
open(os.path.join(OUT, "HOUSE.mtl"), "w").write("newmtl house\nKd 1 1 1\nmap_Kd HOUSE.png\nnewmtl stone\nKd 0.6 0.55 0.5\n")
o = Obj("HOUSE.mtl"); w, h, r = 1, 1.2, 2
o.face("house", [(-w, 0, w), (w, 0, w), (w, h, w), (-w, h, w)], quad(1)); o.face("house", [(w, 0, -w), (-w, 0, -w), (-w, h, -w), (w, h, -w)], quad(0))
o.face("house", [(w, 0, w), (w, 0, -w), (w, h, -w), (w, h, w)], quad(0)); o.face("house", [(-w, 0, -w), (-w, 0, w), (-w, h, w), (-w, h, -w)], quad(0))
a, b, c, e = tile(3)
o.face("house", [(-w, h, w), (w, h, w), (0, r, w)], [(a, b), (c, b), ((a + c) / 2, e)]); o.face("house", [(w, h, -w), (-w, h, -w), (0, r, -w)], [(a, b), (c, b), ((a + c) / 2, e)])
g, k = 1.25, h - .2                              # the roof stands out
o.face("house", [(g, k, g), (g, k, -g), (0, r + .05, -g), (0, r + .05, g)], quad(2)); o.face("house", [(-g, k, -g), (-g, k, g), (0, r + .05, g), (0, r + .05, -g)], quad(2))
o.face("house", [(0, r + .05, g), (0, r + .05, -g), (g, k, -g), (g, k, g)], quad(2)); o.face("house", [(0, r + .05, -g), (0, r + .05, g), (-g, k, g), (-g, k, -g)], quad(2))
def box(m, x0, y0, z0, x1, y1, z1):
    o.face(m, [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]); o.face(m, [(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)])
    o.face(m, [(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)]); o.face(m, [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)])
    o.face(m, [(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)])
box("stone", .4, 1.3, -.6, .75, 2.3, -.25)
o.save("HOUSE.obj", "# DRAW sample: a house (own work, MIT). DEV/3d/samples.py makes it")

open(os.path.join(OUT, "SHIP.mtl"), "w").write("".join("newmtl %s\nKd %s\n" % m for m in [("hull", "0.72 0.76 0.84"), ("dark", "0.36 0.40 0.52"), ("glass", "0.20 0.70 0.95"), ("red", "0.90 0.22 0.20"), ("fire", "1 0.75 0.15")]))
o = Obj("SHIP.mtl")
for s in (-1, 1): # each half: a mirrored set of faces
    def f(m, p): q = [(s * x, y, z) for x, y, z in p]; o.face(m, q if s > 0 else q[::-1])
    f("hull", [(0, .10, 2.2), (.45, 0, .4), (0, .40, .5)]); f("dark", [(0, .10, 2.2), (0, -.22, .4), (.45, 0, .4)])
    f("glass", [(0, .40, .5), (.24, .26, .42), (.18, .34, -.4), (0, .56, -.2)]); f("hull", [(.45, 0, .4), (.45, 0, -1.2), (.18, .34, -.4), (.24, .26, .42)])
    f("hull", [(0, .56, -.2), (.18, .34, -.4), (.45, 0, -1.2), (0, .34, -1.2)]); f("dark", [(0, -.22, .4), (0, -.22, -1.2), (.45, 0, -1.2), (.45, 0, .4)])
    f("fire", [(0, .34, -1.2), (.45, 0, -1.2), (0, -.22, -1.2)])
    f("hull", [(.45, 0, .1), (1.7, -.12, -1.0), (1.7, -.12, -1.3), (.45, 0, -1.0)]); f("dark", [(.45, 0, -1.0), (1.7, -.12, -1.3), (1.7, -.12, -1.0), (.45, 0, .1)])
    f("red", [(1.7, -.12, -.3), (1.76, .22, -1.2), (1.7, -.12, -1.5)]); f("red", [(1.7, -.12, -1.5), (1.76, .22, -1.2), (1.7, -.12, -.3)])
    f("red", [(.3, .1, -.7), (.42, .75, -1.35), (.36, .1, -1.2)]); f("red", [(.36, .1, -1.2), (.42, .75, -1.35), (.3, .1, -.7)])
o.save("SHIP.obj", "# DRAW sample: a space ship (own work, MIT). DEV/3d/samples.py makes it")
