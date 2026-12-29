"""EP07: two colors in hand, swapping them, painting with nothing, a palette with names, the picker, the strip; a ball."""
TITLE = '07 - Colors and the palette strip'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, DARK, PALE = 31, 0, 2, 22, 21, 11, 10, 12
TOP = (380, 84)
SIDE = (1880, 520)
LOW = (700, 1130)  # over the palette strip
LEARN = ['Two colors in hand', 'Swap them', 'Erase with any tool', 'Find a color by name', 'A bigger strip']
NEXT = ['Any color you want', 'Choose a palette', 'Palette Ops']
COLORS = dict(G='#55ff55', D='#007800', L='#c0ffc0', K='#000000')
ART = """
................
.....KKKKKK.....
...KKGGGGGGKK...
..KGGLLGGGGGGK..
..KGLLLLGGGGGK..
.KGGLLLLGGGGGDK.
.KGGGLLGGGGGGDK.
.KGGGGGGGGGGGDK.
.KGGGGGGGGGGDDK.
.KGGGGGGGGGGDDK.
.KGGGGGGGGGDDDK.
..KGGGGGGDDDDK..
..KDGGDDDDDDDK..
...KKDDDDDDKK...
.....KKKKKK.....
................""".split()


def before(d):
    d.new_image('128')


def film(d):
    p = d.px
    line = lambda x0, x1, y: [p(x0, y), p(x1, y)]
    def disc(chip, x, y, r):
        d.click(d.chip(chip)); d.stroke([p(x, y), p(x + r, y + r)], .8, holding=('Control_L', 'Shift_L'))
    d.move(p(64, 40)); d.key('b'); d.key(']', 2)
    d.say('You always have [two]{gold} colors in hand: one for each mouse button.', box=TOP, tail=False); d.wait(1.4)
    d.say('*Click* in the strip: the ==foreground==. *Right*-click: the ==background==.', at=d.chip(RED), box=LOW)
    d.click(d.chip(RED)); d.wait(.3); d.right_click(d.chip(BLUE)); d.wait(.5)
    d.say('Here they are, in the status bar.', at=d.swatch(), box=(380, 1130)); d.wait(1)
    d.say('The *left* button paints with one, the *right* one with the other.', box=SIDE, tail=False)
    d.stroke(line(8, 50, 12)); d.stroke(line(8, 50, 20), button=3); d.wait(.4)
    d.say('`X` swaps them.', at=d.swatch(), box=(380, 1130)); d.key('x'); d.wait(.6); d.stroke(line(8, 50, 28)); d.stroke(line(8, 50, 36), button=3); d.wait(.5)

    d.say('A ball takes three greens: a dark one, a middle one, a pale one.', box=SIDE, tail=False); d.key('Shift_L+c')
    disc(DARK, 74, 78, 34); disc(GREEN, 70, 74, 27); disc(PALE, 61, 64, 7); d.wait(.6)

    d.say('And now the odd one: the *transparent* color. Click it, and you paint with **nothing**.', at=d.clear_chip(), box=(380, 1130)); d.click(d.clear_chip()); d.wait(.5)
    d.say('That erases, with [any]{gold} tool. The Ellipse punches a hole ...', box=SIDE, tail=False); d.stroke([p(84, 88), p(94, 98)], .9, holding=('Control_L', 'Shift_L')); d.wait(.7)
    d.say('... and the Brush is an eraser.', box=SIDE, tail=False); d.key('b'); d.stroke(line(20, 42, 20)); d.stroke(line(20, 42, 28)); d.wait(.5)
    d.say('Any color of the strip, and it paints again.', at=d.chip(GOLD), box=LOW); d.click(d.chip(GOLD)); d.stroke(line(8, 30, 48)); d.wait(.4)
    d.say('*Right*-click the transparent color, and only the right button erases. Draw with one, erase with the other!', at=d.clear_chip(), box=(380, 1130))
    d.right_click(d.clear_chip()); d.stroke(line(8, 50, 116)); d.stroke(line(18, 28, 116), button=3); d.stroke(line(36, 42, 116), button=3); d.wait(.8)

    d.say('This is the name of your palette. Click it for the list of all of them.', at=d.palette_name(), box=(1500, 1000)); d.click(d.palette_name()); d.wait(1.2)
    d.say('The first one: 256 colors that have *names*.', at=(1560, 68), box=(500, 300)); d.click((1560, 68)); d.wait(1.2)
    d.say('Click the foreground color in the status bar: the whole palette, large.', at=d.swatch(), box=(380, 84)); d.click(d.swatch()); d.wait(1.2)
    d.say('Just type: `blue`. Only the blues stay large. Click the one you like.', box=(380, 84), tail=False); d.type('blue', 220); d.wait(1); d.click((1247, 725)); d.wait(.7); d.stroke(line(56, 110, 28)); d.wait(.5)
    d.say('Many colors? The wheel over the strip rolls it. With `Shift`: 32 at a time.', at=d.chip(20), box=LOW); d.move(d.chip(20)); d.wheel(False, 12); d.wait(.3); d.hold('Shift_L'); d.wheel(False, 3, .4); d.let_go('Shift_L'); d.wait(.6); d.wheel(True, 60, .03)
    d.say('Two colors, `X`, and the transparent one. That is most of it.', box=SIDE, tail=False); d.move(p(120, 60)); d.wait(3)
