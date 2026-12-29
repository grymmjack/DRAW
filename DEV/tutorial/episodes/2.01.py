"""EP2.01: Tool Options: sliders and numbers, brush tips, SOFT, arrows at every line, spokes, slices and rings, the bar on and off."""
import math
TITLE = '2.01 - Tool Options'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, PINK = 31, 0, 2, 22, 21, 11, 28
TOP = (700, 420)  # (the bar above the canvas stays in view)
SIDE = (1880, 760)
LEARN = ["Where a tool's knobs are", 'Sliders and numbers', 'Four brush tips', 'Arrows with every line', 'Targets and stars']
NEXT = ['Polygons and curves', 'Smart shapes', 'Steady lines']
COLORS = dict(K='#000000', W='#ffffff', G='#a8a8a8', B='#5555ff', Y='#ffff55')
ART = """
................
................
.KKKKKKKKKKKKKK.
.KBBBBBYWWWWWWK.
.KBBBBBYWWWWWWK.
.KKKKKKYKKKKKKK.
................
.KKKKKKKKKKKKKK.
.KBBYWWWWWWWWWK.
.KBBYWWWWWWWWWK.
.KKKYKKKKKKKKKK.
................
.KKKKK..KKKKKK..
.KBBBK..KWWWWK..
.KKKKK..KKKKKK..
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px; b = d.bar; drag = lambda a, c, s=1, **k: d.stroke([p(*a), p(*c)], s, **k)
    d.move(p(64, 60))
    d.say('Every tool has its own settings. They are in one place: the row above the canvas, [TOOL OPTIONS]{gold}.', at=b(24, .5), box=TOP); d.wait(2)
    d.say('SIZE is a slider. Drag it, or turn the *wheel* over it. `Shift` and the wheel: ten at a time.', at=b(24, .5), box=TOP)
    d.stroke([b(24, .02), b(24, .35), b(24, .15)], 1.6); d.wait(.4); d.wheel(True, 4, .25); d.wheel(False, 4, .25); d.wait(.6)
    d.say('Double-click the number and type one. It can even count: `6*2+1`.', at=b(24, 1.3), box=TOP); d.double_click(b(24, 1.3)); d.wait(.5); d.key('ctrl+a'); d.type('6*2+1', 200); d.wait(.6); d.key('Return'); d.wait(1)
    d.say('A click with the *middle* button, and it is as it was.', at=b(24, .5), box=TOP); d.click(b(24, .5), 2); d.wait(1)

    d.say('SHAPE: a round tip, a square one, and two slanted ones, like a broad pen.', at=b(28), box=TOP); d.click(b(26)); d.wait(.5); d.click(b(28)); d.key(']', 6, .1); d.click(d.chip(BLUE))
    d.stroke([p(8 + i * 2, 16 + [0, -3, -6, -7, -6, -3, 0, 3, 6, 7, 6, 3][i % 12]) for i in range(56)], 2.4); d.wait(.8)
    d.say('SOFT makes the edge of a round tip fade: a glowing ball in one click.', at=b(30, .5), box=TOP); d.click(b(26)); d.key(']', 9, .08); d.click(b(30, .7)); d.wait(.4); d.click(d.chip(GOLD)); d.click(p(100, 54)); d.wait(1.2)
    d.click(b(30), 2); d.click(b(24), 2); d.click(b(27)); d.wait(.4)

    d.key('l'); d.wait(.6)
    d.say('Another tool, another row. `L`: with END on the arrow, **every** line gets one.', at=b(46), box=TOP); d.click(b(46)); d.click(d.chip(WHITE)); d.key(']', 1, .1)
    for y in (100, 109, 118): drag((8, y), (44, y), .6)
    d.wait(.6)
    d.say('SPOKES turns a line into a star of lines.', at=b(49, .5), box=TOP); d.click(b(45)); d.click(b(49, .5)); d.wait(.3); d.click(d.chip(PINK)); drag((100, 108), (100, 92), 1); d.wait(.8); d.click(b(49, .5), 2)
    d.key('c'); d.wait(.6)
    d.say('`C`, the ellipse, has RINGS and SLICES: a target in one drag.', at=b(59, .3), box=TOP); d.click(b(59, .2)); d.wait(.3); d.click(b(58, .25)); d.click(b(24, .5), 2); d.wait(.4); d.click(d.chip(RED)); drag((14, 36), (50, 72), 1.4, holding=('Shift_L',)); d.wait(1)
    d.say('Fill it, and it is a poster.', box=SIDE, tail=False); d.key('f')
    c, r = (39.5, 61.5), 25.5  # (the circle round the drag's square)
    with d.fast(2):
        for color, at, turn in ((GOLD, .88, 22), (WHITE, .62, 67), (GOLD, .38, 22)):
            d.click(d.chip(color))
            for i in range(4): a = math.radians(turn + 90 * i); d.click(p(round(c[0] + r * at * math.cos(a)), round(c[1] + r * at * math.sin(a))))
    d.wait(1)
    d.say('In the way? VIEW > PANELS > TOOL OPTIONS turns the row off, and on again. You can also drag it to another edge.', box=(1180, 760), tail=False); d.menu('view', 'PANELS', 'TOOL OPTIONS'); d.wait(1.6); d.menu('view', 'PANELS', 'TOOL OPTIONS'); d.wait(1)
    d.say('A new tool in your hand? Look up first: its best tricks are there.', box=SIDE, tail=False); d.move(p(80, 86)); d.wait(3)
