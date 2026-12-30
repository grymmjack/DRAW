"""EP3.06: MIX (pigment) on the Brush, SMUDGE and LENGTH, GENERATE PIGMENT MIX, a landscape painted wet."""
import math
from PIL import Image, ImageDraw
TITLE = '3.06 - Mix paint like paint'
WHITE, BLACK, NAVY, BLUE, GREEN, DARK, RED, GOLD, YELLOW = 31, 0, 1, 2, 11, 10, 22, 21, 30
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Blue and yellow make green', 'The MIX brush', 'Only push the paint', 'A palette of mixtures', 'A hill, painted wet']
NEXT = ['Color cycling', 'Spray and see-through paint']
COLORS = dict(B='#0055c0', C='#1a7f9a', G='#3a9a50', L='#90c040', Y='#ffdd22', K='#000000')
ART = """
................
.BBBBB....YYYYY.
BBBBBBB..YYYYYYY
BBBBBBBCLYYYYYYY
BBBBBBBCLYYYYYYY
BBBBBBCGGLYYYYYY
BBBBBBCGGLYYYYYY
BBBBBCCGGLLYYYYY
BBBBBCCGGLLYYYYY
BBBBBBCGGLYYYYYY
BBBBBBCGGLYYYYYY
BBBBBBBCLYYYYYYY
BBBBBBBCLYYYYYYY
BBBBBBB..YYYYYYY
.BBBBB....YYYYY.
................""".split()


def fields():
    im = Image.new('RGBA', (128, 128), '#ffffff'); g = ImageDraw.Draw(im)
    for y in (10, 50, 90): g.rectangle((8, y, 59, y + 27), fill='#0055ff'); g.rectangle((60, y, 119, y + 27), fill='#ffff00')
    return im


def before(d):
    d.picture(fields(), 'paint'); d.key('b'); d.key('bracketright', 6); d.click(d.bar(26)); d.click(d.bar(33)); d.wait(.4)


def film(d):
    p = d.px
    d.move(p(100, 122))
    d.say('Blue paint and yellow paint make *green*. Every child knows that, but a computer makes gray.', box=TOP, tail=False); d.wait(2.4)
    d.say('A brush covers what lies under it. That is all.', box=TOP, tail=False); d.click(d.chip(BLUE)); d.stroke([p(20, 24), p(110, 24)], 2); d.wait(1)
    d.say('BRUSH > MIX COLORS (PIGMENT).', box=TOP, tail=False); d.menu('brush', 'MIX COLORS'); d.wait(1)
    d.say('The same stroke. Now it picks up what it crosses, and *mixes* it like wet paint.', box=TOP, tail=False); d.stroke([p(20, 58), p(112, 58)], 3); d.stroke([p(112, 70), p(20, 70)], 3); d.wait(1.6)
    d.say('And it stays wet for a while, even where there is no paint.', box=TOP, tail=False); d.stroke([p(30, 98), p(96, 98), p(100, 122), p(20, 122)], 3.4); d.wait(1.6)
    d.say('SMUDGE: how much of it is paint that was already there. On **100** you add nothing, you only *push*.', at=d.bar(143, .5), box=TOP); d.click(d.bar(143, 1)); d.wait(.6)
    for x in (50, 58, 66): d.stroke([p(x, 112), p(x + 6, 94), p(x + 2, 84)], 1.2)
    d.wait(1.2)
    d.say('LENGTH: how far it carries a color.', at=d.bar(144, .5), box=TOP); d.click(d.bar(144, .92)); d.stroke([p(30, 14), p(112, 16)], 2.4); d.wait(.8); d.click(d.bar(143, .5)); d.click(d.bar(144, .5)); d.wait(.6)
    with d.cut(): d.hush(); d.menu('brush', 'MIX COLORS'); d.new_image('128'); d.key('b'); d.right_click(d.chip(YELLOW)); d.click(d.chip(BLUE))
    d.say('The mixtures as a palette: blue in hand, yellow behind it. PALETTE > GENERATE PIGMENT MIX FG > BG.', box=TOP, tail=False); d.menu('palette', 'GENERATE PIGMENT'); d.wait(1.6)
    d.say('All the greens between them.', at=d.chip(3), box=(380, 1000)); d.wait(2)
    d.say('Now a hill. Flat colors first ...', box=TOP, tail=False)
    with d.fast(3):
        d.key('shift+r'); d.click(d.chip(0)); d.stroke([p(0, 0), p(127, 127)], .8)
        d.click(d.chip(2)); d.key('shift+c'); d.stroke([p(-10, 70), p(90, 190)], .8); d.click(d.chip(4)); d.stroke([p(50, 84), p(150, 190)], .8); d.click(d.chip(7)); d.stroke([p(88, 14), p(110, 36)], .8)
    d.wait(.6)
    d.say('... then MIX on, and light pulled down over the slopes.', box=TOP, tail=False); d.key('b'); d.menu('brush', 'MIX COLORS'); d.wait(.5); d.click(d.chip(6))
    for a in ((20, 72, 6, 100), (36, 70, 30, 104), (54, 74, 56, 106), (96, 86, 84, 116), (112, 88, 116, 118)): d.stroke([p(a[0], a[1]), p((a[0] + a[2]) / 2 + 4, (a[1] + a[3]) / 2), p(a[2], a[3])], 1.1)
    d.click(d.chip(1))
    for a in ((4, 124, 60, 118), (60, 122, 124, 124)): d.stroke([p(a[0], a[1]), p(a[2], a[3])], 1.2)
    d.click(d.chip(7)); d.stroke([p(90, 40), p(70, 48), p(30, 44)], 1.4); d.wait(1.6)
    d.say('MIX off, and the brush covers again.', at=d.bar(142), box=TOP); d.click(d.bar(142)); d.wait(1.6)
    d.say('Wet paint, that never dries on you. Mix *on* the canvas, not in a window.', box=TOP, tail=False); d.move(p(120, 60)); d.wait(3)
