"""The art of CAMPFIRE, the theme of chapter 13: eight toolbox icons, a pointer, the night picture (also as splash.png)."""
import math, random
PAL = [('EARTH', '2C0E12'), ('NIGHT', '2A1838'), ('BARK', '5A3A2C'), ('WOOD', '8A5432'), ('LIGHT WOOD', 'C48A54'), ('EMBER', 'C8321E'), ('FLAME', 'FF7A1E'), ('GOLD', 'FFD75A'),
       ('CREAM', 'FFF4DC'), ('SLATE', '4A6078'), ('MOONLIGHT', '9FB4C8'), ('PINE', '2C4A3C')]
C = {'k': 0, 'n': 1, 'd': 2, 'b': 3, 't': 4, 'r': 5, 'e': 6, 'y': 7, 'w': 8, 's': 9, 'm': 10, 'g': 11}
COLORS = 'BACKGROUND=241A2C,BUTTON=5A3A2C,FIELD=17101C,LINE=7E5540,TEXT=FFF4DC,ACCENT=FFB43C,SELECTED=8C3A1E,MENU_BAR=3A2430,ICONS=1'
ICONS = dict(
move="""
...kkkkk...
..ktttttk..
.ktwwrwwtk.
ktwwrrrwwtk
ktwwwrwwwtk
ktwwwkwwwtk
ktwwwmwwwtk
ktwwmmmwwtk
.ktwwmwwtk.
..ktttttk..
...kkkkk...""", brush="""
........y..
.......yey.
......yeery
......eryre
......kreek
.....kbkrk.
....kbtk...
...kbtk....
..kbtk.....
.kbtk......
.kkk.......""", fill="""
...kkkk....
..k....k...
.k......k..
kkkkkkkkkk.
kmmmmmmmmkm
.ksmmmmskmm
.ksmmmmsk.m
..ksmmsk..m
..ksmmsk.mm
...kkkk..mm
..........m""", eraser="""
...........
.....kkkkk.
....kwwwwwk
...kwwwwwwk
...kwwwwwtk
...kwwwwttk
...kwwttbk.
..kbkkkkk..
.kbtk......
kbtk.......
kkk........""", text="""
kkkkkkkkkkk
kbttttttbtk
kbbbbbbbbbk
kkkkbtbkkkk
...kbtbk...
...kbtbk...
...kbtbk...
...kbtbk...
...kbtbk...
...kbbbk...
...kkkkk...""", zoom="""
...kkkkk...
..k.....k..
..kkkkkkk..
.ksssssssk.
.kkyyyyykk.
.kyyewyyyk.
.kyyewwyyk.
.kyyeeyyyk.
.kkyyyyykk.
.ksssssssk.
.kkkkkkkkk.""", spray="""
.y.....e...
....e.....y
..e...y.e..
.....y.....
.e.y..e..y.
....yey.e..
..e.eye....
...erwre...
..keeryek..
.kbtkkkbtk.
.kkkk.kkkk.""", picker="""
..k.....k..
...k...k...
....kkk....
.mm.ksk.mm.
mmmmsssmmmm
.mmsssskmm.
...kyyyk...
...kywyk...
...kyyyk...
....kyk....
.....y.....""")
POINTER = """
yy.......
yeyk.....
yeeyk....
.yeryk...
..yeryk..
...krbtk.
....kbbtk
.....kbbk
......kk."""
SHADE = [(8, 6, 14), (18, 12, 24), (36, 26, 44), (56, 38, 62), (92, 56, 70), (138, 84, 50), (200, 50, 30), (255, 122, 30), (255, 215, 90), (255, 244, 220)]


def rows(a): return a.strip('\n').split('\n')


def rgb(c): h = PAL[C[c]][1]; return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def image(a):
    from PIL import Image
    r = rows(a); w = len(r[0]); assert all(len(l) == w for l in r), r
    im = Image.new('RGBA', (w, len(r)))
    for y, l in enumerate(r):
        for x, c in enumerate(l):
            if c != '.': im.putpixel((x, y), rgb(c) + (255,))
    return im


def wood():
    """A button of wood, as all of DRAW's are: light from the upper right."""
    return '\n'.join('b' * 11 if y == 0 else 'n' * 11 if y == 10 else 'n' + 'd' * 9 + 'b' for y in range(11))


def icon(name):
    im = image(wood()); im.alpha_composite(image(ICONS[name])); return im


def night(w, h, ground=.72, moon=(.78, .16), seed=5):
    """A camp at night: stars, moon, pines, a tent, the fire and its light."""
    from PIL import Image
    R = random.Random(seed); im = Image.new('RGBA', (w, h)); p = im.load(); B = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]; gy = int(h * ground); fx, fy = w // 2, gy + int(h * .12)
    for y in range(h):
        for x in range(w):
            d = math.hypot(x - fx, (y - fy) * 1.25); t = (B[y % 4][x % 4] + .5) / 16
            if y < gy: v = .6 + 1.9 * (y / gy) ** 1.6 + max(0, 1 - d / (h * .42)) * 1.5; im_c = SHADE[min(4, int(v + t))]
            else: v = .7 + max(0, 1 - d / (w * .58)) * 4.3; im_c = SHADE[min(5, int(v + t))]
            p[x, y] = im_c + (255,)
    for _ in range(w * h // 190):
        x, y = R.randrange(w), R.randrange(int(gy * .8)); p[x, y] = R.choice([(159, 180, 200), (255, 244, 220), (74, 96, 120)]) + (255,)
    for cx, cy in ((.14, .12), (.42, .3), (.6, .07)):
        x, y = int(w * cx), int(h * cy)
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): p[x + dx, y + dy] = ((255, 244, 220) if dx == dy == 0 else (159, 180, 200)) + (255,)
    mx, my, mr = w * moon[0], h * moon[1], max(6, w * .085)
    for y in range(h):
        for x in range(w):
            if math.hypot(x - mx, y - my) <= mr and math.hypot(x - mx + mr * .55, y - my - mr * .25) > mr * .92: p[x, y] = (255, 244, 220, 255)
    def pine(x0, base, tall, c, lit):
        for i in range(tall):
            half = (i % max(4, tall // 4)) * .42 + i * .22
            for x in range(int(x0 - half), int(x0 + half) + 1):
                if 0 <= x < w and 0 <= base - tall + i < h: p[x, base - tall + i] = (lit if (x - x0) * (fx - x0) > 0 and abs(x - x0) > half - 1.4 else c) + (255,)
    far = [(x + R.randrange(-2, 3), R.randrange(int(h * .16), int(h * .27))) for x in range(0, w, max(7, w // 14))]
    for x, t in far: pine(x, gy, t, (27, 26, 44), (44, 40, 58))
    for x, t in ((.04, .46), (.17, .36), (.9, .5), (.99, .4)): pine(int(w * x), gy + 2, int(h * t), (16, 24, 30), (44, 74, 60))
    # the tent, lit from the fire's side
    tx, tw, th = int(w * .8), int(w * .15), int(h * .15); base = gy + int(h * .05)
    for i in range(th):
        half = tw * i / th
        for x in range(int(tx - half), int(tx + half) + 1):
            if 0 <= x < w: p[x, base - th + i] = ((196, 138, 84) if x < tx - half * .3 else (138, 84, 50) if x < tx + half * .35 else (90, 58, 44)) + (255,)
        for x in range(int(tx - half * .22 - .5), int(tx + half * .12 + .5)):
            if i > th * .3: p[x, base - th + i] = (26, 15, 20, 255)
    # stones, logs, the flame
    s = max(1, h // 90); r = int(w * .1)
    for k in range(9):
        a = math.pi * k / 8; x, y = int(fx - math.cos(a) * r * 1.25), int(fy + r * .28 + math.sin(a) * r * .32)
        for dy in range(-s, s + 2):
            for dx in range(-s - 1, s + 2): p[x + dx, y + dy] = ((74, 96, 120) if dy > 0 else (159, 180, 200)) + (255,)
    for side in (-1, 1):
        for i in range(-r, r + 1):
            for j in range(2 + s): p[fx + i, int(fy + r * .2 - side * i * .28) + j] = ((138, 84, 50) if j else (196, 138, 84)) + (255,)
    fh = int(h * .2)
    for y in range(fh):
        t = y / fh; half = r * .78 * math.sin(math.pi * min(1, .16 + t * .8)) * (.28 + .72 * t)
        sway = math.sin(y * .33) * (1 - t) * r * .3
        for x in range(int(-half), int(half) + 1):
            q = abs(x) / max(1, half) + (1 - t) * .4; c = (255, 244, 220) if q < .28 and t > .5 else (255, 215, 90) if q < .62 else (255, 122, 30) if q < .98 else (200, 50, 30)
            p[int(fx + x + sway), fy - fh + y + int(r * .2)] = c + (255,)
    for _ in range(16):
        x, y = fx + R.randrange(-r, r), fy - fh - R.randrange(2, int(h * .24)); p[x, y] = R.choice([(255, 215, 90), (255, 122, 30)]) + (255,)
    return im


def gpl(): return 'GIMP Palette\nName: CAMPFIRE\nColumns: 12\n#\n' + ''.join(f'{int(c[:2], 16)}\t{int(c[2:4], 16)}\t{int(c[4:], 16)}\t{n}\n' for n, c in PAL)
