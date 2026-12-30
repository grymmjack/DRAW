"""EP4.01: the magic wand: one color, Shift adds, Alt takes away, TOLERANCE, CONTIGUOUS off, a team color, hold E to clear a background."""
from PIL import Image
TITLE = '4.01 - The magic wand'
WHITE, NAVY, BLUE, GREEN, DARK = 31, 1, 2, 11, 10
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Select by color', 'Add and take away', 'How close is close', 'A color everywhere', 'Erase with one click']
NEXT = ['Soft edges and outlines', 'Selecting, boxes and lassos']
COLORS = dict(Y='#ffff55', W='#ffffff', B='#a85400', D='#5a2c00', L='#ffaa00')
ART = """
...........Y....
.......Y..YYY...
...........Y....
.........W......
........WWW..Y..
.........W......
........BB......
.......BLB...Y..
......BLB...YYY.
.....BLB.....Y..
....BLB.........
...BLB..........
..DLB...........
.DDB............
.DD.............
................""".split()
HERO = """
.....KKKKKK.....
....KRRRRRRK....
...KRRRRRRRRK...
...KDDDDDDDDK...
...KSSSSSSSSK...
...KSKSSSKSSK...
...KSSSSSSSSK...
....KSSKKSSK....
...KKKSSSSKKK...
..KRRRKKKKRRRK..
.KRRKRRRRRRKRRK.
.KSSKRRDDRRKSSK.
..KKKDDDDDDKKK..
...KBBBKKBBBK...
...KBBK..KBBK...
...KKKK..KKKK...""".split()


def team():
    C = dict(K='#000000', R='#fe4746', D='#c20000', S='#efbbbb', B='#292929'); im = Image.new('RGBA', (96, 48), '#4c4c4c')
    one = Image.new('RGBA', (16, 16))
    for y, r in enumerate(HERO):
        for x, c in enumerate(r):
            if c != '.': one.putpixel((x, y), tuple(int(C[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    big = one.resize((32, 32), 0)
    for n in range(3): im.paste(big, (32 * n, 8), big)
    return im


def before(d):
    d.picture(team(), 'team'); d.click(d.chip(BLUE))


def film(d):
    q = lambda n, c, r: d.px(32 * n + 2 * c + 1, 8 + 2 * r + 1)
    def more(key, at): d.hold(key); d.click(at); d.let_go(key); d.wait(.4)
    d.move(d.px(48, 44))
    d.say('Three players, all in red. That is no match. The *magic wand* finds things by their color.', box=TOP, tail=False); d.wait(2)
    d.say('`W`, and a click on his shirt: the red that hangs together is selected.', at=d.tool('wand'), box=(380, 420)); d.key('w'); d.click(q(1, 7, 10)); d.wait(1.8)
    d.say('The sleeve is red, too, but a black line lies between. `Shift`+click adds it.', box=SIDE, tail=False); more('Shift_L', q(1, 4, 9)); more('Shift_L', q(1, 11, 9)); d.wait(1.2)
    d.say('`Alt`+click takes something away again.', box=SIDE, tail=False); more('Alt_L', q(1, 11, 9)); d.wait(1.2); more('Shift_L', q(1, 11, 9)); d.wait(.6)
    d.say('Only *one* red so far. TOLERANCE lets the darker shade in: how far a color may be from the one you click.', at=d.bar(7), box=TOP); d.click(d.bar(7, .3)); d.wait(1); d.click(q(1, 7, 10)); more('Shift_L', q(1, 4, 9)); more('Shift_L', q(1, 11, 9)); more('Shift_L', q(1, 7, 2)); d.wait(1.6)
    d.say('`Backspace` fills it with your color. Number two plays for the *blues*.', box=SIDE, tail=False); d.key('BackSpace'); d.wait(1.4)
    with d.fast(2):
        d.click(d.chip(DARK))
        d.click(q(2, 7, 10))
        for c, r in ((4, 9), (11, 9), (7, 2)): more('Shift_L', q(2, c, r))
        d.key('BackSpace'); d.wait(.6)
    d.say('And number three is green.', box=SIDE, tail=False); d.key('ctrl+d'); d.wait(1.6)
    d.say('CONTIGUOUS off: the color *everywhere* on the layer. One click, three faces.', at=d.bar(8), box=TOP); d.click(d.bar(8)); d.wait(.6); d.click(q(0, 7, 4)); d.wait(2.2); d.click(d.bar(8)); d.key('ctrl+d'); d.wait(.6)
    d.say('The gray behind them has to go. __Hold__ `E`, click it, and it is clear. No selection, no eraser.', box=SIDE, tail=False); d.hold('e'); d.click(d.px(48, 3)); d.let_go('e'); d.wait(2)
    d.say('Hold `F` and click works the same way: it *fills*.', box=SIDE, tail=False); d.click(d.chip(29)); d.hold('f'); d.click(d.px(48, 3)); d.let_go('f'); d.wait(1.6); d.key('ctrl+z'); d.wait(1)
    d.say('Three teams from one drawing. Do you still need to color inside of lines?', box=SIDE, tail=False); d.move(d.px(48, 44)); d.wait(3)
