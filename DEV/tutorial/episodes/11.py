"""EP11: what a .draw keeps, DRAW asks first, the recent files, Ctrl+S on a PNG and on a GIF, files dropped on DRAW."""
import os, shutil
from PIL import Image
TITLE = '11 - Save, open, never lose it'
WHITE, RED, GOLD, BLUE = 31, 22, 21, 2
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 420)
LEARN = ['What a .draw file keeps', 'DRAW asks first', 'Recent files', 'Editing a PNG or a GIF', 'Drop a file on DRAW']
NEXT = ['Selecting, boxes and lassos', 'EXPORT, one window for all']
COLORS = dict(K='#000000', S='#a8a8a8', W='#ffffff', R='#ff5555', D='#a80000', Y='#ffa800', B='#5555ff', N='#783c00')
ART = """
.....KKKKKR.....
....KWSSSSKR....
...KWSSSSSSKR...
...KSSSSSSSK....
...KSKKKKKKK.W..
...KSKKYKYKK.W..
...KSSKKKKKK.W..
....KSSSSSK..W..
..KKKKKKKKKK.W..
.KRRRKSWSSKSKW..
.KRYRKSWSSKSYYY.
.KYYYKSSSSK.KN..
.KRYRKKKKKK.....
.KRRRKSSKSSK....
..KKKSSKKKSSK...
.....KKK..KKK...""".split()
BIG = 6


def knight():
    """Its three layers: the hill he stands on, he himself, his shield and sword."""
    ground, body, arms = (Image.new('RGBA', (128, 128)) for _ in range(3))
    for y in range(128):
        for x in range(128): ground.putpixel((x, y), (85, 85, 255, 255) if y < 108 else (0, 168, 0, 255))
    for x, y, w in ((4, 14, 18), (92, 8, 26)):
        for i in range(w):
            for j in range(4): ground.putpixel((x + i, y + j), (255, 255, 255, 255))
    for y, row in enumerate(ART):
        for x, c in enumerate(row):
            if c == '.': continue
            arm = x < 5 and 8 <= y <= 14 or x >= 12 and y >= 4 and y < 13
            rgb = tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,)
            for i in range(BIG):
                for j in range(BIG): (arms if arm else body).putpixel((14 + x * BIG + i, 22 + y * BIG + j), rgb)
    return ground, body, arms


def hat():
    im = Image.new('RGBA', (128, 128))
    for y, row in enumerate(('...DDDD...', '..DDDDDD..', '..YYYYYY..', 'DDDDDDDDDD')):
        for x, c in enumerate(row):
            if c != '.':
                for i in range(BIG):
                    for j in range(BIG): im.putpixel((32 + x * BIG + i, 4 + y * BIG + j), tuple(int(COLORS[c][k:k + 2], 16) for k in (1, 3, 5)) + (255,))
    return im


def knight_file(d):
    """What was saved, alone in a folder (OPEN takes the first file there)."""
    at = next(os.path.join(r, 'knight.draw') for r, _, f in os.walk(d.home) if 'knight.draw' in f and 'again' not in r)
    os.makedirs(os.path.join(d.home, 'again'), exist_ok=True); return shutil.copy(at, os.path.join(d.home, 'again'))


def before(d):
    g, b, a = knight(); d.picture(Image.new('RGBA', (16, 16)), 'Pictures')  # (the folder SAVE shows)
    flat = Image.alpha_composite(Image.alpha_composite(g, b), a)
    for n, im in (('hero-png/hero.png', flat), ('hero-gif/hero.gif', flat.convert('RGB').quantize(32))):
        os.makedirs(os.path.join(d.home, n.split('/')[0]), exist_ok=True); im.save(os.path.join(d.home, n))
    d.layers('128', ('HILL', g), ('KNIGHT', b), ('SWORD AND SHIELD', a))


def film(d):
    p = d.px
    d.move(p(118, 50))
    d.say('Three layers. A `.draw` file keeps all of them: layers, palette, everything.', at=d.layer('KNIGHT'), box=ROW); d.wait(2)
    d.say('`Ctrl+S`. The buttons under the name are the *kind* of file, and the line says what it keeps.', box=TOP, tail=False); d.key('ctrl+s'); d.wait(1.6)
    d.key('ctrl+a'); d.type('knight.draw', 150); d.wait(1.8); d.key('Return', 2, .9); d.wait(.6); d.key('Return'); d.wait(1.2)
    d.say('From now on `Ctrl+S` saves without a question. `Ctrl+Shift+S` is SAVE AS: another name.', box=SIDE, tail=False); d.wait(2.4)

    d.say('What if you forget? One more flower ...', box=SIDE, tail=False); d.key('b'); d.key(']', 4, .1); d.click(d.chip(RED)); d.click(p(112, 116)); d.wait(.5)
    d.say('... and `Ctrl+N`. DRAW *asks first*: SAVE, DON\'T SAVE, or stay here. Nothing is lost by accident.', box=TOP, tail=False); d.key('ctrl+n'); d.wait(2.4)
    d.say('`Esc`: we stay.', box=TOP, tail=False); d.key('Escape'); d.wait(1.2); d.key('ctrl+s'); d.wait(.8); d.hush()
    with d.cut(): d.new_image('64')
    d.say('The next day. `Alt+1` opens the last picture again, `Alt+2` the one before it.', box=TOP, tail=False); d.wait(.6); d.key('alt+1'); d.wait(1.8)
    d.say('All layers are there.', at=d.layer('KNIGHT'), box=ROW); d.wait(1.8)

    d.hush()
    with d.cut(): d.open(os.path.join(d.home, 'hero-png', 'hero.png')); d.fit()
    d.say('Now a plain **PNG**, with one layer. Give it a second one, with something on it ...', box=TOP, tail=False); d.key('ctrl+shift+n'); d.wait(.6); d.rename('', 'SUN'); d.key('Shift_L+c'); d.click(d.chip(GOLD)); d.stroke([p(104, 4), p(122, 22)], .8); d.wait(.6)
    d.say('... and `Ctrl+S`. It is still a PNG for everybody. But DRAW finds the layers in it again.', at=d.layer('SUN'), box=ROW); d.key('ctrl+s'); d.wait(2.6)
    d.hush()
    with d.cut(): d.open(os.path.join(d.home, 'hero-gif', 'hero.gif')); d.fit()
    d.say('A **GIF** cannot hold layers. So `Ctrl+S` leaves it as it is, and puts a `.draw` beside it.', box=TOP, tail=False); d.key('b'); d.click(d.chip(WHITE)); d.stroke([p(98, 80), p(118, 84)], .6); d.key('ctrl+s'); d.wait(2.6)
    d.say('You want one flat picture into the file you opened? FILE > FLATTEN & SAVE.', box=(1300, 900), tail=False); d.wait(2.4); d.hush()

    d.card('Drop a file on DRAW', ['On the picture: it floats, Enter puts it down', 'On the Layers panel: a layer of its own', 'On the menu bar: a second DRAW window'])
    with d.cut(): d.open(knight_file(d)); d.fit(); d.clipboard(hat())
    d.say('So the knight gets a new hat ...', box=SIDE, tail=False); d.key('ctrl+shift+v'); d.wait(1); d.rename('', 'HAT'); d.wait(.8)
    d.say('... on its own layer, and into the file with it: `Ctrl+S`.', at=d.layer('HAT'), box=ROW); d.key('ctrl+s'); d.wait(1.6)
    d.say('Save as `.draw`, save often, and `Alt+1` in the morning.', box=SIDE, tail=False); d.move(p(118, 60)); d.wait(3)
