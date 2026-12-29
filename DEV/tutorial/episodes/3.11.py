"""EP3.11: LIVE EFFECTS on a text layer: STROKE, DROP SHADOW, order, eye, MIX, saved styles, SNAP TO PALETTE, SAVE STYLE, APPLY."""
from PIL import Image, ImageDraw
TITLE = '3.11 - Live effects, shadow and glow'
WHITE, BLACK, NAVY, GOLD, RED = 31, 0, 1, 21, 22
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['An effect that stays live', 'Several of them, in a stack', 'Their order', 'Ready-made styles', 'Save your own']
NEXT = ['An effect that grows over the frames', 'The effect window']
COLORS = dict(N='#101030', G='#ffaa00', W='#ffffff', R='#ff5555', P='#ff55ff', D='#602060')
ART = """
NNNNNNNNNNNNNNNN
NNNDDDDDDDDDNNNN
NNDPPPPPPPPPDNNN
NNDPDDDDDDDPDNNN
NNDDDNNPNNDDDNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNNNDPDNNNNNNN
NNNNDDDPDDDNNNNN
NNNNDPPPPPDNNNNN
NNNNDDDDDDDNNNNN
NNNNNNNNNNNNNNNN""".split()


def street():
    im = Image.new('RGBA', (192, 128), '#181830'); g = ImageDraw.Draw(im)
    for i, (x, h) in enumerate(((0, 60), (30, 84), (58, 50), (92, 76), (124, 58), (156, 90))):
        g.rectangle((x, 112 - h, x + 28, 112), fill='#101020')
        for wy in range(118 - h, 108, 9):
            for wx in range(x + 4, x + 25, 7): g.rectangle((wx, wy, wx + 2, wy + 3), fill='#605020' if (wx * 7 + wy * 3 + i) % 5 < 2 else '#1c1c34')
    g.rectangle((0, 112, 191, 127), fill='#202028'); return im


def before(d):
    d.picture(street(), 'street'); d.wait(.4)


def film(d):
    p = d.px; q = d.props
    d.move(p(96, 122))
    d.say('An effect from the EFFECTS menu changes pixels. A [live effect]{gold} does not: it lies over the layer, and you can always change it.', box=TOP, tail=False); d.wait(2.4)
    d.key('t'); d.click(p(40, 60)); d.type('HERO', 120); d.key('Escape'); d.wait(.8)
    d.say('EFFECTS > LIVE EFFECTS.', box=TOP, tail=False); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1.6)
    for l in open(d.dump, encoding='latin-1'):
        if l.startswith('LPP'): print(l.strip()[:120])
    d.click(q('ADD')); d.wait(1.4); d.say('ADD.', box=TOP, tail=False); d.wait(1)
    print('----')
    for l in open(d.dump, encoding='latin-1'):
        if l.startswith('LPP'): print(l.strip()[:120])
