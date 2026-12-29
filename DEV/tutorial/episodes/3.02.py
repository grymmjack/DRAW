"""EP3.02: GENERATE OKLCH RAMP and GOLDEN RATIO COLORS from the foreground, SRGB against OKLAB in a banded fill."""
from PIL import Image, ImageDraw
TITLE = '3.02 - Ramps and color schemes'
WHITE, BLACK, GOLD, NAVY, TEAL, RED, GREEN = 31, 0, 21, 1, 7, 22, 11
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['A ramp from one color', 'Shade a ball with it', 'A scheme of four colors', 'Better gradients', 'Where they are kept']
NEXT = ['Palette Ops', 'Colors in 3D']
COLORS = dict(A='#003c3c', B='#006a6a', C='#00a0a0', D='#60d0d0', E='#c0f4f4', K='#000000')
ART = """
................
.....KKKKKK.....
...KKCCCCCCKK...
..KCCDDDDCCCCK..
..KCDDEEDDCCBK..
.KCCDEEEEDCCBBK.
.KCDDEEEDDCCBBK.
.KCDDDEDDDCCBBK.
.KCCDDDDDCCBBAK.
.KCCCDDDCCCBBAK.
.KBCCCCCCCBBAAK.
..KBBCCCCBBBAK..
..KBBBBBBBBAAK..
...KKBBBBAAKK...
.....KKKKKK.....
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px
    d.move(p(64, 60))
    d.say('One color is easy. The darker and lighter ones that go with it are not. Let DRAW find them.', box=TOP, tail=False); d.wait(2)
    d.say('A teal. PALETTE > GENERATE OKLCH RAMP FROM FG.', at=d.chip(TEAL), box=(380, 1000)); d.click(d.chip(TEAL)); d.wait(.6); d.menu('palette', 'GENERATE OKLCH'); d.wait(1.5)
    d.say('Eight steps from dark to light. An even [ramp]{gold}: for the *eye*, every step is the same.', at=d.chip(4), box=(380, 1000)); d.wait(2.6)
    d.say('A ball, dark at the edge, light where the lamp is.', box=TOP, tail=False)
    d.key('shift+c')
    for n, (cx, cy, r) in enumerate(((64, 50, 34), (62, 48, 30), (60, 46, 25), (57, 43, 20), (55, 41, 14), (53, 39, 9), (51, 37, 4)), 1): d.click(d.chip(n)); d.stroke([p(cx - r, cy - r), p(cx + r, cy + r)], .7)
    d.wait(1.6)
    d.say('Eight colors that belong together, made from *one*.', at=p(64, 50), box=SIDE); d.wait(2)
    d.say('Need colors that *differ*, and still fit? The same menu: GOLDEN RATIO COLORS.', box=TOP, tail=False); d.click(d.chip(4)); d.wait(.6); d.menu('palette', 'GENERATE GOLDEN'); d.wait(1.6)
    d.say('Four: your color, an [accent]{gold}, a soft tint, a deep shade.', at=d.chip(1), box=(380, 1000)); d.wait(2.4)
    with d.cut(): d.hush(); d.new_image('128')
    d.say('A flag needs no more than that.', box=TOP, tail=False)
    d.key('shift+r')
    for n, a, b in ((0, (16, 24), (111, 87)), (3, (16, 24), (47, 87)), (2, (48, 48), (111, 63)), (1, (26, 50), (37, 61))): d.click(d.chip(n)); d.stroke([p(*a), p(*b)], .9)
    d.wait(2)
    w = d.win
    def color(back, code): d.right_click(d.swatch(back)); d.wait(1.2); d.click(w('HEX')); d.key('ctrl+a'); d.type(code, 40); d.wait(.4); d.click(w('OK')); d.wait(.8)
    with d.cut():
        d.hush(); d.new_image('128'); color(False, '000000'); d.key('l'); d.stroke([p(0, 64), p(127, 64)], .6); color(False, 'fe4746'); color(True, '4cff4d'); d.key('f'); d.wait(.4); d.click(d.bar(199)); d.wait(.4)
    d.say('A gradient has steps, too. Red to green, with BLEND on SRGB: *mud* in the middle.', at=d.bar(127), box=SIDE); d.click(d.bar(127)); d.wait(.6); d.stroke([p(4, 32), p(123, 32)], 1.6); d.wait(1.6)
    d.say('OKLAB goes the way your *eye* goes: over a clean yellow.', at=d.bar(128), box=SIDE); d.click(d.bar(128)); d.wait(.6); d.stroke([p(4, 96), p(123, 96)], 1.6); d.wait(2.2)
    d.say('Both palettes are kept. A click on the name: *Ramp* and *Golden*, each with its color.', at=d.palette_name(), box=(1180, 900)); d.click(d.palette_name()); d.wait(3.4); d.key('Escape'); d.wait(.6)
    d.say('Pick *one* color you like. DRAW finds its family.', box=TOP, tail=False); d.key('b'); d.move(p(120, 120)); d.wait(3)
