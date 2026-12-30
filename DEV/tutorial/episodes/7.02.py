"""EP7.02: the X-sheet: a robot of three layers and twelve frames; holds of a frame and of one layer, moving, copying and linking cells, tags, a note, zoom."""
from PIL import Image, ImageDraw
TITLE = '7.02 - The X-sheet'
LOW = (1500, 1130)
SIDE = (1500, 700)
MET, DARK, EYE, FOOT = '#aaaaaa', '#55555f', '#ffff55', '#ff5555'
LEARN = ['Frames and layers', 'Hold a drawing', 'Move and copy cells', 'Name the parts', 'Notes for yourself']
NEXT = ['One drawing that moves', 'See the frame before', 'Sound for your animation']
COLORS = dict(M=MET, D=DARK, Y=EYE, R=FOOT, K='#000000')
ART = """
.......RR.......
.......DD.......
....MMMMMMMM....
....MYYMMYYM....
....MYYMMYYM....
....MMMMMMMM....
.....DDDDDD.....
..DMMMMMMMMMMD..
..D.MMMMMMMM.D..
..D.MMDDDDMM.D..
..D.MMMMMMMM.D..
..R.MMMMMMMM.R..
.....DD..DD.....
.....DD..DD.....
....RRR..RRR....
KKKKKKKKKKKKKKKK""".split()
JUMP = [0, 2, 8, 10, 6, 0]


def bob(i): return i % 3 % 2 if i < 6 else -JUMP[i - 6]


def body(i):
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im); y = bob(i)
    g.rectangle([15, 9 + y, 32, 19 + y], fill=MET); g.line([24, 5 + y, 24, 8 + y], fill=DARK); g.rectangle([23, 3 + y, 25, 5 + y], fill=FOOT)
    g.rectangle([14, 21 + y, 33, 33 + y], fill=MET); g.rectangle([18, 25 + y, 29, 28 + y], fill=DARK); a = 6 if i in (8, 9) else 0
    for x in (11, 34): g.rectangle([x, 22 + y - a, x + 2, 32 + y - a], fill=DARK)
    return im


def eyes(i):
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im); y = bob(i)
    for x in (18, 27): g.rectangle([x, (14 if i == 2 else 12) + y, x + 3, (14 if i == 2 else 15) + y], fill=EYE)
    return im


def legs(i):
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im); y = bob(i); s = [(-3, 3), (0, 0), (3, -3)][i % 3] if i < 6 else (0, 0); lift = -min(y, 0)
    for k, x in enumerate((18, 27)):
        x2 = x + s[k] * (1 if i < 3 or i > 5 else -1); g.line([x + 1, 34 + y, x2 + 1, 42 - lift], fill=DARK, width=3); g.rectangle([x2 - 1, 42 - lift, x2 + 4, 44 - lift], fill=FOOT)
    return im


def before(d):
    d.sheet((48, 48), 12, 8, ('LEGS', [legs(i) for i in range(12)]), ('BODY', [body(i) for i in range(12)]), ('EYES', [eyes(i) for i in range(12)]), name='robot'); d.click(d.layer('EYES')); d.move((2000, 1150))


def film(d):
    x, q = d.xcell, d.pane
    d.say('A small robot, in twelve frames and three layers. `0` on the number pad ...', box=(380, 84), tail=False); d.wait(1); d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.say('... and there is the ==X-sheet==. *Across* are the frames, *down* are the layers.', at=x('BODY', 4), box=SIDE); d.wait(1.6)
    d.say('A click on a cell: this frame, this layer. `Enter` on the number pad plays, and the column runs along.', at=x('LEGS', 3), box=SIDE); d.click(x('LEGS', 3)); d.wait(.8); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4)
    d.say('HOLD is how long a frame stays. The robot stands *still* before it jumps: drag frame 6 longer.', at=x('HOLD', 6), box=SIDE); d.stroke([x('HOLD', 6), x('HOLD', 9)], 1.4); d.wait(1); d.key('KP_Enter'); d.wait(3.4); d.key('KP_Enter'); d.wait(.4)
    d.say('One layer can hold, too: the *right end* of a cell. These eyes stay shut for three frames, the body goes on.', at=x('EYES', 3, .9), box=SIDE); d.stroke([x('EYES', 3, .97), x('EYES', 5, .8)], 1.2); d.wait(1.4)
    d.say('Drag a cell, and the drawing moves to another frame. With `Ctrl` at the end, it is a *copy*. Shut eyes for frame 12.', at=x('EYES', 12), box=SIDE); d.stroke([x('EYES', 3, .4), x('EYES', 12, .4)], 1.4, holding=('ctrl',)); d.wait(1.4)
    d.say('With `Shift` they are ==linked==: paint in one, and both change.', at=x('LEGS', 12), box=SIDE); d.stroke([x('LEGS', 1, .4), x('LEGS', 12, .4)], 1.4, holding=('shift',)); d.wait(1)
    d.click(x('LEGS', 12)); d.wait(.4); d.key('b'); d.click(d.chip(22)); d.stroke([q(16, 38), q(30, 38)], .6); d.wait(.5); d.click(x('LEGS', 1)); d.wait(1.2)
    d.say('Give the parts a name. Click 1, `Shift` and 6 in the top row, ANIM > SET UP > ==TAG FRAMES==: WALK.', at=x('#', 3), box=SIDE); d.click(x('#', 1)); d.hold('shift'); d.click(x('#', 6)); d.let_go('shift'); d.wait(.4); d.menu('anim', 'SET UP', 'TAG FRAMES'); d.wait(.8); d.type('WALK', 130); d.key('Return'); d.wait(.8)
    d.say('And the rest: JUMP.', at=x('#', 9), box=SIDE); d.click(x('#', 7)); d.hold('shift'); d.click(x('#', 12)); d.let_go('shift'); d.wait(.4); d.menu('anim', 'SET UP', 'TAG FRAMES'); d.wait(.8); d.type('JUMP', 130); d.key('Return'); d.wait(.8)
    d.say('Click a tag and play: only this part runs, again and again.', at=x('TAGS', 3), box=SIDE); d.click(x('TAGS', 3)); d.wait(.4); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.3); d.click(x('TAGS', 9)); d.wait(.3); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.4)
    d.say('A ==note== for later: ANIM > SET UP > FRAME NOTE.', at=x('#', 12), box=SIDE); d.click(x('#', 12)); d.wait(.4); d.menu('anim', 'SET UP', 'FRAME NOTE'); d.wait(.8); d.type('THUD! A SOUND HERE', 90); d.key('Return'); d.wait(1)
    d.say('`Ctrl` and the wheel: more frames, or bigger ones.', at=x('BODY', 6), box=SIDE); d.move(x('BODY', 6)); d.hold('ctrl'); d.wheel(True, 4, .25); d.wait(.6); d.wheel(False, 6, .25); d.wait(.6); d.wheel(True, 2, .25); d.let_go('ctrl'); d.wait(1)
    d.say('`8` on the number pad puts it away and brings it back.', box=SIDE, tail=False); d.key('KP_Up'); d.wait(1); d.key('KP_Up'); d.wait(2)
