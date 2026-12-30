"""EP8.07: keys on a vector object: a rocket (a group) that flies: VECT > ANIMATE > KEY POSITION, the last frame, KEY ROTATION typed on the X-sheet, OPACITY, an ease, a GIF."""
from PIL import Image, ImageDraw
import os, random
TITLE = '8.07 - Move a shape over the frames'
TOP = (380, 84)
SIDE = (1810, 1000)
LEARN = ['One shape, 16 frames', 'Two keys', 'Turn and fade', 'A soft start', 'Save a GIF']
NEXT = ['The X-sheet', 'Direct a scene on the X-sheet', 'Your first animation']
COLORS = dict(N='#0f1432', n='#1e2850', W='#ffffff', R='#ff5050', S='#dce6f0', B='#50b4ff', F='#ffb43c', Y='#fff078', M='#6e7896')
ART = """
NNNNNNNNNNNNRRNN
NWNNNNNNNNNRRRNN
NNNNNNNNNNSSRRNN
NNNNNNNNNSSSSNNN
NNNWNNNNSSBSSNNN
NNNNNNNSSBBSNNNN
NNNNNNSSSSSNNNNN
NNNNNRSSSSNNNWNN
NNNNRRRSSRNNNNNN
NNNNRRRRRRNNNNNN
NNNNFFNRRNNNNNNN
NNNFYNNNNNNNNNNN
NNFNNNNNNNNNNNNN
NNNNNNNNNNNWNNNN
MMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMM""".split()


def night():
    im = Image.new('RGBA', (128, 72), '#0f1432'); g = ImageDraw.Draw(im); r = random.Random(2)
    for _ in range(46): g.point([r.randint(0, 127), r.randint(0, 56)], fill=r.choice(('#ffffff', '#96a0d2', '#5a64a0')))
    g.ellipse([-20, 60, 148, 120], fill='#6e7896'); g.ellipse([-14, 63, 142, 122], fill='#828cab')
    for x, y, s in ((24, 68, 5), (60, 65, 3), (98, 67, 6)): g.ellipse([x - s, y - s // 3, x + s, y + s // 3], fill='#646e8c')
    return im


def before(d):
    d.sheet((128, 72), 16, 12, ('STARS', night())); d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(.6); d.click(d.chip(31)); d.right_click(d.chip(22)); d.taller(3); d.move((2000, 1150))


def film(d):
    q = d.pane
    def play(s=3): d.key('KP_End'); d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('16 frames of night sky, and a vector layer over them. A rocket: `P` for the body, `C` for the window, `P` for the fins.', at=q(20, 46), box=SIDE)
    def poly(*pts): d.key('p'); d.wait(.3); [(d.click(q(*c)), d.wait(.25)) for c in pts + pts[:1]]; d.key('Return'); d.wait(.4)
    d.right_click(d.chip(22)); poly((13, 52), (18, 46), (24, 46), (29, 52), (29, 58), (13, 58)); d.right_click(d.chip(13)); poly((21, 28), (26, 38), (26, 54), (16, 54), (16, 38)); d.right_click(d.chip(4)); d.key('c'); d.wait(.3); d.stroke([q(18, 38), q(23, 43)], .5); d.wait(.4)
    d.say('`Ctrl+A`, `Ctrl+G`: ==one== thing. It lies on frame 1 only.', at=q(21, 42), box=SIDE); d.key('v'); d.wait(.3); d.key('ctrl+a'); d.wait(.4); d.key('ctrl+g'); d.wait(.6); play(2)
    d.say('VECT > ANIMATE > ==KEY POSITION==. Now it is there on *all* the frames.', at=q(21, 42), box=SIDE); d.click(q(21, 50)); d.wait(.4); d.menu('vect', 'ANIMATE', 'KEY POSITION'); d.wait(1)
    d.say('Num `9`, the last frame. Pull the rocket up and to the right: a second key, and DRAW makes the way between.', at=q(21, 42), box=SIDE); d.key('KP_Prior'); d.wait(.6); d.stroke([q(21, 50), q(104, 24)], 1.3); d.wait(.8)
    play(3)
    d.say('It flies, but it looks straight up. Frame 1, ANIMATE > ==KEY ROTATION==.', at=q(21, 42), box=SIDE); d.key('KP_End'); d.wait(.4); d.menu('vect', 'ANIMATE', 'KEY ROTATION'); d.wait(.8); d.wait(.6)
    x = lambda n, f: d.xlane('VECTOR', n, f); X, Y, TURN, FADE = 1000, 1001, 1002, 1003
    d.say('The keys are ==lanes== on the X-sheet. Double-click ROTATE on frame 16 for a key, once more to type: 70.', at=x(TURN, 16), box=SIDE); d.xkey('VECTOR', TURN, 16, 70); d.wait(.4); play(3)
    d.say('A rocket starts *slowly*. Right-click the first key of X, and of Y: ==EASE IN==.', at=x(X, 1), box=SIDE); d.xkey('VECTOR', X, 1, menu='EASE_IN'); d.xkey('VECTOR', Y, 1, menu='EASE_IN'); d.wait(.4); play(3)
    d.say('And it goes far away: frame 12, ANIMATE > ==KEY OPACITY==. Then 0 on frame 16.', at=x(X, 12), box=SIDE); d.click(d.xcell('#', 12)); d.wait(.5); d.menu('vect', 'ANIMATE', 'KEY OPACITY'); d.wait(.8); d.xkey('VECTOR', FADE, 16, 0); d.wait(.4); play(3)
    d.say('Eight keys. Still *one* rocket: change its color, and it is changed on all the frames.', at=q(21, 42), box=SIDE); d.key('KP_End'); d.wait(.4); d.key('a'); d.wait(.3); d.key('Escape'); d.click(q(17, 57)); d.wait(.6); d.right_click(d.chip(30)); d.wait(1); d.key('Escape'); play(3)
    d.say('ANIM > EXPORT > ==ANIMATED GIF==, and it can leave.', box=SIDE, tail=False); o = os.path.join(d.home, 'flight'); os.makedirs(o, exist_ok=True); g = os.path.join(o, 'rocket.gif'); d.menu('anim', 'EXPORT', 'ANIMATED GIF'); d.wait(1); d.save_as(g, 40); d.wait(1.5); d.hush(); d.show(g, 3.5)
