"""EP14: what a layer is: sky, hill, tree, each on its own; name, order, duplicate, delete."""
TITLE = '14 - Layers, the basics'
WHITE, BLUE, GREEN, DARK, BROWN, GOLD = 31, 2, 11, 10, 19, 21
TOP = (380, 84)
SIDE = (1300, 760)  # below the rows, left of the panel
LEARN = ['What a layer is', 'Make and name one', 'Put them in order', 'Duplicate and delete', 'The menu of a row']
NEXT = ['Hide, fade and lock layers', 'Move tool and smart guides']
COLORS = dict(K='#000000', B='#5555ff', G='#00a800', Y='#ffa800', W='#ffffff')
ART = """
......KK........
....KKYYKK......
..KKYYYYYYKK....
KKYYYYYYYYYYKK..
..KKYYYYYYKK....
KKBBKKYYKKBBKK..
KBBBBBKKBBBBBK..
..KKBBBBBBKK....
KKGGKKBBKKGGKK..
KGGGGGKKGGGGGK..
..KKGGGGGGKK....
....KKGGKK......
......KK........
................
................
................""".split()


def before(d):
    d.new_image('64')


def film(d):
    p = d.px; drag = lambda a, b, s=.8, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(32, 30))
    d.say('Layers are like sheets of glass: one over the other, and you paint on one at a time.', box=TOP, tail=False); d.wait(2)
    d.say('They are in the [LAYERS]{gold} panel. The top row is on top of the picture. `Ctrl+L` hides the panel, and shows it.', at=d.layer(''), box=(1300, 300)); d.wait(2.4)
    d.say('First the sky, on the layer that is there already.', box=TOP, tail=False); d.key('Shift_L+r'); d.click(d.chip(BLUE)); drag((0, 0), (63, 63)); d.key('b'); d.key('backslash'); d.key(']', 3, .12); d.click(d.chip(WHITE)); drag((36, 10), (52, 10)); d.click(p(44, 7)); d.wait(.5)
    d.say('`Ctrl+Shift+N`: a new layer. It is empty, so you still see the sky.', box=TOP, tail=False); d.key('ctrl+shift+n'); d.wait(1.4)
    d.say('Double-click its name, and type a better one.', at=d.layer(''), box=(1300, 300)); d.double_click(d.layer('')); d.wait(.4); d.key('ctrl+a'); d.type('HILL', 160); d.key('Return'); d.wait(.8)
    d.say('A green hill. The sky below is *not* touched.', box=TOP, tail=False); d.key('Shift_L+c'); d.click(d.chip(GREEN)); drag((-10, 40), (73, 90)); d.wait(.8)
    d.say('And one more layer, for a tree.', box=TOP, tail=False); d.key('ctrl+shift+n'); d.wait(.6); d.rename('', 'TREE')
    d.key('Shift_L+r'); d.click(d.chip(BROWN)); drag((17, 36), (20, 50)); d.key('Shift_L+c'); d.click(d.chip(DARK)); drag((9, 18), (28, 38)); d.wait(.8)

    d.say('Drag its row *below* the HILL. The line shows where it will land.', at=d.layer('HILL'), box=(1300, 300))
    a, b = d.layer('TREE'), d.layer('HILL'); d.stroke([a, (b[0], b[1] + 16)], 1.6); d.wait(1)
    d.say('Now the tree stands **behind** the hill.', box=SIDE, tail=False); d.wait(1.6)
    d.say('The keys for it: `Ctrl+PgUp` one up, `Ctrl+PgDn` one down.', box=SIDE, tail=False); d.key('ctrl+Prior'); d.wait(1.2); d.key('ctrl+Next'); d.wait(1.2); d.key('ctrl+Prior'); d.wait(.8)
    d.say('`Ctrl+Shift+D`: a second tree, on a layer of its own.', box=SIDE, tail=False); d.key('ctrl+shift+d'); d.wait(1)
    d.say('`V` is the Move tool. It moves the whole layer, and *only* that one.', at=d.tool('move'), box=TOP); d.key('v'); drag((18, 28), (46, 24), 1.2); d.key('Return'); d.wait(1)
    d.say('A *right*-click on a row opens its menu: RENAME, DUPLICATE, MERGE DOWN, DELETE and more.', box=(1180, 760), tail=False); d.right_click(d.layer('HILL')); d.wait(2.6); d.key('Escape'); d.wait(.5)
    d.say('`Ctrl+Shift+Delete` takes the layer away ...', box=SIDE, tail=False); d.click(d.layer('HILL')); d.key('ctrl+shift+Delete'); d.wait(1.2)
    d.say('... and `Ctrl+Z` brings it back.', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(1.4)
    d.say('One thing, one layer. Then you can change your mind about each of them.', box=SIDE, tail=False); d.move(p(56, 56)); d.wait(3)
