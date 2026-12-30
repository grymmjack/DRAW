"""EP12: box, paint only inside, the outline moved, add / take away / keep both, ellipse, lasso, polygon, inverse, reselect."""
import math
from PIL import Image, ImageDraw
TITLE = '12 - Selecting, boxes and lassos'
RED, GOLD, BLUE, DARK = 22, 21, 2, 0
TOP = (380, 84)
SIDE = (1880, 520)
LEARN = ['Box, ellipse, lasso', 'Paint only inside', 'Move the outline', 'Add and take away', 'Turn it round, bring it back']
NEXT = ['Copy, cut and paste', 'Layers, the basics']
COLORS = dict(K='#000000', G='#55ff55', D='#00a800', W='#ffffff')
ART = """
WW.WW.WW.WW.WW.W
W..............W
......KKKK......
W...KKGGGGKK...W
W..KGGGGGGDGK..W
..KGGGGGGDGGGK..
W.KGGDGGDGGGGK.W
W.KGGGDDGGGDGK.W
..KGGGGDGGDGGK..
W.KGGGGDDDGGGK.W
W..KGGGDGGGGK..W
....KGGDGGGK....
W....KKDKKK....W
W......D.......W
...............W
W.WW.WW.WW.WW.WW""".split()
LEAF = (88, 34)  # the middle of the leaf that is cut out


def leaf(d, cx, cy, r, turn, light, dark):
    a = math.radians(turn); ux, uy = math.cos(a), math.sin(a)
    side = lambda s: [(cx + ux * t * r + -uy * s * r * .48 * math.cos(t * math.pi / 2) ** .8, cy + uy * t * r + ux * s * r * .48 * math.cos(t * math.pi / 2) ** .8) for t in [i / 12 for i in range(-12, 13)]]
    d.polygon(side(1) + side(-1)[::-1], fill=light, outline=dark)
    d.line((cx - ux * r * 1.3, cy - uy * r * 1.3, cx + ux * r * .8, cy + uy * r * .8), fill=dark)
    for t in (-.45, -.05, .35):
        for s in (1, -1): d.line((cx + ux * t * r, cy + uy * t * r, cx + ux * (t + .3) * r - uy * s * r * .28, cy + uy * (t + .3) * r + ux * s * r * .28), fill=dark)


def branch():
    im = Image.new('RGBA', (128, 96), '#c0ffc0'); d = ImageDraw.Draw(im)
    d.line((0, 88, 40, 66, 84, 60, 127, 40), fill='#783c00', width=3)
    for x, y, r, t in ((22, 52, 17, -110), (50, 40, 18, -80), (30, 82, 15, 60), (64, 80, 16, 70), (108, 72, 18, 60)): leaf(d, x, y, r, t, '#55ff55', '#00a800')
    leaf(d, *LEAF, 21, -70, '#ffec55', '#a85400')
    return im


def before(d):
    d.new_image('128'); d.picture(branch(), 'branch')


def film(d):
    p = d.px; drag = lambda a, b, s=1.1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(64, 48))
    d.say('Only a *part* of your picture? Select it first.', box=TOP, tail=False); d.wait(1.6)
    d.say('`M`, and drag a box. The moving outline is the [SELECTION]{gold}.', at=d.tool('marquee'), box=TOP); d.key('m'); drag((14, 18), (60, 60)); d.wait(1)
    d.say('Now paint right across it. The paint stays **inside**.', box=SIDE, tail=False)
    d.key('b'); d.key(']', 6, .12); d.click(d.chip(RED)); d.stroke([p(4, 30), p(74, 26), p(4, 42), p(74, 48)], 2); d.wait(1); d.key('ctrl+z'); d.wait(.5)
    d.say('`M` again. Drag *inside* the box: the outline moves, the picture does not.', box=SIDE, tail=False); d.key('m'); drag((38, 40), (52, 34)); d.wait(.5)
    d.say('The arrow keys move it by one pixel, with `Shift` by ten.', box=SIDE, tail=False); d.key('Down', 5, .12); d.key('shift+Right', 2, .4); d.wait(.6)

    d.say('__Hold__ `Shift` and drag: a second box is added.', box=SIDE, tail=False); d.hold('Shift_L'); drag((100, 50), (118, 84)); d.let_go('Shift_L'); d.wait(.6)
    d.say('__Hold__ `Alt`: a piece is taken away.', box=SIDE, tail=False); d.hold('Alt_L'); drag((62, 34), (76, 50)); d.let_go('Alt_L'); d.wait(.6)
    d.say('`Shift+Alt`: only what *both* have is left.', box=SIDE, tail=False); d.hold('Shift_L'); d.hold('Alt_L'); drag((40, 10), (106, 70)); d.let_go('Alt_L'); d.let_go('Shift_L'); d.wait(1)
    d.say('`Ctrl+D`: nothing is selected any more.', box=SIDE, tail=False); d.key('ctrl+d'); d.wait(.9)

    d.say('Not everything is a box. Beside it in the toolbox: an ellipse ...', at=d.tool('marquee-ellipse'), box=TOP); d.click(d.tool('marquee-ellipse')); drag((32, 20), (70, 60)); d.wait(.8); d.key('ctrl+d')
    d.say('... a polygon, corner after corner. Click the first one again, and it is closed.', at=d.tool('marquee-poly'), box=TOP); d.click(d.tool('marquee-poly'))
    for q in ((14, 72), (34, 62), (48, 78), (30, 94), (14, 72)): d.click(p(*q)); d.wait(.15)
    d.wait(1); d.key('ctrl+d'); d.wait(.3)
    d.say('... and the *lasso*: draw round what you want.', at=d.tool('marquee-free'), box=TOP); d.click(d.tool('marquee-free'))
    a = math.radians(-70); ux, uy = math.cos(a), math.sin(a); at = lambda t, s: p(LEAF[0] + ux * t - uy * s, LEAF[1] + uy * t + ux * s)
    d.stroke([at(24 * math.cos(w), 13 * math.sin(w)) for w in [math.pi + i / 40 * 2 * math.pi for i in range(41)]], 3.2); d.wait(1)

    d.say('`Ctrl+Shift+I` turns it round: everything *but* the leaf.', box=SIDE, tail=False); d.key('ctrl+shift+i'); d.wait(1.4)
    d.say('`Backspace` fills the selection with your color.', box=SIDE, tail=False); d.click(d.chip(DARK)); d.key('BackSpace'); d.wait(1.6)
    d.say('Too much? `Ctrl+Z`. The selection is still there. A blue one!', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(.6); d.click(d.chip(BLUE)); d.key('BackSpace'); d.wait(1)
    d.say('`Ctrl+D` ends it. You still needed it? `Ctrl+Alt+D` brings the last one back.', box=SIDE, tail=False); d.key('ctrl+d'); d.wait(1.4); d.key('ctrl+alt+d'); d.wait(1.6)
    d.say('`Ctrl+H` only hides the moving line, the selection still works. `Ctrl+H` again shows it.', box=SIDE, tail=False); d.key('ctrl+h'); d.wait(1.4); d.key('ctrl+h'); d.wait(1)
    d.say('`M` for a box, `Shift` adds, `Alt` takes away, `Ctrl+D` ends it.', box=SIDE, tail=False); d.key('ctrl+d'); d.move(p(118, 86)); d.wait(3)
