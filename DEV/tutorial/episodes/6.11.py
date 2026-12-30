"""EP6.11: a weather page on a teletext layer: brush, Sixel Pencil, BIG LETTERS, SHOW CODES, a clash mended, FLASH, CONCEAL, a .tti and a flashing GIF."""
import os
from PIL import Image
TITLE = '6.11 - A teletext page'
TOP = (640, 140)
LOW = (640, 1160)
LEARN = ['Start a page', 'Paint in blocks', 'Type on it', 'When colors clash', 'Hidden and flashing', 'Save it']
NEXT = ['ANSI art, your first screen', 'Draw a RIP screen', 'Art for old computers']
COLORS = dict(K='#000000', G='#00ff00', Y='#ffff00', W='#ffffff', C='#00ffff', R='#ff0000')
ART = """
KKKKKKKKKKKKKKKK
KCKCKCCKCCKCKCKK
KCCCKCKKCCKCKCKK
KKKKKKKKKKKKKKKK
KKKKKGGKKKKKKKKK
KKGGGGGGGKKYYYKK
KGGGYYGGGKKKKKKK
KGGGYYGGGKKWWWWK
KKGGGGGGKKKKKKKK
KKKGGGGGGKKWWKKK
KKWWWGGGGKKKKKKK
KWWWWWGGGKKKKKKK
KKKKGGGGKKKKKKKK
KKKKKGGKKKKKKKKK
KRRRRRRRRRRRRRKK
KKKKKKKKKKKKKKKK""".split()
ISLE = [(60, 190), (100, 165), (150, 172), (190, 150), (230, 180), (235, 230), (215, 270), (230, 320), (190, 370), (140, 380), (110, 350), (120, 300), (80, 270), (60, 230), (60, 190), (80, 176), (100, 165), (120, 168)]


def before(d): d.picture(Image.new('RGBA', (320, 200), '#101028'), 'PAGE')


def film(d):
    p, o = d.px, d.props
    mend = lambda dx: (lambda q: (q[0] + dx, q[1] - 54))(o('DOUBLE'))
    d.say('Before the web, a *television* had pages: weather, news, football. `Ctrl+N`, SYSTEMS, ==TELETEXT==.', box=(420, 130), tail=False); d.key('ctrl+n'); d.wait(1.2)
    with d.cut(): d._dont_save()
    d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('TELETEXT')); d.wait(2.2); d.hush()
    with d.cut():
        q = [l.split() for l in open(d.dump, encoding='latin-1') if l.startswith('WIN preview')]
        if q: x, y, w, h = map(int, q[0][2:6]); d.click(((x + w - 4) * d.k, (y + 4) * d.k)); d.wait(.6)
        d.fit(); d.key('b'); d.wait(.4)
    d.say('40 x 25 cells, 8 colors. As wide as on a television, for that DRAW shows its true pixel shape.', at=d.layer('', 'name'), box=TOP); d.wait(1)
    d.say('Paint with any tool. An island in green, `B` and `F`: it comes out in small *blocks*, six to a cell.', at=p(150, 160), box=TOP); d.click(d.chip(2)); d.wait(.3); d.stroke([p(*a) for a in ISLE], 2.4); d.key('f'); d.wait(.3); d.click(p(150, 260)); d.wait(1)
    d.say('A yellow sun over it, `Shift+C`.', box=TOP, tail=False); d.key('shift+c'); d.wait(.3); d.click(d.chip(6)); d.stroke([p(120, 195), p(170, 250)], .9); d.wait(1)
    d.say('The ==Sixel Pencil== sets one block at a time: rays for the sun. (TOOLS or the TELETEXT workspace.)', box=TOP, tail=False)
    with d.cut(): d.run('SIXEL PENCIL'); d.wait(.6)
    for x, y in ((99, 223), (189, 223), (147, 177), (147, 270), (111, 190), (183, 190)): d.click(p(x, y)); d.wait(.35)
    d.wait(.4)
    d.say('`T` for words. BIG LETTERS makes them of blocks: the title.', at=o('BIG'), box=TOP); d.key('t'); d.wait(.3); d.click(o('BIG')); d.click(d.chip(3)); d.wait(.3); d.click(p(20, 30)); d.type('WEATHER', 200); d.key('Escape'); d.click(o('BIG')); d.wait(.8)
    d.say('Without it, letters as the television has them.', at=p(300, 210), box=LOW); d.click(d.chip(6)); d.click(p(300, 170)); d.type('TODAY', 120); d.key('Return'); d.click(d.chip(7)); d.type('SUN   21', 120); d.key('Return', 2); d.click(d.chip(6)); d.type('TOMORROW', 120); d.key('Return'); d.click(d.chip(7)); d.type('CLOUDS 18', 120); d.key('Escape'); d.wait(.8)
    d.say('A white cloud half over the coast ... and *orange frames*.', at=p(100, 340), box=LOW); d.key('shift+c'); d.wait(.3); d.stroke([p(70, 310), p(130, 340)], .8); d.stroke([p(100, 292), p(160, 340)], .8); d.wait(1.4)
    d.say('Why? SHOW CODES: each change of color is a *code*, and it takes a cell. In the frames there is no room for one.', at=o('SHOW'), box=LOW); d.click(o('SHOW')); d.wait(3); d.click(o('SHOW')); d.wait(.6)
    d.say('RECOLOR gives such a cell one color. If one is left, ACCEPT keeps it as it is: *no frame* any more.', at=mend(185), box=LOW); d.click(mend(185)); d.wait(1.6); d.click(mend(300)); d.wait(1.6)
    d.say('FLASH is for what you write from now on. A warning, in red.', at=o('FLASH'), box=LOW); d.key('t'); d.wait(.3); d.click(o('FLASH')); d.click(d.chip(4)); d.wait(.3); d.click(p(60, 430)); d.type('STORM IN THE NORTH', 110); d.key('Escape'); d.click(o('FLASH')); d.wait(1.5)
    d.say('CONCEAL hides it, for the answer of a joke. REVEAL is the button on the remote control.', at=o('CONCEAL'), box=LOW); d.click(o('CONCEAL')); d.click(d.chip(3)); d.wait(.3); d.click(p(60, 470)); d.type('TAKE THE UMBRELLA', 110); d.key('Escape'); d.click(o('CONCEAL')); d.wait(1); d.click(o('REVEAL')); d.wait(1.8); d.click(o('REVEAL')); d.wait(.8)
    at = os.path.join(d.home, 'teletext'); os.makedirs(at, exist_ok=True); g = os.path.join(at, 'weather.gif')
    d.move(o('REVEAL')); d.wheel(False, 8, .1); d.wait(.6)
    d.say('EXPORT: ==.tti== for teletext programs, .t42 for a real transmitter, or ==.gif==, and it flashes everywhere.', at=o('EXPORT'), box=LOW); d.click(o('EXPORT')); d.save_as(g, 14); d.wait(1.4); d.hush()
    d.show(g, 5)
