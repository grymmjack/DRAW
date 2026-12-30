"""EP3.05: the 3D COLOR SPACE panel: OKLAB as a solid, turned, picked from, cut at one lightness; four flowers of one lightness, the gray view."""
from PIL import Image, ImageDraw
TITLE = '3.05 - Colors in 3D'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 900)
LEARN = ['Every color as one solid', 'Turn it, pick from it', 'Cut it open', 'Four hues, equally light', 'Check it in gray']
NEXT = ['Mix paint like paint', 'Ramps and color schemes']
COLORS = dict(R='#e08a8a', Y='#b8a850', G='#70b880', B='#80a8e0', K='#000000', W='#ffffff', S='#207030')
ART = """
................
..RRR.....YYY...
.RRRRR...YYYYY..
.RRWRR...YYWYY..
.RRRRR...YYYYY..
..RRR.....YYY...
...S.......S....
...S.......S....
..GGG.....BBB...
.GGGGG...BBBBB..
.GGWGG...BBWBB..
.GGGGG...BBBBB..
..GGG.....BBB...
...S.......S....
...S.......S....
...S.......S....""".split()


def garden():
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im)
    for i in range(4):
        x = 16 + 27 * i; y = 52 - 8 * (i % 2)
        g.line((x, y, x, 118), fill='#005500', width=2); g.ellipse((x - 9, 88, x - 1, 94), fill='#00aa00'); g.ellipse((x + 2, 96, x + 10, 102), fill='#00aa00')
        for dx, dy in ((0, -9), (9, 0), (0, 9), (-9, 0)): g.ellipse((x + dx - 6, y + dy - 6, x + dx + 6, y + dy + 6), fill='#ffffff', outline='#000000')
        g.ellipse((x - 4, y - 4, x + 4, y + 4), fill='#ffff55', outline='#000000')
    return im


def before(d):
    d.picture(garden(), 'garden')


def film(d):
    p = d.px; c = d.panel; s = d.solid
    d.move(p(64, 110))
    d.say('A palette is a row. A color window is a square. All colors together are a *solid*.', box=TOP, tail=False); d.wait(2)
    d.say('VIEW > PANELS > 3D COLOR SPACE.', box=TOP, tail=False); d.menu('view', 'PANELS', '3D COLOR'); d.wait(1.5)
    d.click(c('SP0')); d.wait(.3); d.click(c('SLICE')); d.wait(.5); d.say('Black at the bottom, white on top, and round them every color your screen has.', at=s(.5, .4), box=TOP); d.wait(1.5)
    d.say('The **right** button turns it. The wheel goes nearer.', at=s(.5, .4), box=TOP); d.stroke([s(.3, .4), s(.75, .45), s(.5, .3)], 3, button=3); d.wait(1)
    d.say('A click takes a color.', at=s(.5, .4), box=TOP); d.click(s(.5, .4)); d.wait(1)
    d.say('OKLAB is sorted for the *eye*. The others hold the same colors, sorted for machines. RGB is a plain cube.', at=c('SP3'), box=TOP)
    for k in ('SP1', 'SP2', 'SP3'): d.click(c(k)); d.wait(1.1)
    d.click(c('SP0')); d.wait(.6)
    d.say('CLOUD: dots, so that you can look *inside*.', at=c('CLOUD'), box=TOP); d.click(c('CLOUD')); d.wait(.6); d.stroke([s(.3, .4), s(.7, .4)], 2, button=3); d.wait(.8); d.click(c('SOLID')); d.wait(.6)
    d.say('SLICE cuts it open. On the cut lie all colors that are *equally light*.', at=c('CUT'), box=TOP); d.click(c('SLICE')); d.wait(.6); d.stroke([c('CUT', .84), c('CUT', .5), c('CUT', .75)], 2.4); d.wait(1)
    d.stroke([s(.5, .3), s(.5, .6)], 1.4, button=3); d.wait(1)
    d.say('Take four colors from this one cut, a flower each.', at=s(.4, .45), box=TOP)
    for i, (u, v) in enumerate(((.46, .43), (.62, .24), (.24, .34), (.6, .35))):
        with d.fast(2 if i else 1):
            d.click(s(u, v)); d.wait(.6); d.key('f'); x, y = 16 + 27 * i, 52 - 8 * (i % 2)
            for a, b in ((0, -9), (9, 0), (0, 9), (-9, 0)): d.click(p(x + a, y + b)); d.wait(.1)
    d.wait(1.4)
    d.say('Four hues, and none of them pushes itself forward. Is it true? `Ctrl+Alt+Shift+G` shows the picture in gray ...', box=TOP, tail=False); d.wait(.6); d.key('ctrl+alt+shift+g'); d.wait(2.4)
    d.say('... and the four are nearly the *same* gray. The same keys again bring the color back.', box=TOP, tail=False); d.wait(1.6); d.key('ctrl+alt+shift+g'); d.wait(1.6)
    d.say('Same lightness, other hue: the quiet way to a colorful picture.', box=TOP, tail=False); d.key('b'); d.move(p(64, 122)); d.wait(3)
