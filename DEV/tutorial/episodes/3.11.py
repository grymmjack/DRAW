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


def word():
    im = Image.new('RGBA', (192, 128)); g = ImageDraw.Draw(im)  # HERO, 4 pixels a dot
    for i, rows in enumerate((('1001', '1001', '1111', '1001', '1001'), ('1111', '1000', '1110', '1000', '1111'), ('1110', '1001', '1110', '1010', '1001'), ('0110', '1001', '1001', '1001', '0110'))):
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                if c == '1': g.rectangle((34 + i * 32 + x * 6, 40 + y * 6, 39 + i * 32 + x * 6, 45 + y * 6), fill='#ffffff')
    return im


def before(d):
    d.layers(('STREET', street()), ('TITLE', word())); d.fit()


def film(d):
    p = d.px; q = d.props
    d.move(p(96, 122))
    d.say('An effect from the EFFECTS menu changes pixels. A [live effect]{gold} does not: it lies over the layer, and you can always change it.', box=TOP, tail=False); d.wait(2.4)
    d.say('EFFECTS > LIVE EFFECTS.', box=TOP, tail=False); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1.6)
    d.say('ADD: a long list. STROKE puts an edge round the letters.', at=q('ADD'), box=TOP); d.effect('STROKE'); d.wait(1.6)
    d.say('Black on a dark street. Its COLOR: red, and SIZE 2.', at=q('I_COLOR'), box=TOP); d.double_click(q('I_COLOR', .6)); d.key('ctrl+a'); d.type('#ff3050'); d.key('Return'); d.wait(.8); d.stroke([q('I_SIZE', .05), q('I_SIZE', .12)], .8); d.wait(1.4)
    d.say('Another one: DROP SHADOW.', at=q('ADD'), box=TOP); d.effect('DROP SHADOW'); d.wait(1.8)
    d.say('Each has its own eye ...', at=q('ON_1'), box=TOP); d.click(q('ON_1')); d.wait(1.2); d.click(q('ON_1')); d.wait(1)
    d.say('... and settings that stay open for good. Change your mind next week.', box=TOP, tail=False)
    d.say('Room for all of it: drag the line above the panel up.', at=(2330, 668), box=TOP); d.stroke([(2330, 668), (2330, 330)], 1.2); d.wait(1)
    d.wait(1)
    d.say('The one on top comes last. Drag DROP SHADOW under STROKE: the shadow is behind the letters only, and the edge goes round *both*.', at=q('GRIP1'), box=TOP); d.stroke([q('GRIP2'), (q('GRIP1')[0], q('GRIP1')[1] + 30)], 1.2); d.wait(2)
    d.say('It is still a *layer*: paint on it, and the new pixels have the edge and the shadow at once.', box=TOP, tail=False); d.key('b'); d.click(d.chip(WHITE)); d.key('bracketright', 5); d.stroke([p(36, 84), p(150, 84)], 1.4); d.wait(1.8); d.key('ctrl+z'); d.wait(.8)
    d.say('Ready-made styles are at the end of the list. CLEAR, then NEON SIGN.', at=q('ADD'), box=TOP); d.click(q('CLEAR')); d.wait(1.2); d.effect('NEON SIGN'); d.wait(2.2)
    d.say('OLD TELEVISION.', box=TOP, tail=False); d.click(q('CLEAR')); d.wait(.8); d.effect('OLD TELEVISION'); d.wait(2.2)
    d.say('GAME TITLE.', box=TOP, tail=False); d.click(q('CLEAR')); d.wait(.8); d.effect('GAME TITLE'); d.wait(2.2)
    d.move((2150, q('ADD')[1])); d.wheel(False, 8); d.wait(.6)
    d.say('SAVE STYLE keeps yours in the same list. APPLY makes it real pixels, when you are sure.', at=q('SAVE'), box=TOP); d.wait(2.6)
    d.say('The letters never changed. Everything on them is an *idea* you can still take back.', box=TOP, tail=False); d.move(p(96, 122)); d.wait(3)
