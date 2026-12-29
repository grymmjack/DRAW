"""EP5.01: one leaf becomes a brush: Ctrl+B, flips, turns, sizes, one color, an outline, spray, F12."""
from PIL import Image, ImageDraw
TITLE = '5.01 - Make a brush from your art'
BLACK, RED, ORANGE, GOLD, YELLOW, BROWN, DARK = 0, 22, 20, 21, 30, 19, 10
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Pick up a brush', 'Flip, turn, resize', 'In one color', 'Shapes made of leaves', 'Save it as a PNG']
NEXT = ['Your brush drawer', 'Patterns and banded fills']
COLORS = dict(B='#773800', R='#fe4746', O='#dc6a00', G='#ffa300', S='#a8c8e8', D='#803010')
ART = """
SSSSSRRRROSSSSSS
SSSRROORRROOSSSS
SSRROGGORRRGOSSS
SRROGGOORRGGOOSS
SROOGORRROOGGOSS
SRGOORRROOORGOOS
SRGGRROOGORRRGOS
SROGORROGGORROOS
SSROORBOGORROOSS
SSSRROBBOBRRSSSS
SSSSSSSBBBSSSSSS
SSSSSSSBBSSSSSSS
SSSSSSSBBSSSSSSS
SSSSSSSBBSSSSSSS
SSSOSSBBBBSSGSSS
ROGSORGOOGROSRGO""".split()


def tree():
    im = Image.new('RGBA', (128, 128), '#a8c8e8'); g = ImageDraw.Draw(im); g.rectangle((0, 108, 127, 127), fill='#88a860')
    g.polygon(((56, 116), (60, 80), (58, 60), (66, 60), (67, 80), (72, 116)), fill='#603818')
    for a, b in (((61, 74), (40, 50)), ((64, 68), (86, 44)), ((62, 62), (60, 34)), ((50, 62), (32, 58)), ((76, 56), (94, 58))): g.line((a, b), fill='#603818', width=3)
    return im


def leaf():
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im)
    for y, r in enumerate(('....11..', '...1121.', '..11211.', '.112111.', '.121111.', '.211111.', '2.1111..', '........')):
        for x, c in enumerate(r):
            if c != '.': g.point((8 + x, 8 + y), fill='#58a030' if c == '1' else '#306018')
    return im


def before(d):
    d.layers(('TREE', tree()), ('LEAVES', leaf())); d.fit()


def film(d):
    p = d.px
    d.move(p(110, 20))
    d.say('A bare tree, and **one** leaf. It has to become a few hundred.', at=p(12, 12), box=(1880, 300)); d.wait(2)
    d.say('`M`, a box round the leaf, and `Ctrl+B`: the leaf is your [brush]{gold}.', box=SIDE, tail=False); d.key('m'); d.stroke([p(7, 7), p(16, 16)], .9); d.wait(.6); d.key('ctrl+b'); d.wait(1); d.move(p(40, 46)); d.wait(.8)
    d.say('Click, and there it is.', box=SIDE, tail=False)
    for x, y in ((40, 46), (34, 54), (46, 40)): d.click(p(x, y)); d.wait(.3)
    d.wait(.8)
    d.say('`Home` and `End` flip it, `>` and `<` turn it. So no two look the same.', box=SIDE, tail=False); d.key('Home'); d.wait(.6); d.click(p(60, 34)); d.key('End'); d.wait(.6); d.click(p(68, 40)); d.key('greater'); d.wait(.6); d.click(p(84, 42)); d.wait(.8)
    d.say('`PgUp` makes it twice as big, `PgDn` half. `/` puts everything back.', box=SIDE, tail=False); d.key('Prior'); d.wait(1); d.move(p(88, 50)); d.wait(.6); d.key('Next'); d.wait(.8); d.key('slash'); d.wait(1)
    d.say('`F9`: the *shape* stays, the color is the one you pick. Autumn!', box=SIDE, tail=False); d.key('F9'); d.click(d.chip(RED)); d.wait(.5)
    for x, y in ((36, 44), (44, 52), (92, 54), (78, 38), (56, 44)): d.click(p(x, y)); d.wait(.2)
    d.wait(.8)
    d.say('Leaves by the hand: the Spray tool, `K`. It sprays whatever your brush is.', box=SIDE, tail=False); d.key('k'); d.wait(.4)
    for c, pts in ((ORANGE, ((30, 50), (50, 36), (72, 34), (94, 50), (60, 50), (36, 60))), (GOLD, ((40, 40), (64, 28), (88, 42), (70, 54), (46, 50)))): d.click(d.chip(c)); d.stroke([p(*a) for a in pts], 2.4)
    d.wait(1)
    d.say('And some on the ground.', box=SIDE, tail=False); d.click(d.chip(YELLOW)); d.stroke([p(16, 116), p(60, 118), p(112, 114)], 1.4); d.wait(1)
    d.say('`F12` saves the brush as a small PNG, for the next tree. `Ctrl+B` puts it away.', box=TOP, tail=False); d.wait(1.6); d.key('ctrl+b'); d.wait(1)
    d.say('One leaf, drawn once.', box=TOP, tail=False); d.key('b'); d.move(p(118, 20)); d.wait(3)
