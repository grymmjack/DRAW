"""EP10.08: a ZX SPECTRUM canvas with its rules: cells change, a hill along the cells, rules off, clashes, MAKE LEGAL; GAME BOY's four shades."""
TITLE = '10.08 - Paint by the rules of a machine'
TOP = (380, 1190)
LEARN = ['A canvas with rules', 'Two colors in a cell', 'Rules off, and on', 'See the clashes', 'Make a picture legal']
NEXT = ['Art for old computers', 'Start a new picture', 'Palette Ops']
COLORS = dict(B='#0000d8', Y='#ffff00', R='#d80000', G='#00d800', K='#000000', W='#ffffff', C='#00d8d8')
ART = """
BBBBBBBBBBBBBBBB
BBBBBBBYYBBBBBBB
BBBBBYYYYYYBBBBB
BBBBYYYYYYYYBBBB
BBBYYYYYYYYYYBBB
BBBYYYYYYYYYYBBB
RRRRRRRRYYYYYYYY
RRRRRRRRYYYYYYYY
KKKKKKKKYYYYYYYY
KKKKKKKKYYYYYYYY
BBBBYYYYYYYYBBBB
BBBBBYYYYYYBBBBB
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG""".split()


def before(d):
    d.new_image('32'); d.move((1500, 1350))


def chip(d):
    x, w = map(int, d.state('SYSD')[2:4]); return round((x + w / 2) * d.k), 6 * d.k


def film(d):
    p = d.px; w = d.win; drag = lambda a, b, s=1.2, **k: d.stroke([p(*a), p(*b)], s, **k); top = (640, 150)
    d.say('An old machine is not only few colors. It has *rules*. DRAW can keep them for you, while you paint.', box=TOP, tail=False)
    d.key('ctrl+n'); d.wait(1); d._dont_save(); d.click(d.field('TAB1')); d.wait(1); at = d.system('ZX SPECTRUM'); d.click(at); d.wait(1.6); d.double_click(at); d.wait(1.4)
    d.say('A canvas for the ==ZX SPECTRUM==. The name up here says that its rules are on.', at=chip(d), box=top); d.wait(1.6)
    d.say('Blue for the sky, and a yellow sun ...', at=p(128, 80), box=TOP); d.key('f'); d.click(d.chip(9)); d.wait(.3); d.click(p(40, 40)); d.wait(.8); d.key('shift+c'); d.click(d.chip(14)); drag((90, 36), (166, 112), 1.2, holding=('shift',)); d.wait(1)
    d.say('... and now *red*, right along its edge.', at=p(90, 76), box=TOP); d.key('b'); d.key(']', 3, .1); d.click(d.chip(10)); d.stroke([p(122, 32), p(100, 46), p(91, 66), p(92, 86), p(104, 104), p(124, 113)], 2.8); d.wait(1)
    d.hush()
    with d.near(p(92, 78), 3.4): d.wait(3)
    d.say('Whole blocks have changed! A cell of 8 x 8 holds *two* colors. The new one wins, an old one goes.', at=p(92, 78), box=TOP); d.wait(2)
    d.say('So the trick is to go *along the cells*. A meadow that ends on one stays clean.', at=p(128, 160), box=top); d.key('shift+r'); d.click(d.chip(12)); drag((0, 144), (255, 191), 1.4); d.wait(1.4)
    d.say('A click on the name: rules *off*. Now you may paint what you like ...', at=chip(d), box=top); d.click(chip(d)); d.wait(1)
    d.key('b'); [(d.click(d.chip(c)), drag((190, y), (240, y + 14), .9)) for c, y in ((11, 40), (13, 45), (15, 50))]; d.wait(1)
    d.say('... and red lines show each cell that breaks the rules. VIEW > ==SYSTEM CLASHES== hides them.', at=p(214, 52), box=TOP); d.wait(2.4)
    d.say('IMAGE > ==MAKE LEGAL==. Before, and after: DRAW finds the smallest change.', box=(1350, 960), tail=False); d.menu('image', 'MAKE LEGAL'); d.wait(3)
    d.say('==DITHER==: ORDERED mixes what the machine does not have. ==OK==.', at=w('DI_ORDERED'), box=(1350, 960)); d.click(w('DI_ORDERED')); d.wait(2); d.click(w('OK')); d.wait(1.6)
    d.say('No more red lines. The rules on again, and it stays like that.', at=chip(d), box=top); d.click(chip(d)); d.wait(2); print(d._window(), d._up('.legal', 'SLD 1')); d.hush()
    with d.cut(): d.key('ctrl+n'); d.wait(1); d._dont_save(); d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('GAME BOY')); d.wait(1.4)
    d.say('Each machine has its own. The *GAME BOY*: no cells, but four shades for *all* of the picture.', at=d.chip(1), box=TOP); d.key('shift+c')
    for c, a, b in ((3, (30, 30), (110, 110)), (2, (42, 42), (98, 98)), (1, (54, 54), (86, 86)), (0, (64, 64), (76, 76))): d.click(d.chip(c)); drag(a, b, .8, holding=('shift',))
    d.wait(2)
