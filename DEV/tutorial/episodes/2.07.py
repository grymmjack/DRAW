"""EP2.07: stroke smoothing in PEN CONTROL: the pulled string and three other ways, the presets, a sketch is inked."""
import math, random
from PIL import Image, ImageDraw
TITLE = '2.07 - Steady lines'
WHITE, BLACK, BLUE, RED, GREEN, GOLD = 31, 0, 2, 22, 10, 21
TOP = (380, 84)
LOW = (380, 1130)
LEARN = ['No more wobble', 'The pulled string', 'Four ways to smooth', 'Ready-made presets', 'Ink a rough sketch']
NEXT = ['Thick and thin lines', 'Smooth or crisp edges']
COLORS = dict(K='#000000', B='#5555ff', G='#55ff55')
ART = """
................
.BB.............
B..B.BB.........
....B..B..B.....
........BB.B.B..
............B.B.
................
GGGGGGGGGGGGGGGG
................
...KKKK.........
.KK....KK.......
K........KK.....
...........KK..K
.............KK.
................
................""".split()

HEAD = [(64, 34), (52, 36), (42, 22), (36, 44), (30, 60), (34, 78), (48, 90), (64, 93), (80, 90), (94, 78), (98, 60), (92, 44), (86, 22), (76, 36), (64, 34)]


def curve(pts, n=14):  # (through all of them, round)
    out = []; q = [pts[0], *pts, pts[-1]]
    for a, b, c, e in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n):
            t = i / n; out.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
    return out + [pts[-1]]


def shaky(pts, much=.8, seed=5):  # (a hand that trembles)
    r = random.Random(seed); return [(x + much * math.sin(i * 1.9 + r.random()), y + much * math.cos(i * 1.3 + r.random() * 2)) for i, (x, y) in enumerate(pts)]


def sketch():
    im = Image.new('RGBA', (128, 128), '#ffffff'); d = ImageDraw.Draw(im)
    for s in (1, 2, 3): d.line([tuple(q) for q in shaky(curve(HEAD), 1.3, s)], fill='#aaaaff')
    for x in (50, 78): d.ellipse((x - 5, 54, x + 5, 66), outline='#aaaaff')
    return im


def before(d):
    d.layers(('SKETCH', sketch())); d.key('ctrl+shift+n'); d.wait(.6); d.rename('', 'INK'); d.click(d.layer('SKETCH', 'eye')); d.click(d.layer('INK')); d.key('b'); d.click(d.bar(26)); d.key(']', 1); d.click(d.chip(WHITE))


def film(d):
    p = d.px; wave = lambda y: shaky([(10 + i * 1.35, y + 6 * math.sin(i / 6.5)) for i in range(80)])
    def line(y, color, secs=2.6): d.click(d.chip(color)); d.stroke([p(*q) for q in wave(y)], secs); d.wait(.6)
    d.move(p(64, 30))
    d.say('A hand trembles, and a mouse trembles more.', box=TOP, tail=False); line(16, WHITE); d.wait(.4)
    d.say('VIEW > PANELS > PEN CONTROL has a cure, for a mouse, too.', box=TOP, tail=False); d.menu('view', 'PANELS', 'PEN CONTROL'); d.wait(1.6)
    d.say('SMOOTHING, and SMOOTH POSITION on.', at=d.pen(24, 1, 4), box=LOW); d.click(d.pen(24, 1, 4)); d.wait(.6); d.click(d.pen(10)); d.wait(.8)
    d.say('STRING: the brush hangs on a string and you pull it. Small shakes do not reach it.', at=d.pen(11, 0, 4), box=LOW); d.click(d.pen(11, 0, 4)); d.wait(.4); d.click(d.pen(12, .45)); d.wait(.6); line(38, BLUE)
    d.say('The green line is the string. The *same* hand, a calm line. And corners stay sharp.', box=LOW, tail=False); d.wait(2)
    d.say('AVERAGE is rounder. CATCH UP lets it end where you let go.', at=d.pen(11, 1, 4), box=LOW); d.click(d.pen(11, 1, 4)); line(60, RED)
    d.say('EMA is the strongest: for long sweeps, like hair.', at=d.pen(11, 2, 4), box=LOW); d.click(d.pen(11, 2, 4)); line(82, GREEN)
    d.say('INERTIA is a brush with weight. It swings through the curves.', at=d.pen(11, 3, 4), box=LOW); d.click(d.pen(11, 3, 4)); line(104, GOLD)
    d.say('One hand, five lines.', box=LOW, tail=False); d.move(p(120, 118)); d.wait(2.2)

    d.say('You do not have to know the numbers. A *right-click* on the panel has presets.', at=d.pen(12), box=LOW); x, y = d.pen(24, 0, 4); d.right_click((x, y + 60 * d.k)); d.wait(2); d.key('Escape'); d.wait(.5)
    d.say('MOUSE LINES is for you, if you draw with a mouse.', box=LOW, tail=False); d.pen_preset('Mouse Lines'); d.wait(1.2)
    with d.cut(): d.hush(); d.key('ctrl+z', 5, .3); d.click(d.layer('SKETCH', 'eye')); d.click(d.layer('INK')); d.click(d.chip(BLACK)); d.move(p(64, 110))
    d.say('What is it good for? *Ink*. The rough sketch is a layer of its own, the ink goes on another one.', box=TOP, tail=False); d.wait(1.8)
    d.say('A small drawing wants a *short* string: AMOUNT down.', at=d.pen(12, .1), box=LOW); d.click(d.pen(12, .08)); d.wait(.6)
    d.stroke([p(*q) for q in shaky(curve(HEAD), .5)], 6); d.wait(.4)
    for x in (50, 78): d.stroke([p(x + 5 * math.cos(t / 4), 60 + 6 * math.sin(t / 4)) for t in range(28)], 1.1)
    d.stroke([p(*q) for q in curve([(56, 74), (60, 79), (64, 74), (68, 79), (72, 74)])], 1.2); d.wait(.6)
    d.say('The sketch\'s *eye* off: clean lines.', at=d.layer('SKETCH', 'eye'), box=(1180, 420)); d.click(d.layer('SKETCH', 'eye')); d.wait(2)
    d.say('SMOOTH POSITION stays on until you turn it off. For pixel art, do.', at=d.pen(10), box=LOW); d.click(d.pen(10)); d.wait(2)
    d.say('Slow hand or quick hand: let the string do the work.', box=TOP, tail=False); d.move(p(110, 110)); d.wait(3)
