"""EP05: Line, Rectangle, Ellipse, their filled twins, Shift / Ctrl+Shift / Space while dragging; a house in the sun."""
TITLE = '05 - Lines, rectangles, ellipses'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, BROWN = 31, 0, 2, 22, 21, 11, 19
TOP = (380, 84)  # a bubble over the canvas, beside the toolbox
SIDE = (1880, 520)  # one beside the canvas
LEARN = ['Lines at clean angles', 'Boxes and circles', 'Outline or filled', 'Draw from the center', 'Move it as you draw', 'A house in the sun']
NEXT = ['Fill, picker and eraser', 'Polygons, curves and smart shapes', 'Until then: give the house a tree']
COLORS = dict(G='#55ff55', R='#ff5555', K='#000000', B='#5555ff', W='#ffffff', Y='#ffa800')
ART = """
.............YY.
.............YY.
......KK........
.....KRRK.......
....KRRRRK......
...KRRRRRRK.....
..KRRRRRRRRK....
.KKKKKKKKKKKK...
..KWWWWWWWWK....
..KWBBWWKKWK....
..KWBBWWKKWK....
..KWWWWWKKWK....
..KWWWWWKKWK....
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG
................""".split()


def before(d):
    d.new_image('128')


def film(d):
    p = d.px; drag = lambda a, b, **k: d.stroke([p(*a), p(*b)], 1.1, **k)
    SHIFT, CTRL = 'Shift_L', 'Control_L'
    d.move(p(64, 40))
    d.say('Clean shapes: the [LINE]{gold}, the [RECTANGLE]{gold} and the [ELLIPSE]{gold}.', box=TOP, tail=False); d.wait(1.6)

    d.say('`L` is the Line. Press, drag, let go.', at=d.tool('line'), box=TOP)
    d.key('l'); d.check(TOOL='LINE'); drag((12, 14), (58, 30)); d.wait(.3)
    d.say('__Hold__ `Shift` while you drag: level or upright. `Ctrl+Shift`: steps of 45 degrees.', box=SIDE, tail=False)
    d.stroke([p(12, 38), p(40, 42), p(58, 36)], 1.6, holding=(SHIFT,))
    d.stroke([p(12, 66), p(40, 44)], 1.4, holding=(CTRL, SHIFT)); d.wait(.4)
    d.say('Press `E` while you drag, and the end gets an arrow head.', box=SIDE, tail=False)
    drag((62, 60), (112, 60), tap=('e',)); d.wait(.8)

    d.say('`R` is the Rectangle, `C` the Ellipse. With `Shift+R` and `Shift+C` they are **filled**.', at=d.tool('rect'), box=TOP)
    d.click(d.chip(RED)); d.key('r'); d.check(TOOL='RECT'); drag((12, 76), (34, 94))
    d.key('Shift_L+r'); d.check(TOOL='RECT FILLED'); drag((40, 76), (62, 94))
    d.click(d.chip(BLUE)); d.key('c'); d.check(TOOL='ELLIPSE'); drag((68, 76), (90, 94))
    d.key('Shift_L+c'); d.check(TOOL='ELLIPSE FILLED'); drag((96, 76), (118, 94)); d.wait(.4)
    d.say('Start to drag, then hold `Shift`: a square, a circle. Hold `Ctrl`: it grows from the center.', box=SIDE, tail=False)
    d.click(d.chip(GOLD)); d.key('r'); drag((12, 102), (26, 114), holding=(SHIFT,))
    d.key('c'); d.stroke([p(51, 111), p(60, 120)], 1.6, holding=(CTRL,)); d.wait(.8)

    d.say('Now a house. `Ctrl+N` for a new picture.', box=TOP, tail=False); d.new_image('128')
    d.say('`Shift+R`: the ground and the wall.', at=d.tool('rect-filled'), box=TOP)
    d.key('Shift_L+r'); d.check(TOOL='RECT FILLED'); d.click(d.chip(GREEN)); drag((4, 104), (123, 120))
    d.click(d.chip(WHITE)); drag((24, 60), (83, 103))
    d.say('`L`: the roof.', at=d.tool('line'), box=TOP)
    d.key('l'); d.click(d.chip(RED)); drag((18, 60), (54, 32)); drag((54, 32), (90, 60)); d.stroke([p(18, 60), p(90, 60)], 1, holding=(SHIFT,))
    d.say('A window: `R`, and *before* you let go, the arrow keys divide it into panes.', box=SIDE, tail=False)
    d.key('r'); d.click(d.chip(BLUE)); drag((32, 70), (50, 88), tap=('Right', 'Down')); d.wait(.6)
    d.say('The door.', box=SIDE, tail=False); d.key('Shift_L+r'); d.click(d.chip(BROWN)); drag((62, 78), (74, 103))
    d.say('The sun: `Shift+C`, and `Shift` for a circle. In the wrong place? Hold `Space` too, and it moves.', box=SIDE, tail=False)
    d.key('Shift_L+c'); d.click(d.chip(GOLD)); d.stroke([p(84, 14), p(96, 26), p(96, 26)], 1.2, holding=(SHIFT,), carry=p(112, 28)); d.wait(.4)
    d.say('And its rays: `L` with `Ctrl+Shift`.', box=SIDE, tail=False); d.key('l')
    for a, b in (((94, 24), (86, 24)), ((97, 34), (91, 40)), ((106, 38), (106, 47))): d.stroke([p(*a), p(*b)], .8, holding=(CTRL, SHIFT))
    d.wait(.4)
    d.say('`L`, `R`, `C`, and `Shift` for the filled ones: that is all it takes.', box=SIDE, tail=False); d.move(p(120, 92)); d.wait(3.5)
