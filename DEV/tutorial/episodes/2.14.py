"""EP2.14: isometric grid and GRID CELL FILL: a cube from six clicks, copies of its layer stacked, a group moved."""
TITLE = '2.14 - Isometric blocks'
WHITE, BLACK, PALE, BLUE, NAVY, GOLD = 31, 0, 4, 2, 1, 21
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['The isometric grid', 'Fill whole cells', 'Three tones make a cube', 'Stack cubes', 'Move a whole building']
NEXT = ['Copy over and take spots out', 'Grid and snap']
COLORS = dict(P='#aaaaff', B='#5555ff', N='#0000aa')
ART = """
................
.......PP.......
.....PPPPPP.....
...PPPPPPPPPP...
.PPPPPPPPPPPPPP.
.BBPPPPPPPPPPNN.
.BBBBPPPPPPNNNN.
.BBBBBBPPNNNNNN.
.BBBBBBBNNNNNNN.
.BBBBBBBNNNNNNN.
.BBBBBBBNNNNNNN.
.BBBBBBBNNNNNNN.
...BBBBBNNNNN...
.....BBBNNN.....
.......BN.......
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px
    d.move(p(64, 40))
    d.say('A house in a game, seen from above and from the side: that view is called [isometric]{gold}.', box=TOP, tail=False); d.wait(1.8)
    d.say('`\'` shows the grid, `Ctrl+\'` twice makes it isometric. `.` for larger cells.', box=TOP, tail=False); d.key("'"); d.wait(.6); d.key("ctrl+'"); d.wait(.8); d.key("ctrl+'"); d.wait(.6); 
    while int(d.state('GRID')[0]) < 16: d.key('.'); d.wait(.25)
    d.wait(1.2)
    x, c, w = 64, 88, 16                                # the middle of the top face, and a cell
    d.say('EDIT > GRID CELL FILL: the bucket fills one *triangle* with each click.', box=SIDE, tail=False); d.menu('edit', 'GRID CELL'); d.key('f'); d.wait(1)
    d.say('Light on top: **two** clicks.', box=SIDE, tail=False); d.click(d.chip(PALE)); d.click(p(x - 5, c)); d.wait(.4); d.click(p(x + 5, c)); d.wait(.8)
    d.say('A middle tone on the left, two more ...', box=SIDE, tail=False); d.click(d.chip(BLUE)); d.click(p(x - 11, c + 8)); d.wait(.4); d.click(p(x - 5, c + 16)); d.wait(.6)
    d.say('... a dark one on the right. Six clicks, one cube.', box=SIDE, tail=False); d.click(d.chip(NAVY)); d.click(p(x + 11, c + 8)); d.wait(.4); d.click(p(x + 5, c + 16)); d.wait(1.6)
    move = lambda a, b, s=1.2: d.stroke([p(*a), p(*b)], s)
    with d.cut(): d.hush(); d.rename('', 'FIRST'); d.key("'")
    d.say('Now we build. `Ctrl+Shift+D` copies the layer, `V` moves the copy: half a cube to the left, a quarter down.', box=SIDE, tail=False); d.key('ctrl+shift+d'); d.wait(.5); d.rename('', 'FRONT'); d.key('v'); move((x, c + 10), (x - 16, c + 18)); d.wait(1.2)
    d.say('Another one, *behind* the first. That looks wrong ...', box=SIDE, tail=False); d.click(d.layer('FIRST')); d.key('ctrl+shift+d'); d.wait(.5); d.rename('', 'BACK'); d.key('v'); move((x, c + 10), (x + 16, c + 2)); d.wait(1.6)
    d.say('... because what is higher in LAYERS covers the rest. Drag it to the bottom.', at=d.layer('BACK'), box=(1180, 420)); a, b = d.layer('BACK'), d.layer('FIRST'); d.stroke([a, (b[0], b[1] + 16)], 1.2); d.wait(1.6)
    d.say('And one on top: a whole cell up.', box=SIDE, tail=False); d.click(d.layer('FIRST')); d.key('ctrl+shift+d'); d.wait(.5); d.rename('', 'TOP'); d.key('v'); move((x, c + 10), (x, c - 6)); d.wait(1.4)
    d.say('`Ctrl`+click takes all four layers, `Ctrl+Shift+G` makes them a **group**.', at=d.layer('TOP'), box=(1180, 520)); d.hold('Control_L')
    for n in ('FRONT', 'FIRST', 'BACK'): d.click(d.layer(n)); d.wait(.2)
    d.let_go('Control_L'); d.wait(.5); d.key('ctrl+shift+g'); d.wait(1.4)
    d.say('One drag, and the whole building goes.', box=SIDE, tail=False); d.key('v'); move((x, c + 10), (x - 18, c - 14), 1.4); d.wait(.6); move((x - 18, c - 14), (x + 4, c - 14), 1.2); d.wait(1.2)
    d.say('Three tones and six clicks. The rest is copies.', box=TOP, tail=False); d.move(p(110, 118)); d.wait(3)
