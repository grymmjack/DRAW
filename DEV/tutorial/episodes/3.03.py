"""EP3.03: Palette Ops: a chip and its pixels change together, a ramp between two chips, moving, deleting and adding colors."""
from PIL import Image, ImageDraw
TITLE = '3.03 - Palette Ops'
WHITE, BLACK, RED, NAVY, BLUE, GREEN, DARK = 31, 0, 22, 1, 2, 11, 10
TOP = (380, 84)
LOW = (380, 1000)
SIDE = (1880, 760)
LEARN = ['Recolor every pixel', 'A ramp in one click', 'Move a color', 'Take one out, put one in', 'It is safe to try']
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
    im = Image.new('RGBA', (16, 16)); C = dict(COLORS, R='#fe4746', D='#c20000', S='#efbbbb', B='#0000a3', G='#a3a3a3')  # (ANSI32's own)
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
    d.say('Not green? `Ctrl+Z` takes the whole change back, in *one* step.', box=TOP, tail=False); d.key('ctrl+z'); d.wait(1.6); d.key('ctrl+y'); d.wait(1.2)
    d.say('The band of his hat needs a darker green. First a very dark one, two chips on: double-click it, and type.', at=d.chip(24), box=LOW); d.double_click(d.chip(24)); d.wait(1.6); d.click(d.win('HEX')); d.key('ctrl+a'); d.type('0c380c', 120); d.wait(.8); d.click(d.win('OK')); d.wait(1.2)
    d.say('Then click the light one, and `Shift`+click the dark one. What lies between becomes a [ramp]{gold}, and the hat follows.', at=d.chip(RED), box=LOW);
    d.click(d.chip(RED)); d.wait(1); d.hold('Shift_L'); d.click(d.chip(24)); d.let_go('Shift_L'); d.wait(2.2)
    d.say('Drag a chip to another place. Skin beside the shirt: now they are easy to find.', at=d.chip(29), box=LOW); d.stroke([d.chip(29), d.chip(25)], 1.6); d.wait(1.8)
    d.say('A **middle**-click takes a color out. Its pixels go to the one that comes nearest.', at=d.chip(23), box=LOW); d.click(d.chip(23), 2); d.wait(2.2); d.key('ctrl+z'); d.wait(1.2)
    d.say('`Shift` + middle-click puts in the color you hold.', at=d.chip(24), box=LOW); d.hold('Shift_L'); d.click(d.chip(24), 2); d.let_go('Shift_L'); d.wait(1.8)
    d.say('All of this is on a card. Rest on the strip, and it comes.', box=TOP, tail=False); d.move(d.chip(12)); d.wait(4)
    d.say('The palette you began with is not touched: this one belongs to the picture.', at=d.palette_name(), box=(1180, 900)); d.wait(2.4)
    d.say('The same button again, and the strip is for picking.', at=d.organizer(4), box=(700, 900)); d.click(d.organizer(4)); d.wait(1.4)
    d.say('One hero, any color you like, and not a pixel painted twice.', box=TOP, tail=False); d.move(p(30, 30)); d.wait(3)
