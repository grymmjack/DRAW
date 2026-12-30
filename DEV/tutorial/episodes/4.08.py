"""EP4.08: EDIT > TRANSFORM on two signs in a street: SCALE, ROTATE, Esc, SHEAR, DISTORT onto the left wall, PERSPECTIVE for the right one."""
from PIL import Image, ImageDraw
TITLE = '4.08 - Transform, five ways to bend'
BLACK = 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Scale with handles', 'Turn to any angle', 'Lean and distort', 'Perspective', 'Apply or cancel']
NEXT = ['Push pixels about with Warp', 'Line up and spread layers']
COLORS = dict(S='#506890', W='#806050', D='#403038', Y='#ffcc40', R='#e04040', G='#303038')
ART = """
WWSSSSSSSSSSSSWW
WWWWSSSSSSSSWWWW
WWWWWWSSSSWWWWWW
WRRWWWWSSWWWWYWW
WRRRRWWSSWWYYYWW
WRRRRRWSSWYYYYWW
WRRRRRWSSWYYYYWW
WRRRRRWSSWYYYYWW
WRRRRWWGGWWYYYWW
WRRWWWGGGGWWWYWW
WWWWWWGGGGWWWWWW
WWWWWGGGGGGWWWWW
WWWWGGGGGGGGWWWW
WWWGGGGGGGGGGWWW
WWGGGGGGGGGGGGWW
WGGGGGGGGGGGGGGW""".split()


def street():
    im = Image.new('RGBA', (160, 100), '#5070a0'); g = ImageDraw.Draw(im)
    g.polygon(((0, 99), (62, 60), (98, 60), (159, 99)), fill='#34343c')
    for a, b, c in ((0, 62, 1), (159, 98, -1)): g.polygon(((a, 0), (b, 38), (b, 60), (a, 99)), fill='#7a5a4c' if c > 0 else '#66485c')
    for a, b in ((0, 62), (159, 98)):
        for t in (.2, .4, .8): g.line((a, t * 99, b, 38 + t * 22), fill='#5c4038')
    g.rectangle((62, 44, 98, 60), fill='#486040'); return im


def sign(x, y, w, h, back, front):
    im = Image.new('RGBA', (160, 100)); g = ImageDraw.Draw(im); g.rectangle((x, y, x + w - 1, y + h - 1), fill=back, outline='#181820')
    for i, c in enumerate(('1110', '1001', '1001', '1110')):  # (three bars, like letters from far away)
        for k in range(3): g.line((x + 5 + k * (w - 6) // 3, y + 4 + i * (h - 7) // 3, x + 5 + k * (w - 6) // 3 + (4 if c[1] == '1' else 1), y + 4 + i * (h - 7) // 3), fill=front, width=2)
    return im


def before(d):
    d.layers(('STREET', street()), ('LEFT', sign(60, 18, 40, 16, '#c03030', '#ffffff'))); d.fit()


def film(d):
    p = d.px; T = lambda n: (d.menu('edit', 'TRANSFORM...', n), d.wait(.8))
    d.move(p(80, 90))
    d.say('A street, and a sign as flat as a stamp. It belongs on the wall at the left.', box=TOP, tail=False); d.wait(2.2)
    d.say('EDIT > TRANSFORM > SCALE. Drag a corner; with `Shift` it keeps its *shape*.', box=TOP, tail=False); T('SCALE'); d.stroke([p(100, 34), p(120, 42)], 1.4, holding=('Shift_L',)); d.wait(1.2)
    d.say('ROTATE: take a corner and go round. With `Shift` it stops every *15* degrees.', box=TOP, tail=False); T('ROTATE'); d.stroke([p(100, 34), p(98, 39), p(93, 43)], 1.8, holding=('Shift_L',)); d.wait(1.2)
    d.say('`Esc`: nothing happened. So try whatever you like.', box=SIDE, tail=False); d.key('Escape'); d.wait(1.8)
    d.say('SHEAR: a corner takes its whole edge along, and the sign leans.', box=TOP, tail=False); T('SHEAR'); d.stroke([p(100, 18), p(112, 18)], 1.2); d.wait(1.4); d.key('Escape'); d.wait(.8)
    d.say('DISTORT: every corner goes where *you* want it. Follow the lines of the wall.', box=TOP, tail=False); T('DISTORT')
    for a, b in (((60, 18), (10, 24)), ((60, 34), (10, 50)), ((100, 34), (44, 48)), ((100, 18), (44, 36))): d.stroke([p(*a), p(*b)], 1.1); d.wait(.3)
    d.wait(1); d.say('`Enter` keeps it. The letters go into the distance with the wall.', box=SIDE, tail=False); d.key('Return'); d.wait(2)
    with d.cut():
        d.hush(); d.clipboard(sign(110, 30, 36, 18, '#ffcc40', '#303038')); d.key('ctrl+shift+v'); d.wait(1.5); d.key('Return'); d.wait(.6)
    d.say('For the right wall: PERSPECTIVE. `Shift` moves *two* corners, one up, one down.', box=TOP, tail=False); T('PERSPECTIVE'); d.stroke([p(110, 30), p(110, 38)], 1.2, holding=('Shift_L',)); d.wait(.6)
    for l in open(d.dump, encoding='latin-1'):
        if l[:4] in ('XFRM', 'TRAN', 'XFOR'): print(l.strip())
    d.wait(1); d.key('Return'); d.wait(1.4)
    d.say('Scale, turn, lean, distort, perspective: five ways, and one `Ctrl+Z` takes any of them back.', box=TOP, tail=False); d.key('b'); d.move(p(80, 90)); d.wait(3)
