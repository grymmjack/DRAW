"""EP7.01: onion skin: a walk whose even frames have no legs yet; the lightbox, panes, a sky that is the same on every frame, the strip (select, flip, reorder)."""
import math
from PIL import Image, ImageDraw
TITLE = '7.01 - See the frame before'
TOP = (380, 84)
SIDE = (1700, 700)
SKIN, SHIRT, PANTS, HAIR = '#ffccaa', '#ff5555', '#0000aa', '#aa5500'
BLUE, WHITE = 1, 31
LEARN = ['Onion skin', 'How many you see', 'Frames side by side', 'A sky for all', 'Change their order']
NEXT = ['The X-sheet', 'A brush that moves', 'Save it as a GIF']
COLORS = dict(H=HAIR, S=SKIN, R=SHIRT, B=PANTS, r='#7d3b4d', b='#4b5aa8', K='#000000', G='#55555f')
ART = """
.....HHHHH......
....HHHHSSS.....
....HHHSSKS.....
....HHSSSSS.....
......SSSS......
.....RRRRR......
.....RRRRR......
.....RRRRR......
.....RRRRR......
.....BBBBB......
...rrBBbBBrr....
..rr.BB.bBBrr...
.rr.BB..bbBB.rr.
.rr.BB...bbBBrr.
rr..BB...bb.BB..
GGGGGGGGGGGGGGGG""".split()


def legs(i):
    "hip, knee and foot of both legs in frame i (0 ... 7)"
    out = []
    for side in (0, math.pi):
        t = 2 * math.pi * i / 8 + side; a = .55 * math.cos(t); b = a - .75 * max(0, -math.sin(t)); k = (24 + 9 * math.sin(a), 27 + 9 * math.cos(a))
        out.append(((24, 27), k, (k[0] + 9 * math.sin(b), k[1] + 9 * math.cos(b)), (k[0] + 9 * math.sin(b) + 3, k[1] + 9 * math.cos(b))))
    return out


def leg_pic(i):
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im)
    for l in legs(i): g.line(l, fill=PANTS, width=3)
    return im


def body():
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im); g.ellipse([19, 5, 29, 15], fill=SKIN); g.pieslice([18, 4, 29, 15], 150, 320, fill=HAIR); g.rectangle([27, 9, 27, 10], fill='#000000'); g.rectangle([20, 16, 27, 28], fill=SHIRT); return im


def before(d):
    d.sheet((48, 48), 8, 8, ('SKY', Image.new('RGBA', (48, 48))), ('LEGS', [None if i % 2 else leg_pic(i) for i in range(8)]), ('BODY', body()), name='walk')
    d.click(d.layer('LEGS')); d.click(d.chip(BLUE)); d.key('bracketright'); d.key('KP_Insert'); d.wait(.5)
    if d.state('ANIMXS')[1] != '0': d.key('KP_Up'); d.wait(.4)
    d.key('KP_End'); d.wait(.4); d.move((2000, 1150))


def film(d):
    q = d.pane
    def draw(i, k=0, s=.8):
        for l in legs(i): d.stroke([q(x, y, k) for x, y in l], s)
    d.say('A walk of eight frames. Only every *other* one has legs. The rest is for you.', box=TOP, tail=False); d.wait(.6); d.key('KP_Enter'); d.wait(2.4); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('`5` on the number pad: frame 2. The frame before shines through in [red]{red}, the next one in [blue]{blue}.', at=q(14, 42), box=SIDE); d.key('KP_Begin'); d.wait(2)
    d.say('That is the ==onion skin==. Draw the legs in between.', at=q(30, 34), box=SIDE); draw(1); d.wait(1)
    d.say('`/` on the number pad turns it off and on.', box=SIDE, tail=False); d.key('KP_Divide'); d.wait(1); d.key('KP_Divide'); d.wait(.8)
    d.say('How many? ANIM > ANIMATION PANEL, ONION SKIN: two before, a little stronger.', box=TOP, tail=False); d.menu('anim', 'ANIMATION PANEL'); d.wait(.8); d.key('KP_Begin', 2, .3); d.click(d.animation('before+')); d.wait(.5)
    for _ in range(3): d.click(d.animation('opacity+')); d.wait(.15)
    d.wait(1); draw(3); d.wait(.6)
    d.say('`*` on the number pad: three frames side by side. Draw in *any* of them.', box=TOP, tail=False); d.key('KP_Multiply'); d.wait(1); d.key('KP_Begin', 2, .3); d.wait(.4); draw(5, 1); d.wait(.4)
    d.key('KP_Begin', 2, .3); d.wait(.4); draw(7, 1); d.wait(.6)
    d.say('`Enter` on the number pad. They *walk*!', box=TOP, tail=False); d.key('KP_Enter'); d.wait(3.4); d.key('KP_Enter'); d.wait(.3)
    d.say('A sky is the same in all frames. The layer SKY, ANIM > SET UP > ==LAYER SAME ON EVERY FRAME==.', at=d.layer('SKY'), box=TOP); d.click(d.layer('SKY')); d.wait(.3); d.menu('anim', 'SET UP', 'LAYER SAME'); d.wait(.6)
    d.say('One cloud, and it is on all eight.', at=q(9, 8, 1), box=TOP); d.click(d.chip(WHITE)); d.key('Shift_L+c'); d.stroke([q(3, 7, 1), q(12, 11, 1)], .6); d.stroke([q(8, 4, 1), q(16, 11, 1)], .6); d.wait(1.2)
    with d.cut(): d.hush(); d.menu('anim', 'ANIMATION PANEL'); d.wait(.6)
    a = list(map(int, d.state('ANIMLB')))
    def strip(n): w = (a[3] - a[1]) / a[20]; return round((a[1] + w * (n - .5)) * d.k), round((a[5] + a[14] / 2 + 6) * d.k)
    d.say('Above is the ==strip==. Click frame 2, `Shift` and frame 5. `Home` flips them, only those, inside their row.', at=strip(3), box=(380, 760)); d.click(strip(2)); d.wait(.4); d.hold('shift'); d.click(strip(5)); d.let_go('shift'); d.wait(1); d.key('Home'); d.wait(1.4); d.key('ctrl+z'); d.wait(.6)
    d.say('Or drag one to another place. `Ctrl+Z` puts it back.', at=strip(6), box=(380, 760)); d.click(strip(7)); d.wait(.3); d.stroke([strip(7), (strip(3)[0] - 50, strip(3)[1])], 1.4); d.wait(1.4); d.key('ctrl+z'); d.wait(.8)
    d.say('And the whole window: `.` on the number pad.', box=TOP, tail=False); d.wait(.8); d.hush(); d.key('KP_Delete'); d.wait(5); d.key('Escape'); d.wait(.4)
