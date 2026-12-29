"""EP3.03: Palette Ops: a chip and its pixels change together, a ramp between two chips, moving, deleting and adding colors."""
from PIL import Image, ImageDraw
TITLE = '3.03 - Palette Ops'
WHITE, BLACK, RED, NAVY, BLUE, GREEN, DARK = 31, 0, 22, 1, 2, 11, 10
TOP = (380, 84)
LOW = (380, 1000)
SIDE = (1880, 760)
LEARN = ['Recolor every pixel at once', 'Two colors become a ramp', 'Move a color', 'Take one out, put one in', 'Why it is safe to try']
NEXT = ['Swatches', 'Color cycling']
COLORS = dict(R='#e04040', D='#902020', S='#ffcc99', K='#000000', B='#0000aa', L='#5555ff', W='#ffffff', G='#aaaaaa')
ART = """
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
.KSSKRRRRRRKSSK.
..KKKBBBBBBKKK..
...KBBBKKBBBK...
...KBBK..KBBK...
...KKKK..KKKK...""".split()
NEXTART = [r.replace('R', 'L').replace('D', 'B') if i < 12 else r for i, r in enumerate(ART)]


def hero():
    im = Image.new('RGBA', (16, 16)); C = dict(COLORS, R='#ff5555', D='#aa0000', S='#ffaa00')
    for y, r in enumerate(ART):
        for x, c in enumerate(r):
            if c != '.': im.putpixel((x, y), tuple(int(C[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    big = Image.new('RGBA', (32, 32)); big.paste(im.resize((32, 32), 0), (0, 0)); return big


def before(d):
    d.picture(hero(), 'hero'); d.menu('view', 'PANELS', 'COLOR MIXER'); d.key('b'); d.wait(.5)


def film(d):
    p = d.px; q = d.panel
    d.move(p(30, 30))
    d.say('The hero wears red. The next level wants him in green. Paint it all again? No.', box=TOP, tail=False); d.wait(2.2)
    d.say('This button of the Organizer: [PALETTE OPS]{gold}. Now the strip is not only for picking.', at=d.organizer(4), box=(700, 900)); d.click(d.organizer(4)); d.wait(2)
    d.say('Click the red of his shirt. The frame says: this chip is being changed.', at=d.chip(RED), box=LOW); d.click(d.chip(RED)); d.wait(1.8)
    d.say('A drag in the COLOR MIXER, and **every pixel** of that color goes with it.', at=q('HUE'), box=TOP)
    y = [q('HUE', .5, f) for f in (.05, .4, .75, .35)]; d.stroke(y, 5); d.wait(1.4)
    print(d.state('PALNAME'), d.state('PSTRIPG'))
