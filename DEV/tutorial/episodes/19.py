"""EP19: the grid, its size, snap, corner or center, free for a moment, the pixel grid, four kinds, whole cells filled."""
TITLE = '19 - Grid and snap'
WHITE, BLUE, RED, GOLD, GREEN, DARK, BROWN = 31, 2, 22, 21, 11, 10, 19
TOP = (380, 84)
SIDE = (1880, 620)
LEARN = ['Show the grid', 'Any cell size', 'Let tools snap to it', 'See single pixels', 'Four kinds of grid']
NEXT = ['Write on your picture', 'Until then: a map of your own island']
COLORS = dict(K='#000000', G='#00a800', B='#5555ff', Y='#ffa800', L='#55ff55')
ART = """
....KKKK........
...KLLLLK.......
..KLLLLLLK......
..KLLLLLLKKKK...
...KLLLLKYYYYK..
....KKKKYYYYYYK.
....KBBBKYYYYK..
...KBBBBBKYYK...
..KBBBBBBBKK....
...KBBBBBKGGK...
....KBBBKGGGGK..
.....KKKGGGGGGK.
.......KGGGGK...
........KGGK....
.........KK.....
................""".split()


def before(d):
    d.new_image('128')


def film(d):
    p = d.px; drag = lambda a, b, s=1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(64, 50))
    d.say('Tiles, windows, a keyboard: many things sit in rows. The [GRID]{gold} helps with that.', box=TOP, tail=False); d.wait(1.6)
    d.say('The apostrophe key, `\'`, shows it and hides it.', at=d.organizer(8), box=(620, 900)); d.key("'"); d.wait(1.6)
    d.say('`.` makes the cells larger, `,` makes them smaller.', box=TOP, tail=False); d.key('.', 6, .2); d.wait(.5); d.key(',', 8, .2); d.wait(.6)
    d.say('__Hold__ `G`, and the arrow keys change width and height apart.', box=TOP, tail=False); d.hold('g'); d.key('Right', 8, .1); d.let_go('g'); d.wait(1)

    d.say('It is only a picture of a grid so far. `;` makes the tools *snap* to it.', box=SIDE, tail=False); d.key(';'); d.key('Shift_L+r'); d.wait(.6)
    d.say('A brick wall: every filled rectangle falls into its cells.', box=SIDE, tail=False)
    for i, c in enumerate((RED, BROWN, GOLD)): d.click(d.chip(c)); x = 18 + i * 32; drag((x + 1, 17), (x + 14, 23), .7)
    for i, c in enumerate((GOLD, RED, BROWN)): d.click(d.chip(c)); x = 18 + i * 32; drag((x + 1, 33), (x + 14, 39), .7)
    d.wait(.6)
    d.say('__Hold__ `Ctrl+Shift` for a moment without it.', box=SIDE, tail=False); d.click(d.chip(BLUE)); d.hold('Control_L'); d.hold('Shift_L'); drag((23, 61), (50, 73)); d.let_go('Shift_L'); d.let_go('Control_L'); d.wait(.8)
    d.say('`/` changes where things snap: to the corners, or to the middle of the cells.', box=SIDE, tail=False); d.key('/'); d.wait(1); d.key('b'); d.key('backslash'); d.key(']', 3, .1); d.click(d.chip(WHITE))
    for q in ((70, 68), (87, 70), (103, 67)): d.click(p(*q)); d.wait(.2)
    d.wait(.8)

    d.hush()
    with d.cut(): d.new_image('32'); d.key('b')
    d.say('There is a second, finer grid: close enough, from 400 % on, every *pixel* has its line. `Shift+\'` takes them away, and brings them back.', box=TOP, tail=False); d.key("shift+'"); d.wait(1.6); d.key("shift+'"); d.wait(1.2)

    d.hush()
    with d.cut(): d.new_image('128')
    d.say('And the grid has four shapes. `Ctrl+\'` goes on to the next: *diagonal* ...', box=TOP, tail=False); d.key("ctrl+'"); d.wait(1.6)
    d.say('... *isometric*, for games seen from above ...', box=TOP, tail=False); d.key("ctrl+'"); d.wait(1.6)
    d.say('... and *hexagons*.', box=TOP, tail=False); d.key("ctrl+'"); d.key('.', 6, .15); d.wait(1.4)
    d.say('EDIT > GRID CELL FILL: now a click of the bucket, `F`, fills a whole cell.', box=SIDE, tail=False); d.menu('edit', 'GRID CELL'); d.key('f'); d.wait(.4)
    for c, spots in ((GREEN, ((40, 40), (56, 48), (56, 32), (72, 40))), (GOLD, ((40, 56), (72, 56))), (DARK, ((56, 64), (88, 48))), (BLUE, ((24, 48), (24, 32), (88, 32)))):
        d.click(d.chip(c))
        for q in spots: d.click(p(*q))
    d.wait(.8)
    d.say('An island! `\'` for the grid, `;` for snap: that is all you need to remember.', box=SIDE, tail=False); d.move(p(118, 110)); d.wait(3)
