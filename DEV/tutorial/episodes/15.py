"""EP15: the eye, one layer alone, opacity in the row, OPACITY LOCK to shade inside the shape, the layer bar."""
from PIL import Image, ImageDraw
TITLE = '15 - Hide, fade and lock layers'
WHITE, GREEN, DARK, PALE, GOLD = 31, 11, 10, 12, 21
TOP = (380, 84)
SIDE = (1240, 860)
ROW = (1180, 420)
LEARN = ['Hide and show', 'See one layer alone', 'Make it see-through', 'Shade inside the shape', 'Lock the others']
NEXT = ['Flip, turn and double', 'Move tool and smart guides']
COLORS = dict(K='#000000', W='#ffffff', B='#5555ff')
ART = """
................
................
.....KKKKKK.....
...KKWWWWWWKK...
..KWWWKKKKWWWK..
.KWWWKBBBBKWWWK.
KWWWKBBKKBBKWWWK
KWWWKBKKKKBKWWWK
KWWWKBKKKKBKWWWK
KWWWKBBKKBBKWWWK
.KWWWKBBBBKWWWK.
..KWWWKKKKWWWK..
...KKWWWWWWKK...
.....KKKKKK.....
................
................""".split()


def wall():
    im = Image.new('RGBA', (64, 64), '#555555'); d = ImageDraw.Draw(im)
    for y in range(0, 64, 8):
        d.line((0, y, 63, y), fill='#000000')
        for x in range((y // 8 % 2) * 8, 64, 16): d.line((x, y, x, y + 7), fill='#000000')
    d.rectangle((0, 56, 63, 63), fill='#783c00'); d.line((0, 56, 63, 56), fill='#000000')
    return im


def torch():
    im = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(im)
    for x in (8, 53): d.rectangle((x, 24, x + 2, 34), fill='#a85400'); d.ellipse((x - 2, 14, x + 4, 25), fill='#ff5555'); d.ellipse((x - 1, 18, x + 3, 25), fill='#ffff55')
    return im


def slime():
    im = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(im); g = '#55ff55'
    d.ellipse((16, 20, 47, 56), fill=g); d.rectangle((16, 38, 47, 55), fill=g); d.polygon(((20, 26), (22, 14), (28, 22)), fill=g); d.polygon(((43, 26), (41, 14), (35, 22)), fill=g)
    for x in (24, 35): d.rectangle((x, 30, x + 5, 36), fill='#ffffff'); d.rectangle((x + 2, 32, x + 4, 36), fill='#000000')
    d.line((26, 43, 38, 43), fill='#000000'); d.point(((25, 42), (39, 42)), fill='#000000')
    return im


def before(d):
    d.new_image('64'); d.layers(('WALL', wall()), ('TORCHES', torch()), ('SLIME', slime()))


def film(d):
    p = d.px; drag = lambda pts, s=.8, **k: d.stroke([p(*q) for q in pts], s, **k)
    d.move(p(32, 50))
    d.say('Three layers: a wall, two torches, a slime.', at=d.layer('SLIME'), box=ROW); d.wait(1.8)
    d.say('Click the *eye* of a row, and the layer is hidden. Again: there it is.', at=d.layer('SLIME', 'eye'), box=ROW); d.click(d.layer('SLIME', 'eye')); d.wait(1); d.click(d.layer('SLIME', 'eye')); d.wait(.8)
    d.say('Press on one eye and drag over the others: all in one go.', at=d.layer('TORCHES', 'eye'), box=ROW); d.stroke([d.layer('SLIME', 'eye'), d.layer('WALL', 'eye')], .9); d.wait(.8); d.stroke([d.layer('SLIME', 'eye'), d.layer('WALL', 'eye')], .9); d.wait(.8)
    d.say('`Alt`+click: *only* this layer. `Alt`+click again: all as they were.', at=d.layer('SLIME', 'eye'), box=ROW); d.hold('Alt_L'); d.click(d.layer('SLIME', 'eye')); d.wait(1.2); d.click(d.layer('SLIME', 'eye')); d.let_go('Alt_L'); d.wait(.8)

    d.say('The small bar at the right end of a row is how *solid* the layer is. Drag it down: a ghost!', at=d.layer('SLIME', 'opacity', .5), box=ROW); d.stroke([d.layer('SLIME', 'opacity', .95), d.layer('SLIME', 'opacity', .3)], 1.6); d.wait(1)
    d.say('The *wheel* over it does the same, in small steps.', at=d.layer('SLIME', 'opacity'), box=ROW); d.move(d.layer('SLIME', 'opacity', .5)); d.wheel(True, 12, .1); d.wait(.5)
    d.say('A double-click: 100 % again.', at=d.layer('SLIME', 'opacity'), box=ROW); d.double_click(d.layer('SLIME', 'opacity', .5)); d.wait(1)

    d.say('Now some shade for the slime. A big brush runs over its edge ...', box=SIDE, tail=False); d.click(d.layer('SLIME')); d.key('b'); d.key(']', 6, .1); d.click(d.chip(DARK)); drag(((44, 26), (47, 40), (44, 54)), 1); d.wait(.9); d.key('ctrl+z'); d.wait(.4)
    d.say('... so click the lock of its row: the [OPACITY LOCK]{gold}. Only what is painted already can change.', at=d.layer('SLIME', 'lock'), box=ROW); d.click(d.layer('SLIME', 'lock')); d.wait(1.6)
    d.say('The same stroke. It stays inside!', box=SIDE, tail=False); drag(((44, 26), (47, 40), (44, 54)), 1); drag(((22, 56), (44, 56)), .7); d.wait(.6)
    d.say('A light side, quickly.', box=SIDE, tail=False); d.click(d.chip(PALE)); drag(((19, 22), (16, 34), (17, 46)), 1); d.wait(.4)
    d.say('Click the lock again to paint everywhere.', at=d.layer('SLIME', 'lock'), box=ROW); d.click(d.layer('SLIME', 'lock')); d.wait(1)

    d.say('The bar above the rows works on the layer you are on: its opacity, large ...', at=d.layer_bar('opacity'), box=ROW); d.stroke([d.layer_bar('opacity', .97), d.layer_bar('opacity', .65)], 1); d.wait(.8)
    d.say('... and its lock closes every *other* layer. So you cannot paint on the wrong one.', at=d.layer_bar('lock'), box=ROW); d.click(d.layer_bar('lock')); d.wait(1.8); d.click(d.layer_bar('lock')); d.wait(.4)
    d.say('Its eye hides the others all at once.', at=d.layer_bar('eye'), box=ROW); d.click(d.layer_bar('eye')); d.wait(1.4); d.click(d.layer_bar('eye')); d.wait(.8)
    d.say('The eye, the lock, the bar: three small things, all in the row.', box=SIDE, tail=False); d.move(p(56, 60)); d.wait(3)
