"""EP4.11: CROP in and out, TRIM, RESIZE CANVAS, RESIZE IMAGE WITH CONTENT x2, Backspace / Delete on a layer."""
from PIL import Image
TITLE = '4.11 - Crop and resize'
WHITE, BLACK, NAVY, BLUE = 31, 0, 1, 2
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Cut the edges off', 'Trim in one click', 'A larger page', 'A larger picture', 'Fill or clear at once']
NEXT = ['Place a picture', 'EXPORT, one window for all']
COLORS = dict(K='#000000', G='#40a040', L='#80e060', D='#206030', W='#ffffff', R='#e04040')
ART = """
................
...KKKK..KKKK...
..KLWWLKKLWWLK..
..KLWKLGGLWKLK..
..KLLLLGGLLLLK..
.KGGGGGGGGGGGGK.
.KGGGGGGGGGGGGK.
.KGKGGGGGGGGKGK.
.KGGKKKKKKKKGGK.
.KDGGRRRRRRGGDK.
..KDGGGGGGGGDK..
.KKDDGGGGGGDDKK.
KGGKDDDDDDDDKGGK
KGGGKKKKKKKKGGGK
.KKKK......KKKK.
................""".split()


def frog():
    im = Image.new('RGBA', (16, 16))
    for y, r in enumerate(ART):
        for x, c in enumerate(r):
            if c != '.': im.putpixel((x, y), tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    big = Image.new('RGBA', (128, 128)); big.paste(im.resize((32, 32), 0), (70, 26)); return big


def before(d):
    d.layers(('BACK', Image.new('RGBA', (128, 128))), ('FROG', frog())); d.fit()


def film(d):
    p = d.px; w = d.win
    d.move(p(40, 110))
    d.say('A small frog on a page that is much too large, and off to one side.', box=TOP, tail=False); d.wait(2)
    d.say('IMAGE > CROP: a box with handles. What lies outside will go.', box=TOP, tail=False); d.menu('image', 'CROP'); d.wait(1.2); d.stroke([p(0, 0), p(56, 14)], 1.6); d.wait(.6); d.stroke([p(127, 127), p(116, 72)], 1.6); d.wait(1)
    d.say('The *arrow keys* move it by one pixel, `Shift` by ten. `Enter` cuts.', box=TOP, tail=False); d.key('Right', 3, .3); d.key('Left', 3, .3); d.wait(.8); d.key('Return'); d.wait(1.4); d.fit(); d.wait(1)
    d.say('Or let DRAW look for the edges: CROP again, and TRIM. Nothing but the frog.', box=TOP, tail=False); d.menu('image', 'CROP'); d.wait(1); d.click(d.bar(167)); d.wait(1.4)
    d.fit(); d.wait(1.2)
    d.say('A larger *page*: IMAGE > RESIZE CANVAS. The frog stays top left, the new room is right and below.', box=TOP, tail=False); d.menu('image', 'RESIZE CANVAS'); d.wait(1); d.key('ctrl+a'); d.type('48 x 48', 120); d.wait(.8); d.key('Return'); d.wait(1); d.fit(); d.wait(1.6)
    d.say('`V`, and into the middle with it.', box=SIDE, tail=False); d.click(d.layer('FROG')); d.key('v'); d.stroke([d.px(14, 14), d.px(22, 22)], 1.2); d.key('Return'); d.wait(1)
    d.say('A larger *picture* is something else: IMAGE > RESIZE IMAGE WITH CONTENT. X2, and every pixel becomes four.', box=TOP, tail=False); d.menu('image', 'RESIZE IMAGE'); d.wait(1.6); d.click(w('X2')); d.wait(1.6); d.click(w('OK')); d.wait(1.6); d.fit(); d.wait(1.2)
    d.say('The empty layer behind him: `Backspace` fills it with the left color, `Shift+Backspace` with the right one.', at=d.layer('BACK'), box=(1180, 560)); d.click(d.layer('BACK')); d.click(d.chip(NAVY)); d.right_click(d.chip(BLUE)); d.key('BackSpace'); d.wait(1.6); d.key('shift+BackSpace'); d.wait(1.6)
    d.say('`Delete` clears it. And `Ctrl+Z` brings back whatever you like, even the size.', box=TOP, tail=False); d.key('Delete'); d.wait(1.4); d.key('ctrl+z'); d.wait(1.4)
    d.say('Page or picture: ask yourself *which one* should grow.', box=TOP, tail=False); d.key('b'); d.move(d.px(4, 90)); d.wait(3)
