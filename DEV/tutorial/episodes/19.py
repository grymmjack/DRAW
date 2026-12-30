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
    for i, c in enumerate((RED, BROWN, GOLD, RED, GOLD, RED, BROWN, GOLD)):
        x, y = 16 + i % 4 * 16, 16 + i // 4 * 8; d.click(d.chip(c)); drag((x + 2, y + 1), (x + 13, y + 6), .6)
    d.wait(.6)
    d.say('A brush snaps, too: its line stays on the grid.', box=SIDE, tail=False); d.key('b'); d.click(d.chip(WHITE)); d.key(']', 2, .1); d.stroke([p(16, 46), p(60, 50), p(96, 46)], 1.6); d.wait(.6)
    d.say('`;` again, and you draw as you like.', box=SIDE, tail=False); d.key(';'); d.click(d.chip(BLUE)); d.stroke([p(16 + i * 2, 66 + (i % 10 - 5 if i // 10 % 2 else 5 - i % 10)) for i in range(41)], 1.8); d.key(';'); d.wait(.6)
    d.say('`/` changes where things snap: to the corners, or to the middle of the cells.', box=SIDE, tail=False); d.key('/'); d.wait(1); d.key('backslash'); d.key(']', 1, .1); d.click(d.chip(WHITE))
    for q in ((22, 91), (39, 93), (55, 90), (72, 92)): d.click(p(*q)); d.wait(.2)
    d.wait(.8)

    d.hush()
    with d.cut(): d.new_image('32'); d.key('b'); d.key('[', 3, .1)
    d.say('There is a second, finer grid: close enough, from 400 % on, every *pixel* has its line. `Shift+\'` takes them away, and brings them back.', box=TOP, tail=False); d.key("shift+'"); d.wait(1.6); d.key("shift+'"); d.wait(1.2)

    d.hush()
    with d.cut(): d.new_image('128'); d.key("'"); d.key('.', 4, .1); d.key('b')
    d.say('And the grid has four shapes. `Ctrl+\'` goes on to the next: *diagonal* ...', box=TOP, tail=False); d.key("ctrl+'"); d.wait(1.6)
    d.say('... *isometric*, for games seen from above ...', box=TOP, tail=False); d.key("ctrl+'"); d.wait(1.6)
    d.say('... and *hexagons*.', box=TOP, tail=False); d.key("ctrl+'"); d.wait(1.4)
    d.say('EDIT > GRID CELL FILL: now a click of the bucket, `F`, fills a whole cell.', box=SIDE, tail=False); d.menu('edit', 'GRID CELL'); d.key('f'); d.wait(.4)
    for c, spots in ((GREEN, ((60, 30), (60, 40), (60, 50), (45, 35), (45, 45), (76, 35), (30, 40))), (DARK, ((76, 45), (92, 40))), (GOLD, ((30, 50), (45, 55), (60, 60), (76, 55), (92, 50))),
                     (BLUE, ((60, 20), (45, 25), (76, 25), (30, 30), (92, 30), (30, 60), (45, 65), (60, 70), (76, 65), (92, 60)))):
        d.click(d.chip(c))
        with d.fast(2):
            for q in spots: d.click(p(*q))
    d.wait(.8)
    d.say('An island! `\'` for the grid, `;` for snap: that is all you need to remember.', box=SIDE, tail=False); d.move(p(118, 110)); d.wait(3)
