"""EP8.02: Direct Select: a rough fish drawn with P becomes a smooth one: nodes, Shift+U curves, Shift+S / C, Ins / Del, the corner ring, B = a path, Ctrl = the other arrow."""
from PIL import Image, ImageDraw
import random
TITLE = '8.02 - Bend shapes with nodes'
TOP = (380, 84)
LOW = (400, 1150)
LEARN = ['The white arrow', 'Bend a line', 'Smooth or pointed', 'Add and take nodes', 'Round a corner']
NEXT = ['Strokes, arrows and dashes', 'Colors that flow, gradients on shapes', 'Combine and cut shapes']
COLORS = dict(B='#1e5a96', D='#143c78', O='#ff9a2e', L='#ffc878', K='#1e1e28', W='#ffffff', C='#50c8ff')
ART = """
BBBBBBBBBBBBBBBB
BBBBBBBCCBBBBBBB
BBBBBBCOOCBBBBBB
OOBBBOOOOOOOBBBB
WOOBOOOOOOOOOWBB
BOOOOOOOOOWWOOBB
BBOOOOLOOOWKOOOB
BBOOOLOLOOWKOOOW
BOOOOOLOOOOOOOBB
OOBBOOOOOOOOOBBB
WOBBBOOOOOOOBBBB
BBBBBBCOOCBBBBBB
BBBBBBBCCBBBBBBB
DDBBBBBBBBBBBDDD
DDDDBBBBBBBDDDDD
DDDDDDDDDDDDDDDD""".split()


def sea():
    im = Image.new('RGBA', (160, 100)); g = ImageDraw.Draw(im); r = random.Random(4)
    for y in range(100): t = y / 100; g.line([0, y, 160, y], fill=(int(70 - 45 * t), int(150 - 90 * t), int(215 - 90 * t)))
    for x in range(160): h = 8 + int(3 * (1 + __import__('math').sin(x / 13))); g.line([x, 100 - h, x, 100], fill='#d2be82')
    for x, h in ((12, 26), (19, 18), (140, 30), (147, 20)):
        for y in range(h): g.rectangle([x + (y // 4 % 2), 92 - y, x + 1 + (y // 4 % 2), 92 - y], fill='#1e8c5a')
    for _ in range(14): x, y = r.randint(4, 154), r.randint(4, 70); g.point([x, y], fill='#c8ebff')
    return im


def before(d): d.picture(sea(), 'SEA'); d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(.8); d.click(d.chip(0)); d.right_click(d.chip(21)); d.wait(.3); d.move((2000, 1150))


def film(d):
    p, n = d.px, d.node; mid = lambda a, b: ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    P = [(122, 48), (92, 26), (56, 44), (34, 28), (34, 68), (56, 54), (92, 72)]
    d.say('A vector layer, and `P`, the polygon. Click, click, on the first point again, and `Enter`: a fish, as rough as it gets.', at=p(92, 40), box=LOW); d.key('p'); d.wait(.4)
    for q in P + P[:1]: d.click(p(*q)); d.wait(.28)
    d.wait(.3); d.key('Return'); d.wait(.6)
    d.say('`A` is *Direct Select*, the ==white arrow==. A click on the fish: each corner is a ==node==. Pull its nose.', at=p(*P[0]), box=LOW); d.key('a'); d.wait(.4); d.click(p(92, 50)); d.wait(.8); d.click(n(1, 1)); d.wait(.4); d.stroke([n(1, 1), p(132, 50)], .9); d.wait(.6)
    d.say('Click a line, and `Shift+U`: it is a ==curve== now. Pull it, and it bends.', at=mid(n(1, 1), n(1, 2)), box=LOW)
    a = mid(n(1, 1), n(1, 2)); d.click(a); d.wait(.4); d.key('shift+u'); d.wait(.5); d.stroke([a, (a[0] + 20, a[1] - 50)], 1); d.wait(.6)
    d.say('The belly, the same way. And `Shift+U` for the two lines behind.', at=mid(n(1, 7), n(1, 1)), box=LOW); a = mid(n(1, 7), n(1, 1)); d.click(a); d.wait(.4); d.key('shift+u'); d.wait(.4); d.stroke([a, (a[0] + 20, a[1] + 50)], 1); d.wait(.6)
    for i, j in ((2, 3), (6, 7)): d.click(mid(n(1, i), n(1, j))); d.wait(.4); d.key('shift+u'); d.wait(.5)
    d.say('A back has no corner. Click its node, and `Shift+S`: ==smooth==. `Shift+C` makes it pointed again.', at=n(1, 2), box=LOW); d.click(n(1, 2)); d.wait(.4); d.key('shift+s'); d.wait(1.2); d.key('shift+c'); d.wait(.9); d.key('shift+s'); d.wait(.6); d.click(n(1, 7)); d.wait(.3); d.key('shift+s'); d.wait(.8)
    d.click(n(1, 2)); d.wait(.5)
    d.say('The two lines on a smooth node are its ==handles==. Longer: a wider bend.', at=n(1, 2, 2), box=LOW); h = n(1, 2, 2); d.stroke([h, (h[0] + (h[0] - n(1, 2)[0]) * .8, h[1] + (h[1] - n(1, 2)[1]) * .8)], .9); d.wait(.9)
    d.say('The tail needs a notch. Click its line, `Ins`: a new node. Pull it in. `Del` would take one out.', at=mid(n(1, 4), n(1, 5)), box=LOW); a = mid(n(1, 4), n(1, 5)); d.click(a); d.wait(.4); d.key('Insert'); d.wait(.7); d.click(n(1, 5)); d.wait(.4); d.stroke([n(1, 5), p(43, 48)], .9); d.wait(.7)
    d.say('Inside a corner is a small ==ring==. Pull it, and the corner is round. Back, and it is sharp.', at=n(1, 4), box=LOW); d.click(n(1, 4)); d.wait(.6); r = n(1, 4, 'ring'); d.stroke([r, (r[0] + 70, r[1] + 70)], 1); d.wait(.9)
    d.say('A fin: `B`, the brush, one stroke. On this layer it is a *path*, too, and `A` shows how few nodes it has.', at=p(84, 40), box=LOW); d.key('Escape'); d.key('b'); d.wait(.4); d.stroke([p(72, 50), p(73, 55), p(77, 59), p(82, 60), p(88, 57), p(91, 50)], 1.1); d.wait(.5); d.key('a'); d.wait(.3); d.click(p(150, 90)); d.wait(.3); d.click(p(80, 60)); d.wait(1)
    d.say('Hold `Ctrl`, and the white arrow is the *black* one: move the whole fin. `C`: an eye.', at=p(80, 60), box=LOW); d._key('keydown', 'ctrl'); d.wait(.2); d.stroke([p(83, 60), p(89, 56)], .8); d._key('keyup', 'ctrl'); d.wait(.6); d.click(p(150, 90)); d.wait(.4); d.right_click(d.chip(31)); d.key('Escape'); d.key('c'); d.wait(.4); d.stroke([p(112, 40), p(118, 46)], .6); d.wait(.6)
    d.say('Seven clicks, and then only pulling.', box=TOP, tail=False); d.key('b'); d.move((2000, 1150)); d.wait(2)
