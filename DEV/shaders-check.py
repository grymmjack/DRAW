#!/usr/bin/env python3
"""Every shipped shader through DRAW, off-screen: does it compile, and what does it look like?
    DEV/shaders-check.py [OUT_DIR] [GROUP or NAME ...]      a sheet per group: OUT_DIR/GENERATE.png ...
GENERATE shaders are drawn as layers, the others as live effects on a test picture. Needs Pillow.
DRAW_RUN: another DRAW; DRAW_ARGS="--option ANTIALIAS=TRUE": more arguments."""
import glob, os, subprocess, sys, concurrent.futures as cf
from PIL import Image, ImageDraw
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(root)
out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/draw-shaders"; only = [a.upper() for a in sys.argv[2:]]
os.makedirs(out, exist_ok=True); test = os.path.join(out, "test.png")
im = Image.new("RGBA", (160, 100), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i in range(36): d.line([(18, 22 + i), (70, 22 + i)], (255 - i * 5, 80 + i * 4, 60, 255))
d.ellipse((60, 18, 128, 82), (70, 130, 230, 255)); d.ellipse((78, 32, 98, 52), (250, 240, 200, 255)); d.polygon([(100, 88), (150, 88), (125, 46)], (60, 190, 90, 255))
im.save(test)
def one(f):
    g, n = f.split("/")[-2], os.path.basename(f)[:-5]; p = os.path.join(out, f"{g}-{n}.png".replace(" ", "_"))
    if os.path.exists(p): os.remove(p)
    a = ["DEV/offdraw.sh", os.environ.get("DRAW_RUN", "./DRAW.run"), *os.environ.get("DRAW_ARGS", "").split()] + (["--new", "vga", "--new-set", "WIDTH=160", "--new-set", "HEIGHT=100", "--shader", n, "--shader-set", "TIME=2.5"] if g == "GENERATE" else [test, "--effect", n]) + ["--export", p]
    if g == "GENERATE" and "uTime" not in open(f).read(): del a[-4:-2]
    r = subprocess.run(a, capture_output=True, text=True, timeout=90, stdin=subprocess.DEVNULL)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "error" in l.lower() or "no such" in l.lower() or "LINE" in l]
    return g, n, p if os.path.exists(p) else None, r.returncode, bad
fs = [f for f in sorted(glob.glob("ASSETS/SHADERS/*/*.frag")) if not only or any(o in f.upper() for o in only)]
with cf.ThreadPoolExecutor(3) as ex: res = list(ex.map(one, fs))
fail = 0; rows = {}
for g, n, p, rc, bad in res:
    if rc or not p or bad: fail += 1; print("FAIL", g, n, rc, *bad[:2])
    rows.setdefault(g, []).append((n, p))
for g, l in rows.items():
    w = 5; sh = Image.new("RGB", (w * 170 + 10, ((len(l) + w - 1) // w) * 122 + 10), (90, 90, 96)); d = ImageDraw.Draw(sh)
    for i, (n, p) in enumerate(l):
        x, y = 10 + i % w * 170, 10 + i // w * 122; d.text((x, y + 101), n, (255, 255, 255))
        if p: t = Image.open(p).convert("RGBA"); sh.paste(t, (x, y), t)
    sh.save(os.path.join(out, g + ".png"))
print(f"{len(res) - fail} of {len(res)} shaders, sheets in {out}"); sys.exit(fail > 0)
