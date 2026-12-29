"""EP2.02: the Polygon tool and its filled twin, the Bezier tool: corners, round points, moving points and handles, a closed shape."""
TITLE = '2.02 - Polygons and curves'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, DARK, GREY = 31, 0, 2, 22, 21, 11, 10, 13
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Click out a shape', 'Filled polygons', 'Smooth curves', 'Change a curve', 'Close a shape']
NEXT = ['Smart shapes', 'Dice, arrows and solid letters']
COLORS = dict(K='#000000', W='#ffffff', G='#a8a8a8', B='#5555ff', S='#55ffff')
ART = """
................
.......K........
......KWK.......
.....KWWWK......
.....KWGWK...K..
....KWGGGK..KWK.
....KGGGGGKKWWK.
...KGGGGGGKWGGGK
..KGGGGGGGGKGGGK
..KGGGGGGGGGKGGK
.KGGGGGGGGGGGKGG
KKKKKKKKKKKKKKKK
BBBSSBBBBBSSBBBB
BBBBBBSSBBBBBBBB
BSSBBBBBBBBSSBBB
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px; drag = lambda a, b, s=1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(64, 40))
    d.say('Not everything is a box or a circle. Today: [POLYGONS]{gold} and [CURVES]{gold}.', box=TOP, tail=False); d.wait(1.8)
    d.say('`P` is the Polygon. Click, click, click: every click is a corner, and a line follows you.', at=d.tool('polygon'), box=TOP); d.key('p'); d.key(']', 2, .1)
    for q in ((8, 90), (34, 38), (44, 54), (54, 44), (78, 90)): d.click(p(*q)); d.wait(.25)
    d.say('A click on the *first* corner closes it.', box=SIDE, tail=False); d.click(p(8, 90)); d.wait(.5); d.key('Return'); d.wait(.8)
    d.say('`Shift+P` is the same, **filled**. `Enter` closes this one. A second mountain:', at=d.tool('polygon-filled'), box=TOP); d.key('Shift_L+p'); d.click(d.chip(GREY))
    for q in ((64, 90), (92, 50), (100, 60), (120, 90)): d.click(p(*q)); d.wait(.25)
    d.key('Return'); d.wait(.8)
    d.say('__Hold__ `Ctrl+Shift`, and the next side jumps to a clean angle.', box=SIDE, tail=False); d.key('p'); d.click(d.chip(WHITE)); d.click(p(20, 12)); d.hold('Control_L'); d.hold('Shift_L'); d.click(p(40, 13)); d.click(p(49, 24)); d.let_go('Shift_L'); d.let_go('Control_L'); d.key('Return'); d.wait(1); d.key('ctrl+z'); d.wait(.6)

    d.say('`Q` is the [BEZIER]{gold} tool, for smooth lines. Press and *drag*: a round point, with two handles.', at=d.tool('bezier'), box=TOP); d.key('q'); d.click(d.chip(BLUE)); drag((0, 104), (12, 96), 1); drag((44, 106), (56, 114), 1); d.wait(.4)
    d.say('Two more, and there is a wave.', box=SIDE, tail=False); drag((84, 104), (96, 96), .9); drag((127, 106), (127, 112), .8); d.wait(.6)
    d.say('Not yet right? A point can be **dragged** to a better place ...', box=SIDE, tail=False); drag((84, 104), (80, 110), 1.2); d.wait(.6)
    d.say('... and a handle bends the curve.', box=SIDE, tail=False); drag((56, 114), (58, 122), 1.2); d.wait(.8)
    d.say('`Enter`, and it is paint. `Esc` would throw it away.', box=SIDE, tail=False); d.key('Return'); d.wait(1)
    d.say('A click on the first point closes a curve, too: a cloud like a leaf.', box=SIDE, tail=False); d.click(d.chip(WHITE)); drag((76, 22), (90, 10), .9); drag((116, 22), (108, 32), .9); d.click(p(76, 22)); d.wait(.6); d.key('Return'); d.wait(.6)
    d.say('`F` fills whatever is closed.', box=SIDE, tail=False); d.key('f'); d.click(p(98, 21)); d.wait(.4); d.click(d.chip(DARK)); d.click(p(36, 70)); d.wait(.4); d.click(d.chip(BLUE)); d.click(p(64, 124)); d.wait(1)
    d.say('`P` for corners, `Q` for curves, `Enter` when you are done.', box=SIDE, tail=False); d.move(p(110, 40)); d.wait(3)
