"""EP7.05: recording: a layer armed with its red dot, Move / the box in the big frame write keys (X Y ROTATE SCALE OPACITY TINT), the LANES page, a box of keys copied to a second rocket."""
from PIL import Image, ImageDraw
import math, random
TITLE = '7.05 - Record with your tools'
SIDE = (1560, 780)
LEFT = (380, 780)
YELLOW = 28
LEARN = ['The red dot', 'Move is recorded', 'Turn and resize it', 'Fade and tint', 'Copy a whole move']
NEXT = ['Keys on a code layer', 'A brush that moves', 'Sound for your animation']
COLORS = dict(N='#14143c', W='#ffffff', R='#ff5555', G='#aaaaaa', Y='#ffff55', O='#ff8c1e', E='#2c5a2c', r='#5a2440', g='#44446c')
ART = """
NNNNNNNNNNNNNWNN
NWNNNNNNNNNNNNNN
NNNNNNNNNNRRNNNN
NNNNNNNNNRWWRNNN
NNNNNNNNNWWWWNNN
NNNNNNNNNWGGWNNN
NNNNNNNNNWWWWNNN
NNNNNNNNRWWWWRNN
NNNNNNNNRRWWRRNN
NNNNNNNNNNOONNNN
NNrNNNNNNNYYNNNN
NrggrNNNNNOONNNN
NggggNNNNNNNNNWN
NggggNNNNNNNNNNN
rrggrrNNNNNNNNNN
EEEEEEEEEEEEEEEE""".split()
W = 96


def rocket(x, body, fin, glass):
    im = Image.new('RGBA', (W, W)); g = ImageDraw.Draw(im)
    g.polygon([(x + 6, 56), (x + 1, 64), (x + 11, 64)], fill=fin); g.rectangle([x + 1, 65, x + 11, 79], fill=body); g.rectangle([x + 9, 65, x + 11, 79], fill='#aaaaaa')
    g.ellipse([x + 3, 67, x + 9, 73], fill=glass, outline='#555577'); g.polygon([(x, 73), (x - 4, 82), (x, 82)], fill=fin); g.polygon([(x + 12, 73), (x + 16, 82), (x + 12, 82)], fill=fin)
    g.polygon([(x + 3, 80), (x + 9, 80), (x + 6, 87)], fill='#ff8c1e'); g.polygon([(x + 5, 80), (x + 7, 80), (x + 6, 84)], fill='#ffff55'); return im


def sky():
    im = Image.new('RGBA', (W, W), '#14143c'); g = ImageDraw.Draw(im); r = random.Random(8)
    for _ in range(46): g.point((r.randrange(W), r.randrange(78)), fill=r.choice(('#ffffff', '#8888cc')))
    g.rectangle([0, 88, W, W], fill='#2c5a2c'); g.rectangle([0, 88, W, 88], fill='#55aa55'); return im


def before(d):
    d.sheet((W, W), 24, 12, ('SKY', sky()), ('ROCKET 2', rocket(20, '#ffc8c8', '#5555ff', '#8cffff')), ('ROCKET 1', rocket(20, '#ffffff', '#ff5555', '#8cffff')), name='rockets', cols=5)
    d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.taller(3); d.click(d.layer('ROCKET 1')); d.key('KP_End'); d.key('v'); d.click(d.chip(YELLOW)); d.wait(.4); d.move((2000, 1150))


def film(d):
    x, q, L = d.xcell, d.pane, d.xlane; R1, R2 = 'ROCKET 1', 'ROCKET 2'
    def h(i): g = list(map(int, d.state('XWG'))); return round(g[5 + 2 * (i - 1)] * d.k), round(g[6 + 2 * (i - 1)] * d.k)  # (1-4 the corners TL TR BR BL, 9 the knob, 10 the point it turns about)
    def part(i, fx=.5): b = list(map(int, d.state('XWB'))); return d._mid(tuple(b[1 + 4 * (i - 1):5 + 4 * (i - 1)]), fx, .5)  # (1 OPACITY, 3 the color chip, 4 TINT)
    def chip(): X, y, w, hh, sc = map(int, d.state('ANIMP')[2:7]); c = list(map(int, d.state('ANIMPLP')[1:5])); return round((X + (c[0] + c[2] / 2) * sc / 100) * d.k), round((y + (c[1] + c[3] / 2) * sc / 100) * d.k)  # (LANES)
    def play(s=3.4): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.wait(.3)
    d.say('24 frames. Two rockets on *one* pad, the second behind the first, and nothing moves. You could type keys. Or show DRAW what you mean.', box=SIDE, tail=False); d.wait(1)
    d.say('The small ring in the row of ROCKET 1. A click, and it is [red]{red}: from now on, your tools ==record==.', at=d.xname(R1, 'dot'), box=SIDE); d.click(d.xname(R1, 'dot')); d.wait(1)
    d.say('Frame 1, the *Move tool*, `V`: a small pull to the left, down to the grass. That was a ==key==.', at=q(26, 70), box=SIDE); d.stroke([q(26, 70), q(20, 73)], .8); d.wait(.8)
    d.say('Frame 12: drag it to the top. DRAW writes the second key by itself.', at=x('#', 12), box=SIDE); d.click(x('#', 12)); d.wait(.4); d.stroke([q(20, 73), q(40, 50), q(62, 28)], 1.4); d.wait(.8); play()
    d.say('It flies, but like a lift. The arrow opens its ==lanes==. ROTATE, SCALE X and SCALE Y on frame 1: so the *start* is kept.', at=d.xname(R1, 'arrow'), box=SIDE); d.click(d.xname(R1, 'arrow')); d.wait(.7)
    for n in ('ROTATE', 'SCALEX', 'SCALEY'): d.lane(R1, n, 1); d.wait(.3)
    d.say('Frame 12. The box has handles. The ==red cross== is the point it turns about: pull it into the rocket.', at=h(10), box=LEFT); d.click(x('#', 12)); d.wait(.5); a, b = h(1), h(3); d.stroke([h(10), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)], 1); d.wait(.7)
    d.say('Now the ==knob== above: it turns.', at=h(9), box=LEFT); a, m = h(9), h(10); turn = lambda g: (m[0] + (a[0] - m[0]) * math.cos(g) - (a[1] - m[1]) * math.sin(g), m[1] + (a[0] - m[0]) * math.sin(g) + (a[1] - m[1]) * math.cos(g)); d.stroke([turn(g * .09) for g in range(9)], 1.2); d.wait(.8)
    d.say('And a corner makes it smaller. With `Shift` it keeps its shape.', at=h(3), box=LEFT); a, b = h(3), h(1); d.hold('shift'); d.stroke([a, (a[0] + (b[0] - a[0]) * .22, a[1] + (b[1] - a[1]) * .22)], 1.1); d.let_go('shift'); d.wait(.8)
    d.say('Frame 24. Under the box: ==OPACITY==, down to nothing ...', at=part(1, .5), box=LEFT); d.click(x('#', 24)); d.wait(.5); d.stroke([part(1, .97), part(1, 0)], 1.1); d.wait(.6)
    d.say('... and ==TINT== up. `Shift`-click its color chip: toward your *foreground* color.', at=part(3), box=LEFT); d.hold('shift'); d.click(part(3)); d.let_go('shift'); d.wait(.3); d.stroke([part(4, .02), part(4, .9)], 1); d.wait(.6)
    d.say('Frame 12: both back. Until here, it is all there.', at=x('#', 12), box=LEFT); d.click(x('#', 12)); d.wait(.5); d.stroke([part(1, .02), part(1, 1)], 1); d.stroke([part(4, .9), part(4, 0)], 1); d.wait(.6)
    d.say('Lift off, a turn, smaller and smaller, gone. And *not one pixel* was changed.', box=SIDE, tail=False); play(5)
    d.say('ANIM > ANIMATION PANEL, the button ==LANES==: each value of this frame, as a number.', box=SIDE, tail=False); d.menu('anim', 'ANIMATION PANEL'); d.wait(.8); d.click(x('#', 8)); d.wait(.4); d.click(chip()); d.wait(2)
    d.hush()
    with d.cut(): d.menu('anim', 'ANIMATION PANEL'); d.wait(.6); d.taller(5)
    d.say('The second rocket shall fly the *same way*. In the lanes, from frame 24 back to 1: a *box* over all of these keys. `Ctrl+C`.', at=x('ROCKET 1', 8), box=SIDE); lanes = [n for n in d.LANES if any(p[1] == d._slot(R1) and p[2] == str(d.LANES[n]) for p in d._lines('ANIMXSLN'))]; d.stroke([L(R1, lanes[0], 24), (L(R1, lanes[-1], 1)[0], L(R1, lanes[-1], 1)[1] + 12)], 1.6); d.wait(.3); d.wait(.6); d.key('ctrl+c'); d.wait(.6)
    d.say('ROCKET 2, frame 7, `Ctrl+V`: the whole move, *half a second later*.', at=d.layer(R2), box=SIDE); d.click(d.layer(R2)); d.wait(.4); d.click(x('#', 7)); d.wait(.4); d.key('ctrl+v'); d.wait(1); d.hush()
    with d.cut(): d.click(d.layer(R1)); d.wait(.6); d.click(d.xname(R1, 'arrow')); d.wait(.6); d.taller(-7)
    d.say('Click the red dot again: recording is *off*, and Move moves pixels as before.', at=d.xname(R1, 'dot'), box=SIDE); d.click(d.xname(R1, 'dot')); d.wait(.8)
    d.say('`.` on the number pad: three, two, one ...', box=SIDE, tail=False); d.wait(.8); d.hush(); d.key('KP_Delete'); d.wait(8); d.key('Escape'); d.wait(.6)
