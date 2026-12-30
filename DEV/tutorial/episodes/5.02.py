"""EP5.02: the Drawer: two brushes into bins, sorted, stamped; a set that comes with DRAW, the own one saved as GARDEN, bigger bins."""
from PIL import Image, ImageDraw
TITLE = '5.02 - Your brush drawer'
TOP = (380, 84)
SIDE = (1880, 760)
LOW = (380, 1000)
LEARN = ['Keep a brush in a bin', 'Get it back', 'Ready-made sets', 'Save a set of yours', 'Bigger bins']
NEXT = ['Patterns that repeat', 'Make a brush from your art']
COLORS = dict(D='#383840', B='#202028', R='#e04040', W='#ffffff', G='#50a040', S='#e8d0a0', Y='#ffcc40', P='#e070c0')
ART = """
DDDDDDDDDDDDDDDD
DBBBBBBDDBBBBBBD
DBBRRBBDDBBPPBBD
DBRWRRBDDBPYYPBD
DBRRWRBDDBPYYPBD
DBBSSBBDDBBPPBBD
DBBSSBBDDBBGBBBD
DDDDDDDDDDDDDDDD
DDDDDDDDDDDDDDDD
DBBBBBBDDBBBBBBD
DBBBGBBDDBBBBBBD
DBBGGBBDDBBBBBBD
DBGGGBBDDBBBBBBD
DBGGBBBDDBBBBBBD
DBBBBBBDDBBBBBBD
DDDDDDDDDDDDDDDD""".split()


def meadow():
    im = Image.new('RGBA', (160, 100), '#90c8f0'); g = ImageDraw.Draw(im); g.rectangle((0, 58, 159, 99), fill='#68a848')
    g.ellipse((-20, 46, 90, 90), fill='#68a848'); g.ellipse((80, 50, 190, 100), fill='#5c9840'); return im


def plants():
    im = Image.new('RGBA', (160, 100)); g = ImageDraw.Draw(im)
    g.pieslice((6, 5, 19, 19), 180, 360, fill='#e04040'); g.rectangle((11, 12, 14, 18), fill='#f0e0c0')  # (a toadstool ...)
    for x, y in ((9, 8), (13, 6), (16, 10)): g.rectangle((x, y, x + 1, y + 1), fill='#ffffff')
    g.line((33, 12, 33, 19), fill='#307028')                                                              # (... and a flower)
    for x, y in ((30, 8), (34, 8), (32, 5), (32, 11)): g.rectangle((x, y, x + 2, y + 2), fill='#e070c0')
    g.rectangle((32, 8, 34, 10), fill='#ffcc40'); return im


def before(d):
    d.layers(('MEADOW', meadow()), ('PLANTS', plants())); d.fit()


def film(d):
    p = d.px; b = d.bin
    def keep(n): d.move(b(n)); d.hold('Shift_L'); d.click(b(n)); d.let_go('Shift_L')
    d.move(p(80, 40))
    d.say('A toadstool and a flower. One brush at a time is in your hand; the others wait in the [Drawer]{gold}.', box=SIDE, tail=False); d.wait(2)
    d.say('It is under the toolbox: 96 bins. `F1` shows the *brushes*.', at=b(1), box=LOW); d.key('F1'); d.wait(1.8)
    d.say('`M`, a box, `Ctrl+B`: a brush. `Shift`+click an empty bin, and it is kept.', at=b(1), box=LOW); d.key('m'); d.stroke([p(5, 4), p(20, 19)], .9); d.wait(.4); d.key('ctrl+b'); d.wait(.7); keep(1); d.wait(1.4)
    d.say('The flower into the next one.', at=b(2), box=LOW); d.key('ctrl+b'); d.wait(.4); d.key('m'); d.stroke([p(29, 4), p(37, 20)], .9); d.wait(.4); d.key('ctrl+b'); d.wait(.7); keep(2); d.wait(1.2)
    d.say('Click a bin: that brush is back in your hand.', at=b(1), box=LOW); d.click(b(1)); d.wait(.6)
    for x, y in ((40, 74), (58, 82), (22, 84)): d.click(p(x, y)); d.wait(.25)
    d.click(b(2)); d.wait(.5)
    for x, y in ((76, 72), (88, 84), (104, 74), (120, 86), (136, 76), (12, 70)): d.click(p(x, y)); d.wait(.2)
    d.wait(1)
    d.say('Drag a bin to sort them.', at=b(6), box=LOW); d.stroke([b(2), b(6)], 1.1); d.wait(1.4)
    d.say('A right-click has the *sets* at the side. Some come with DRAW: MARIOPAINT 1.', at=b(1), box=TOP); d.right_click(b(1)); d.wait(1); d.click(d.bin_menu('MARIOPAINT1')); d.wait(1.4)
    d.say('Yours is not saved yet, so DRAW asks. SAVE, and a name.', box=TOP, tail=False); d.key('s'); d.save_as('GARDEN', 90); d.wait(1.4)
    d.key('Escape'); d.wait(.4)
    d.say('Sixteen by sixteen, like in 1992. Pick one.', at=b(3), box=LOW); d.wait(1)
    for n, x, y in ((1, 30, 50), (2, 60, 56), (3, 130, 52)): d.click(b(n)); d.wait(.5); d.click(p(x, y)); d.wait(.6)
    d.wait(.8)
    d.say('Too small to see? `Ctrl`+wheel over the bins: fewer and bigger ones.', at=b(1), box=LOW); d.move(b(6)); d.hold('Control_L'); d.wheel(True, 2, .5); d.wait(1.4); d.wheel(False, 2, .5); d.let_go('Control_L'); d.wait(1)
    d.say('And back to GARDEN, the same way. It is in the list now, in every picture you draw.', box=TOP, tail=False); d.right_click(b(1)); d.wait(1); d.click(d.bin_menu('GARDEN')); d.wait(1.6); d.key('Escape'); d.wait(.4)
    d.click(b(1)); d.wait(.4); d.click(p(150, 90)); d.wait(.8)
    d.say('Draw it once, keep it, use it for years.', box=SIDE, tail=False); d.key('ctrl+b'); d.key('b'); d.move(p(80, 20)); d.wait(3)
