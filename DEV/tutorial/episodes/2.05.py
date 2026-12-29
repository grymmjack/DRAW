"""EP2.05: the Spray tool with SPREAD and DENSITY, paint at 10 to 100 percent with the number keys, alpha lock: a night lake."""
from PIL import Image, ImageDraw
TITLE = '2.05 - Spray and see-through paint'
WHITE, BLACK, BLUE, NAVY, PALE, GREY, LGREY = 31, 0, 2, 1, 4, 16, 13
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['The spray can', 'Spread and density', 'Paint at 10 to 100 percent', 'No build-up in a stroke', 'Spray inside a shape']
NEXT = ['Smooth or crisp edges', 'Fill, picker and eraser']
COLORS = dict(K='#000000', R='#ff5555', W='#ffffff', G='#a8a8a8', C='#55ffff')
ART = """
................
..C..C...KK.....
.C.C....KGGK....
..C..C.CKGGK....
.C..C...KKKK....
...C...KRRRRK...
.C...C.KRRRRK...
.......KRWWRK...
.......KRWWRK...
.......KRRRRK...
.......KRRRRK...
.......KRRRRK...
.......KRRRRK...
.......KRRRRK...
.......KKKKKK...
................""".split()


def sky():
    im = Image.new('RGBA', (128, 128), '#000054'); d = ImageDraw.Draw(im); d.rectangle((0, 84, 127, 127), fill='#000000'); d.ellipse((26, 40, 50, 64), fill='#ffffa8'); return im


def rock():
    im = Image.new('RGBA', (128, 128)); ImageDraw.Draw(im).polygon(((74, 100), (82, 72), (94, 62), (108, 70), (118, 100)), fill='#545454', outline='#000000'); return im


def before(d):
    d.layers(('SKY', sky()), ('ROCK', rock())); d.click(d.layer('SKY')); d.click(d.bar(26))


def film(d):
    p = d.px; b = d.bar
    d.move(p(40, 30))
    d.say('A dark evening. The [SPRAY]{gold} can gives it stars and haze: `K`.', at=d.tool('spray'), box=(380, 420)); d.key('k'); d.wait(1.4)
    d.say('A click is a few drops. The longer you hold, the more there are.', box=SIDE, tail=False); d.click(d.chip(WHITE)); d.key(']', 3, .1); d.click(p(20, 14)); d.wait(.5); d.click(p(56, 24)); d.wait(.4); d.stroke([p(92, 14), p(92, 14), p(94, 15)], 1.4); d.wait(.6); d.key('ctrl+z'); d.wait(.4)
    d.say('SPREAD makes the round wider, DENSITY is how many drops. Wide and thin: stars.', at=b(131, .5), box=TOP); d.click(b(131, .9)); d.wait(.4); d.click(b(132, .05)); d.wait(.4); d.stroke([p(8, 12), p(60, 26), p(120, 12), p(120, 30)], 1.6); d.wait(.8)
    d.say('Now a thick blue haze over the water.', box=SIDE, tail=False); d.click(b(131), 2); d.click(b(132), 2); d.click(d.chip(BLUE)); d.key(']', 2, .1); d.stroke([p(2, 86), p(64, 83), p(126, 86)], 2); d.wait(.8)

    d.say('See-through paint: the number keys. `5` is 50 percent, `1` is 10, `0` is all of it.', at=b(31, .5), box=(1000, 420)); d.key('b'); d.key('[', 2, .06); d.click(d.chip(PALE)); d.key('5'); d.wait(1); d.key('3'); d.wait(.6)
    d.say('One stroke may cross itself: it stays *even*.', box=SIDE, tail=False); d.stroke([p(22, 92), p(54, 92), p(26, 99), p(50, 99), p(30, 106), p(46, 106), p(34, 113), p(42, 113)], 2.4); d.wait(.8)
    d.say('A second stroke over it is denser. Moonlight on the water.', box=SIDE, tail=False); d.stroke([p(38, 90), p(38, 115)], 1); d.stroke([p(38, 90), p(38, 108)], .8); d.wait(.8)
    d.say('The rock is a layer of its own. Click its *lock*, and the spray stays on the rock.', at=d.layer('ROCK', 'lock'), box=(1180, 420)); d.key('0'); d.click(d.layer('ROCK')); d.click(d.layer('ROCK', 'lock')); d.key('k'); d.click(d.chip(BLACK)); d.stroke([p(104, 72), p(114, 96), p(90, 98)], 1.4); d.click(d.chip(LGREY)); d.stroke([p(92, 66), p(82, 80), p(80, 94)], 1.2); d.wait(1)
    d.say('`K` sprays, the numbers thin the paint. And `0`, so that the next picture has full colors.', box=SIDE, tail=False); d.key('0'); d.move(p(50, 60)); d.wait(3)
