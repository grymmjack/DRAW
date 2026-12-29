"""EP4.02: FROM CURRENT LAYER, STROKE SELECTION, GROW for a sticker's rim, FEATHER for a soft shadow, SHAPE SIZE."""
from PIL import Image, ImageDraw
TITLE = '4.02 - Soft edges and outlines'
WHITE, BLACK, DARK, SAND = 31, 0, 18, 29
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Select what is drawn', 'An outline in one go', 'Grow it, a sticker rim', 'A soft edge', 'A box of exact size']
NEXT = ['Blend modes, shadow and light', 'Shadow, glow and other effects']
COLORS = dict(W='#ffffff', K='#000000', R='#d02828', D='#8c1818', L='#ff8070', G='#40a040')
ART = """
......WWWWWW....
....WWWKKKWW....
...WWKKKGGKW....
..WWKKKKGKKWWW..
.WWKRRRKKRRRKWW.
.WKRLLRRRRRRRKW.
.WKRLRRRRRRRRKW.
.WKRLRRRRRRRDKW.
.WKRRRRRRRRRDKW.
.WKRRRRRRRRRDKW.
.WWKRRRRRRRDKWW.
..WKRRRRRRDDKW..
..WWKRRRRDDKWW..
...WWKKKKKKWW...
....WWWWWWWW....
................""".split()


def apple():
    im = Image.new('RGBA', (64, 64)); g = ImageDraw.Draw(im)
    g.ellipse((15, 18, 37, 44), fill='#d02828'); g.ellipse((26, 18, 48, 44), fill='#d02828'); g.ellipse((19, 24, 44, 49), fill='#d02828')
    g.pieslice((26, 18, 48, 47), 300, 80, fill='#8c1818'); g.ellipse((24, 18, 44, 45), fill='#d02828'); g.ellipse((20, 22, 25, 31), fill='#ff8070')
    g.line((32, 20, 33, 12), fill='#5a2c00', width=2); g.ellipse((34, 10, 44, 15), fill='#40a040')
    return im


def before(d):
    d.picture(apple(), 'apple'); d.click(d.chip(BLACK)); d.right_click(d.chip(WHITE)); d.key('m')


def film(d):
    p = d.px; w = d.win; b = d.bar
    d.move(p(58, 58))
    d.say('An apple, and nothing round it. Let us make a *sticker* of it.', box=TOP, tail=False); d.wait(2)
    d.say('SELECT > FROM CURRENT LAYER: exactly what is drawn, not a pixel more.', box=TOP, tail=False); d.menu('select', 'FROM CURRENT'); d.wait(1.8)
    d.say('EDIT > STROKE SELECTION draws a line along it.', box=TOP, tail=False); d.menu('edit', 'STROKE SEL'); d.wait(2)
    d.say('OUTSIDE, INSIDE or ON the edge. You see it at once.', at=w('WHERE_1'), box=TOP)
    for k in ('WHERE_1', 'WHERE_2', 'WHERE_0'): d.click(w(k)); d.wait(1.2)
    d.say('One pixel, in the left color. OK.', at=w('OK'), box=TOP); d.number('N_WIDTH', 1); d.wait(1); d.click(w('OK')); d.wait(1.4)
    d.say('Now the white rim. The selection has to *grow*: AMOUNT on 4, then GROW.', at=b(18), box=TOP); d.move(b(18)); d.wheel(True, 3, .3); d.wait(.6); d.click(b(19)); d.wait(1.8)
    d.say('A new layer, `Ctrl+PgDn` puts it under the apple, and `Shift+Backspace` fills with the right color.', at=d.layer(''), box=(1180, 420)); d.key('ctrl+shift+n'); d.wait(.6); d.key('ctrl+Next'); d.wait(.8); d.key('shift+BackSpace'); d.wait(1.8)
    d.say('And a shadow. FEATHER makes the edge of a selection *soft*.', at=b(5), box=TOP); d.key('ctrl+d'); d.key('ctrl+shift+n'); d.wait(.5); d.key('ctrl+Next'); d.wait(.3); d.click(b(5, .1)); d.wait(1)
    d.say('An ellipse at its foot, `Backspace`. No hard line.', box=SIDE, tail=False); d.click(d.tool('marquee-ellipse')); d.wait(.4); d.stroke([p(12, 48), p(54, 60)], 1.2); d.wait(.8); d.key('BackSpace'); d.wait(.8); d.key('ctrl+d'); d.wait(1.4)
    d.say('FEATHER back to 0: a middle-click. For pixel art you want hard edges.', at=b(5), box=TOP); d.click(b(5), 2); d.wait(1.4)
    d.say('One more: SHAPE on SIZE. Now every drag gives a box of *exactly* that size.', at=b(13), box=TOP); d.key('m'); d.wait(.3); d.click(b(13)); d.wait(.8); d.stroke([p(4, 4), p(20, 12), p(8, 8)], 1.6); d.wait(1.6); d.key('ctrl+d'); d.click(b(11)); d.wait(.6)
    d.say('A line, a rim, a shadow: three times *the same* selection.', box=SIDE, tail=False); d.key('b'); d.move(p(60, 60)); d.wait(3)
