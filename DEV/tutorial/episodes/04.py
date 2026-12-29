"""EP04: the Brush, the Dot, their size and shape, straight lines, Pixel Perfect; a 16 x 16 slime."""
import math
TITLE = '04 - Brush, Dot and Freehand'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, DARK, PALE = 31, 0, 2, 22, 21, 11, 10, 12
TOP = (480, 98)  # a bubble over the canvas, beside the toolbox
SIDE = (1420, 400)  # one beside the canvas

SLIME = """
................
................
......KKKK......
....KKGGGGKK....
...KGGLLGGGGK...
..KGGLLGGGGGGK..
..KGLLGGGGGGGK..
.KGGLGGGGGGGGGK.
.KGGGGWEGGWEGGK.
.KGGGGEEGGEEGGK.
.KGGGGGGGGGGGGK.
.KDGGGGGGGGGGDK.
.KDDGGGGGGGGDDK.
..KKDDDDDDDDKK..
....KKKKKKKK....
................""".split()


def runs(letter):
    for y, row in enumerate(SLIME):
        x = 0
        while x < 16:
            if row[x] == letter:
                e = x
                while e < 15 and row[e + 1] == letter: e += 1
                yield x, e, y
                x = e
            x += 1


def before(d):
    d.new_image('128')


def film(d):
    p = d.px
    wave = lambda x0, x1, y, h, n: [p(x0 + (x1 - x0) * i / 60, y + h * math.sin(i / 60 * n * 2 * math.pi)) for i in range(61)]
    d.move(p(64, 40))
    d.say('Drawing by hand: the BRUSH and the DOT. The two tools you will use the most.', at=d.tool('brush'), box=TOP); d.wait(2)

    d.say('Press B for the Brush. Hold the left button and drag.', at=d.tool('brush'), box=TOP)
    d.key('b'); d.stroke(wave(8, 72, 16, 6, 1.5)); d.wait(.6)

    d.say('Colors: click one in the palette to paint with it. That is your FOREGROUND color.', at=d.chip(RED), box=(560, 820))
    d.click(d.chip(RED)); d.stroke(wave(8, 72, 32, 5, 2)); d.wait(.4)
    d.say('Right-click one for the BACKGROUND color. Then the right button paints with that.', at=d.chip(BLUE), box=(560, 820))
    d.right_click(d.chip(BLUE)); d.stroke(wave(8, 72, 44, 5, 2), button=3); d.wait(.6)

    d.say('[ and ] make the brush smaller and larger, from 1 to 50 pixels.', at=p(76, 60), box=SIDE)
    d.move(p(12, 60)); d.key(']', 4); d.stroke([p(12, 60), p(70, 60)]); d.key(']', 4); d.stroke([p(12, 76), p(66, 76)]); d.wait(.4)
    d.say('The \\ key: square or round.', at=p(118, 60), box=SIDE)
    d.click(p(90, 60)); d.move(p(112, 60)); d.key('\\'); d.click(p(112, 60)); d.wait(.6)
    d.say('The outline shows what the brush will cover. The ` key hides it, and brings it back.', at=p(122, 90), box=SIDE)
    d.move(p(100, 92)); d.wait(.6); d.key('`'); d.move(p(114, 88)); d.wait(.6); d.key('`'); d.move(p(100, 92)); d.wait(.4)
    d.say('Four sizes are a click away, in the Organizer.', at=(218, 634), box=(480, 700))
    d.click((218, 634)); d.wait(.5)

    d.say('Press D for the Dot: one click, one stamp of the brush.', at=d.tool('dot'), box=TOP)
    d.key('d')
    for x in range(8, 41, 8): d.click(p(x, 92))
    d.wait(.5)

    d.say('Hold Shift while you drag: the line stays level, or upright.', at=p(76, 104), box=SIDE)
    d.key('b'); d.click(d.chip(GOLD)); d.move(p(8, 104)); d.hold('Shift_L'); d.stroke([p(8, 104), p(24, 106), p(44, 103), p(72, 107)]); d.let_go('Shift_L'); d.wait(.4)
    d.say('Shift + right-click: a straight line from where you were to here.', at=p(76, 120), box=SIDE)
    d.click(p(8, 114))
    for q in ((30, 122), (52, 113), (72, 122)): d.move(p(*q)); d.hold('Shift_L'); d.right_click(p(*q)); d.let_go('Shift_L')
    d.wait(.6)

    arc = lambda y: [p(84 + 17 * (1 - math.cos(i / 50 * math.pi)), y - 13 * math.sin(i / 50 * math.pi)) for i in range(51)]
    d.click(d.chip(WHITE)); d.hush()
    beside = lambda x, y: (p(x, y)[0] + 200, p(x, y)[1] - 60)  # (in a close-up a bubble keeps its distance to what it points at)
    with d.near(p(101, 30), 3):
        d.say('A thin curve by hand has steps with corners in them.', at=p(119, 20), box=beside(119, 20)); d.stroke(arc(24), 1.8); d.wait(1.2)
        d.say('F6 is PIXEL PERFECT: DRAW takes those corners out as you go.', at=p(119, 40), box=beside(119, 40))
        d.key('F6'); d.stroke(arc(44), 1.8); d.wait(1.8); d.hush()

    d.say('Now a small sprite. Ctrl+N, and double-click the 16 x 16 tile.', at=p(64, 64), box=TOP)
    d.new_image('16')
    d.say('The outline first: Brush, 1 pixel, black.', at=p(14, 7), box=SIDE); d.click(d.chip(BLACK))
    path = [(6, 2), (9, 2), (10, 3), (11, 3), (13, 5), (13, 6), (14, 7), (14, 12), (13, 13), (12, 13), (11, 14), (4, 14), (3, 13), (2, 13), (1, 12), (1, 7), (2, 6), (2, 5), (4, 3), (5, 3), (6, 2)]
    d.stroke([p(*q) for q in path], 5); d.wait(.4)
    d.say('Then the colors, a row at a time. (Here four times as fast.)', at=p(13, 8), box=SIDE); d.click(d.chip(GREEN))
    with d.fast(4):
        for x, e, y in runs('G'): d.stroke([p(x, y), p(e, y)], .35)
        d.click(d.chip(DARK))
        for x, e, y in runs('D'): d.stroke([p(x, y), p(e, y)], .35)
    d.say('And the Dot for what is small: the shine and the eyes.', at=p(11, 8), box=SIDE); d.key('d')
    with d.fast(2):
        for color, letter in ((PALE, 'L'), (WHITE, 'W'), (BLACK, 'E')):
            d.click(d.chip(color))
            for x, e, y in runs(letter):
                for i in range(x, e + 1): d.click(p(i, y))
    d.wait(.4)
    d.say('Your first sprite. Save it with Ctrl+S, so you can go on with it later.\nNext: lines, rectangles and ellipses.', at=p(13, 5), box=SIDE); d.move(p(15, 14)); d.wait(4)
