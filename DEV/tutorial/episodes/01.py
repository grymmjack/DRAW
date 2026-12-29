"""EP01: what DRAW is for, in finished things: pixels, layers, moving colors, a mandala, old computers, animation, code."""
import math
from PIL import Image
TITLE = '01 - What is DRAW'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, PALE = 31, 0, 2, 22, 21, 11, 12
TOP = (380, 84)
SIDE = (1880, 520)
LEARN = ['Pixel art and layers', 'Colors that move', 'Old computers', 'Animation', 'Your art as a program']
NEXT = ['Get DRAW and start it', 'A tour of the window', 'Brush, Dot and Freehand']
COLORS = dict(K='#000000', G='#55ff55', D='#007800', L='#c0ffc0', W='#ffffff', E='#000000')
ART = """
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


def slime():
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
    for y, row in enumerate(ART):
        for x, c in enumerate(row):
            if c != '.' and (x, y) not in ((6, 8), (10, 8), (7, 8), (11, 8), (6, 9), (7, 9), (10, 9), (11, 9)): im.putpixel((x, y), tuple(bytes.fromhex(COLORS[c][1:])) + (255,))
            elif c != '.': im.putpixel((x, y), (0x55, 0xff, 0x55, 255))
    return im


def before(d):
    d.picture(slime(), 'slime')


def film(d):
    p = d.px
    d.move(p(8, 3)); d.wait(.3)
    d.say('[DRAW]{gold} is a program for pictures made of **pixels**.', box=TOP, tail=False); d.wait(1)
    d.key('d')
    for chip, dots in ((WHITE, ((6, 8), (10, 8))), (BLACK, ((7, 8), (6, 9), (7, 9), (11, 8), (10, 9), (11, 9)))):
        d.click(d.chip(chip))
        for q in dots: d.click(p(*q))
    d.wait(1.2)
    d.hush()
    with d.cut(): d.open_one('SAMPLES/Animals on Layers.png'); d.move((1100, 700))
    d.say('Pictures can have [layers]{gold}: up to 256 of them, each one shown or hidden with its eye.', at=(2130, 118), box=(1100, 200)); d.wait(.6)
    for i in (0, 1, 1, 0): d.click((2122, 118 + i * 60)); d.wait(.6)
    d.wait(.6)
    d.hush()
    with d.cut(): d.new_image('128'); d.key('b'); d.key(']'); d.click(d.chip(RED)); d.move(p(64, 40))
    d.say('One stroke, and symmetry does the rest.', box=TOP, tail=False); d.key('F7', 3); p = d.px
    curl = lambda r, a, n: [p(64 + (r + i * .55) * math.cos(a + i * .035), 64 + (r + i * .55) * math.sin(a + i * .035)) for i in range(n)]
    d.stroke(curl(8, .1, 80), 1.6); d.click(d.chip(GOLD)); d.stroke(curl(14, .5, 70), 1.4); d.click(d.chip(BLUE)); d.stroke(curl(26, .2, 50), 1.2); d.wait(1)
    d.hush()
    with d.cut(): d.key('F7')
    with d.cut(): d.open_one('SAMPLES/COLOR CYCLING/waterfall.draw'); d.move((1100, 1160))
    d.say('Colors can move. Nothing is drawn again here, only the palette turns.', box=TOP, tail=False); d.key('Shift_L+Tab'); d.wait(4); d.key('Shift_L+Tab')
    d.hush()
    with d.cut(): d.key('ctrl+n'); d.wait(1); d._dont_save(); d.click(d.field('TAB1'))
    d.say('Paint as for a C64, a Game Boy, an Amiga: with their sizes, pixels and colors.', box=(620, 84), tail=False); d.move((760, 700)); d.wait(1); d.wheel(False, 5, .5); d.wait(1); d.hush()
    with d.cut(): d.key('Escape')
    d.hush()
    with d.cut(): d.open_one('SAMPLES/ANIMSCENES/alien-attack/alien-attack.draw'); d.key('KP_Decimal'); d.wait(.6); d.key('h'); d.key('Home'); d.wait(.5); d.key('space', gap=.1)
    d.say('Animate: frames, a time line, sound.', box=(120, 100), tail=False); d.wait(6); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.5); d.open_one('SAMPLES/Ship.png'); d.hold('z'); d.key('5'); d.let_go('z')
    d.say('And save it as you need it: PNG, GIF, the files of old machines, or a program in **BASIC** that draws it.', box=(380, 84), tail=False); d.menu('file', 'EXPORT...'); d.wait(4); d.key('Escape'); d.wait(.6)
    d.say('DRAW is free and open source, for Windows, Linux and macOS. It is written in BASIC, too: in QB64-PE.', box=TOP, tail=False); d.wait(3)
    d.say('Come in!', box=TOP, tail=False); d.wait(3)
