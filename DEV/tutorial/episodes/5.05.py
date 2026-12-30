"""EP5.05: MyPaint brushes: a pear, its outline in pencil, watercolor under it, blended, a brush of one's own for the shadow."""
import math
from PIL import Image
TITLE = '5.05 - Paint with MyPaint brushes'
BLACK, FOREST, GREEN, LIME, DARK, ORANGE, YELLOW = 0, 9, 10, 11, 17, 20, 30
TOP = (380, 130)
LOW = (560, 1130)
LEARN = ['Pencil, watercolor', 'Pick from 196 brushes', 'Bigger and smaller', 'Blend two colors', 'Make one your own']
NEXT = ['Share your brushes in a kit', 'Make a brush from your art']

COLORS = dict(P='#f4f0e4', G='#58c848', D='#2c8038', B='#503820', Y='#d8e068', S='#c8c0b0')
ART = """
PPPPPPPPPPPPPPPP
PPPPPPPPBPPPPPPP
PPPPPPPBPPPPPPPP
PPPPPPYGGPPPPPPP
PPPPPYYGGDPPPPPP
PPPPPYGGGDPPPPPP
PPPPPYGGGDPPPPPP
PPPPYYGGGDDPPPPP
PPPYYGGGGGDDPPPP
PPPYYGGGGGDDPPPP
PPPYGGGGGGDDPPPP
PPPYGGGGGDDDPPPP
PPPPGGGGDDDPPPPP
PPPPPGGDDDSSSPPP
PPPPPPSSSSSSPPPP
PPPPPPPPPPPPPPPP""".split()


def rows(d, key): return [l.split()[1:] for l in open(d.dump, encoding='latin-1') if l.startswith(key + ' ')]


def at(d, ox, oy, x, y, k):
    """A place in one of the two panels: they start at (ox, oy), each has a scale of its own (k)."""
    return round(ox * d.k + (x - ox) * k), round(oy * d.k + (y - oy) * k)


def brush(d, n):
    """Brush n (0 ...) of the group that MYPAINT BRUSHES shows."""
    m = list(map(int, rows(d, 'MYPP')[0][:15])); c, cols, up = m[8] + 2, m[9], m[12]
    return at(d, m[1], m[2], m[13] + n % cols * c + c // 2, m[14] + (n // cols - up) * c + c // 2, 2)


def button(d, n):
    """1 = <, 2 = >, 3 LOAD, 4 SAVE, 5 = the name of the group."""
    m = list(map(int, rows(d, 'MYPP')[0][:3])); b = next(r for r in rows(d, 'MYPPB') if r[0] == str(n))
    return at(d, m[1], m[2], int(b[1]) + int(b[3]) // 2, int(b[2]) + 7, 2)


def setting(d, name, fx=.5):
    m = list(map(int, rows(d, 'MPS')[0][:3])); x, y, w, h = map(int, next(r for r in rows(d, 'MPSC') if r[0] == name)[1:5])
    return at(d, m[1], m[2], x + w * fx, y + h / 2, 2.5)


def half(t): return math.sin(t) * (90 - 34 * math.cos(t) + 50 * math.exp(-((abs(math.pi - abs(t - math.pi)) - .35) / .45) ** 2) - 26 * math.exp(-((abs(math.pi - abs(t - math.pi)) - 1.25) / .4) ** 2))


def pear(a, b, n=40, inside=0.):
    """Points of the outline, a and b in half turns (0 = the top, 1 = the bottom, right side; 1 to 2 = the left side)."""
    out = []
    for i in range(n + 1):
        t = math.pi * (a + (b - a) * i / n); out.append((320 + half(t) - math.copysign(inside, half(t)), 262 - 158 * math.cos(t)))
    return out


def before(d):
    e = Image.new('RGBA', (640, 480)); d.layers(('PAPER', Image.new('RGBA', (640, 480), '#f4f0e4')), ('PAINT', e), ('PENCIL', e)); d.fit()


def film(d):
    p = d.px; P = lambda pts: [p(*a) for a in pts]
    d.move(p(560, 440))
    d.say('A sheet of paper. PAINT lies under PENCIL, so that the lines stay on top.', box=TOP, tail=False); d.wait(2)
    d.say('TOOLS > MYPAINT BRUSH. The *196* brushes of the painting program MyPaint come with DRAW.', box=TOP, tail=False); d.menu('tools', 'MYPAINT BRUSH'); d.wait(2.2)
    d.say('Each is a tool of its own. The [pencil]{gold}, in black.', at=brush(d, 0), box=TOP); d.click(brush(d, 0)); d.click(d.chip(BLACK)); d.wait(.6)
    d.say('`]` a bit bigger. The outline of a pear.', box=TOP, tail=False); d.key('bracketright', 3); d.wait(.6)
    d.stroke(P(pear(.05, 1.02)), 2.6); d.wait(.2); d.stroke(P(pear(1.97, .99)), 2.6); d.stroke(P(pear(.03, 1)), 2); d.stroke(P(pear(1.99, 1.01)), 2); d.stroke(P([(316, 106), (320, 88), (332, 62)]), .7); d.stroke(P([(322, 108), (327, 88), (339, 64)]), .7); d.wait(1)
    d.say('Now paint, on the layer under it. `>` goes to the next group of brushes.', at=button(d, 2), box=TOP); d.click(d.layer('PAINT')); d.wait(.4); d.click(button(d, 2)); d.wait(1.8)
    d.say('A *watercolor*. It brings its own size along.', at=brush(d, 21), box=TOP); d.click(brush(d, 21)); d.wait(1); d.click(d.chip(LIME)); d.wait(.5)
    zig = []
    for i in range(27):
        t = math.pi * (.16 + .76 * i / 26); w = max(4, half(t) - 21); zig.append((320 + (w if i % 2 else -w), 262 - 158 * math.cos(t)))
    d.stroke(P(zig), 5.5); d.wait(.6); d.stroke(P(zig[::-1]), 5); d.wait(1.4)
    d.say('A darker green for the side in the shade.', box=TOP, tail=False); d.click(d.chip(GREEN)); d.key('bracketleft', 2); d.wait(.4); d.stroke(P(pear(.3, .93, inside=18)), 2); d.stroke(P(pear(.9, .45, inside=30)), 1.8); d.wait(1)
    d.say('And yellow where the sun is.', box=TOP, tail=False); d.click(d.chip(YELLOW)); d.stroke(P(pear(1.75, 1.2, inside=26)), 1.8); d.stroke(P(pear(1.35, 1.6, inside=52)), 1.4); d.wait(1)
    d.say('This one has no color of its own: it [blends]{gold}. Rub along the edges, and they melt.', at=brush(d, 34), box=TOP); d.click(brush(d, 34)); d.wait(.8)
    for a, b, c in ((.35, .9, 44), (.88, .4, 52), (1.7, 1.3, 62), (1.3, 1.65, 58)): d.stroke(P(pear(a, b, inside=c)), 1.7)
    d.wait(1.6)
    d.say('Now a brush of your own. SETTINGS opens a second panel.', box=TOP, at=(520, 87)); d.click(button(d, 1)); d.wait(.8); d.click(brush(d, 3)); d.wait(.6); d.click((520, 87)); d.wait(1.8)
    d.say('The *sample* at the top shows the brush. OPAQUE down: less paint at a time.', at=setting(d, 'S_OPAQUE'), box=TOP); d.stroke([setting(d, 'S_OPAQUE', .6), setting(d, 'S_OPAQUE', .22)], 1.4); d.wait(1.6)
    d.say('SHARP down: soft as smoke. A double-click on a name puts the old value back.', at=setting(d, 'S_SHARP'), box=TOP); d.stroke([setting(d, 'S_SHARP', .92), setting(d, 'S_SHARP', .2)], 1.2); d.wait(1.4); d.double_click(setting(d, 'L_SHARP', .3)); d.wait(1.4)
    d.say('SAVE, and a name. Yours are in MY BRUSHES.', at=setting(d, 'SAVE'), box=TOP); d.click(setting(d, 'SAVE')); d.wait(1.4); d.key('ctrl+a'); d.type('SHADOW'); d.wait(.6); d.key('Return'); d.wait(.6); d.key('Return'); d.wait(1.8)
    d.say('With it, the shadow on the table.', box=TOP, tail=False); d.click(d.layer('PAPER')); d.click(d.chip(BLACK)); d.stroke(P([(300, 424), (360, 430), (430, 424), (480, 410), (430, 404), (360, 412), (320, 422), (400, 420), (460, 412)]), 3); d.wait(1.6)
    d.say('With a pen, pressure works by itself. With a mouse, PRESSURE in the bar *sets* it.', box=TOP, tail=False); d.move((1120, 52)); d.wait(2.6)
    d.say('A pear in pencil and watercolor, with *no* paper to wrinkle.', box=TOP, tail=False); d.key('b'); d.move(p(600, 455)); d.wait(3)
