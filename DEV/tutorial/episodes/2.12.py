"""EP2.12: fill STYLE BANDS (LINEAR, BAYER 4, RADIAL), a pattern of the Drawer with FILL ADJUST, tiles from a brush."""
from PIL import Image, ImageDraw
TITLE = '2.12 - Patterns and banded fills'
WHITE, BLACK, NAVY, BLUE, RED, GREEN, DARK, GOLD, BROWN = 31, 0, 1, 2, 22, 11, 10, 21, 19
TOP = (380, 84)
SIDE = (1880, 620)
LEARN = ['A sky in bands', 'Dithered bands', 'Fill with a pattern', 'Size it and turn it', 'Tiles from your brush']
NEXT = ['A tile that repeats without seams', 'Make a brush from your art']
COLORS = dict(N='#0000aa', B='#5555ff', G='#ffaa00', R='#aa0000', D='#ff5555', K='#000000')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNN
NNGGNNNNNNNNNNNN
NGGGGNBBBBBBBBBB
BGGGGBBBBBBBBBBB
BBGGBBBBBBBBBBBB
BBBBBBBBBBBBBBBB
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG
KKKKKKKKKKKKKKKK
RRRKRRRKRRRKRRRK
KKKKKKKKKKKKKKKK
RKRRRKRRRKRRRKRR
KKKKKKKKKKKKKKKK
RRRKRRRKRRRKRRRK
KKKKKKKKKKKKKKKK""".split()


def scene():
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im)
    g.line([(0, 86), (20, 80), (44, 78), (70, 84), (100, 80), (127, 84)], '#000000')
    g.ellipse((18, 18, 46, 46), outline='#000000')
    g.rectangle((72, 60, 116, 104), '#00000000', '#000000'); g.polygon([(68, 60), (94, 36), (120, 60)], '#aa0000', '#000000')
    for y in range(8):                                    # the brick, 8 x 8, inside the wall
        for x in range(8):
            g.point((90 + x, 78 + y), '#ffaaaa' if y in (3, 7) or x == (7 if y < 4 else 3) else '#ff5555')
    return im


def before(d):
    d.picture(scene(), 'house'); d.key('f'); d.right_click(d.chip(GOLD)); d.click(d.chip(NAVY))


def film(d):
    p = d.px; S = lambda pts, secs=1: d.stroke([p(*q) for q in pts], secs)
    d.move(p(60, 70))
    d.say('One click of the *bucket*, one flat color. It can do more.', box=TOP, tail=False); d.wait(2)
    d.say('STYLE, in Tool Options: BANDS.', at=d.bar(199), box=SIDE); d.click(d.bar(199)); d.wait(1.2)
    d.say('Press at the top of the sky and drag down: from the left color to the right one, in **eight flat steps**.', box=SIDE, tail=False); S([(58, 3), (58, 78)], 2); d.wait(1.8)
    d.say('RULE decides where two bands meet. BAYER 4 *dithers* them.', at=d.bar(210), box=SIDE); d.key('ctrl+z'); d.click(d.bar(210)); d.wait(.4); S([(58, 3), (58, 78)], 1.6); d.wait(1)
    with d.near(p(58, 40), 2.6): d.wait(2.4)
    d.say('SHAPE: RADIAL runs from the middle outward. White to gold, for a sun that glows.', at=d.bar(203), box=SIDE); d.click(d.bar(203)); d.click(d.chip(WHITE)); d.wait(.3); S([(32, 32), (46, 32)], 1.2); d.wait(1.4)
    d.click(d.bar(198)); d.wait(.3); d.click(d.chip(GREEN)); d.right_click(d.chip(DARK))
    d.say('STYLE is back on SOLID. For the field, a [pattern]{gold}: `F3` puts them in the Drawer.', at=d.bin(5), box=SIDE); d.key('F3'); d.wait(1); d.click(d.bin(5)); d.wait(.6)
    d.say('Click the field ...', box=SIDE, tail=False); d.key('f'); d.click(p(30, 110)); d.wait(1.4)
    d.say('Too small? Undo, then `F8` *before* the click: FILL ADJUST.', box=SIDE, tail=False); d.key('ctrl+z'); d.key('F8'); d.wait(.4); d.click(p(30, 110)); d.wait(1.2)
    d.say('A box lies on the tiles. Drag its __far corner__ for the size ...', box=SIDE, tail=False); x, y = d.adjust(4); d.stroke([(x, y), (x + 60, y + 60)], 1.4); d.wait(.8)
    d.say('... the __round handle__ turns it. `Ctrl` goes in steps of 15 degrees.', box=SIDE, tail=False); x, y = d.adjust(5); d.stroke([(x, y), (x + 40, y + 20), (x + 70, y + 60)], 1.4); d.wait(.8)
    d.say('`Enter` keeps it. And `F8` again, so that the next fill is a plain one.', box=SIDE, tail=False); d.key('Return'); d.wait(.8); d.key('F8'); d.wait(1.4)
    d.say('A wall wants bricks. This one is 8 x 8 pixels: mark it with `M`, `Ctrl+B` makes it the *brush*.', at=p(98, 82), box=SIDE)
    d.key('F1'); d.key('m'); S([(90, 78), (97, 85)], 1); d.wait(.4); d.key('ctrl+b'); d.wait(.8)
    d.say('The original has done its work: `Delete`.', box=SIDE, tail=False); d.key('m'); d.key('Delete'); d.wait(.4); d.key('ctrl+d'); d.wait(.6)
    d.say('With a brush in hand the bucket has STYLE on BRUSH: it lays it in *tiles*.', at=d.tool('fill'), box=SIDE); d.key('f'); d.wait(.6); d.click(p(80, 90)); d.wait(1.6)
    d.say('`Ctrl+B` once more puts the brush away.', box=SIDE, tail=False); d.key('b'); d.key('ctrl+b'); d.wait(1.6)
    d.say('Bands, patterns, bricks: big areas need *one click each*.', box=TOP, tail=False); d.move(p(60, 122)); d.wait(3)
