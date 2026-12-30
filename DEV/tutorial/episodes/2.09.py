"""EP2.09: angles with even steps (Ctrl+Shift, SNAP on PIXEL, SNAP ANGLES), the crosshair, SNAP TO OBJECTS, one switch for all: a rocket."""
from PIL import Image, ImageDraw
TITLE = '2.09 - Snapping and clean angles'
WHITE, BLACK, BLUE, RED, GOLD, GREY, NAVY = 31, 0, 2, 22, 21, 16, 1
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Lines that line up', 'Slopes without bumps', 'A crosshair', 'Snap to what is drawn', 'One switch for all']
NEXT = ['Guides and rulers', 'Symmetry and mandalas']
COLORS = dict(K='#000000', W='#ffffff', R='#ff5555', B='#5555ff', G='#a8a8a8')
ART = """
.......KK.......
......KRRK......
.....KRRRRK.....
....KRRRRRRK....
....KWWWWWWK....
....KWWKKWWK....
....KWKBBKWK....
....KWKBBKWK....
....KWWKKWWK....
....KWWWWWWK....
...KKWWWWWWKK...
..KRKWWWWWWKRK..
.KRRKWWWWWWKRRK.
KRRRKGGGGGGKRRRK
KKKKKKKKKKKKKKKK
................""".split()


def before(d):
    im = Image.new('RGBA', (96, 96), '#000054'); g = ImageDraw.Draw(im); g.rectangle((38, 34, 57, 77), fill='#ffffff', outline='#000000')
    d.picture(im, 'rocket'); d.key('b')


def film(d):
    p = d.px; b = d.bar; line = lambda a, c, s=1, **k: d.stroke([p(*a), p(*c)], s, **k)
    d.move(p(48, 50))
    d.say('The body of a rocket. Its nose and its fins need *clean* slopes.', box=(380, 84), tail=False); d.wait(1.8)
    d.say('`L`, and a line by eye. Look at the steps: long, short, long. It has *bumps*.', box=SIDE, tail=False); d.key('l'); d.click(d.chip(WHITE)); line((6, 12), (30, 23))
    with d.near(p(18, 18), 3.5): d.wait(2.4)
    d.say('Tool Options, SNAP. PIXEL means: only slopes whose steps are all *equal*.', at=b(55), box=TOP); d.click(b(55)); d.wait(1)
    d.say('__Hold__ `Ctrl+Shift` while you draw, and the line jumps from one good slope to the next.', box=SIDE, tail=False); line((6, 30), (30, 41), 1.4, holding=('Control_L', 'Shift_L'))
    with d.near(p(18, 36), 3.5): d.wait(2.4)
    d.key('ctrl+z', 2, .4); d.wait(.4)
    d.say('Tired of holding keys? EDIT > SNAPPING > SNAP ANGLES does it all the time.', box=(380, 84), tail=False); d.menu('edit', 'SNAPPING', 'SNAP ANGLES'); d.wait(1)
    d.say('The nose: up two, right one. Both sides meet.', box=SIDE, tail=False); line((38, 34), (47, 16)); line((57, 34), (48, 16)); d.wait(1)

    d.say('Where was the corner? __Hold__ `Shift` and press nothing: a *crosshair* over the whole window.', box=SIDE, tail=False); d.move(p(20, 60)); d.hold('Shift_L'); d.move(p(38, 77), 1.2); d.wait(1.4); d.let_go('Shift_L')
    d.say('SNAP TO OBJECTS is even better: near a corner a mark shows, and the line lands right on it.', box=(380, 84), tail=False); d.menu('edit', 'SNAPPING', 'SNAP TO OBJECTS'); d.wait(.8)
    d.say('Two fins, each from the corner of the body.', box=SIDE, tail=False)
    for a, c, e in (((38, 78), (24, 78), (38, 64)), ((57, 78), (71, 78), (57, 64))): line(a, c, .9); line(c, e, .9)
    d.wait(1)
    d.say('Now the bucket, and a round window.', box=SIDE, tail=False); d.key('f'); d.click(d.chip(RED))
    for q in ((47, 28), (34, 74), (61, 74)): d.click(p(*q)); d.wait(.3)
    d.key('c'); d.click(d.chip(BLUE)); d.stroke([p(42, 42), p(53, 53)], .8); d.wait(1)
    d.say('In the way for once? EDIT > SNAPPING > ALL SNAPPING turns it all off, and on again. It remembers what was on.', box=(380, 84), tail=False); d.menu('edit', 'SNAPPING', 'ALL SNAPPING'); d.wait(1.4)
    d.say('A free hand for the fire.', box=SIDE, tail=False); d.key('b'); d.key(']', 1); d.click(d.chip(GOLD))
    for x, y in ((42, 90), (48, 94), (53, 89)): d.stroke([p(x, 80), p(x + 1, 84), p(x - 1, y)], .4)
    d.wait(.8)
    d.say('Even steps look clean, bumps look like mistakes. Let DRAW count.', box=SIDE, tail=False); d.move(p(80, 40)); d.wait(3)
