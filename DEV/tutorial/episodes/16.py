"""EP16: H, End, > <, PgUp / PgDn, one direction only, selection or layer or all, the whole canvas; a butterfly from one wing."""
import math
from PIL import Image, ImageDraw
TITLE = '16 - Flip, turn and double'
TOP = (380, 84)
SIDE = (1880, 620)
LEARN = ['Flip with one key', 'Turn by 90 degrees', 'Twice or half the size', 'Selection or layer', 'The whole canvas']
NEXT = ['Move tool and smart guides', 'Choose a palette']
COLORS = dict(K='#000000', R='#ff5555', Y='#ffa800', B='#5555ff')
ART = """
.KKK........KKK.
KRRRKK.KK.KKRRRK
KRYRRRKKKKRRRYRK
KRRYRRRKKRRRYRRK
KRRRBRRKKRRBRRRK
.KRRRRRKKRRRRRK.
..KKRRRKKRRRKK..
....KKKKKKKK....
...KYYYKKYYYK...
..KYYYYKKYYYYK..
..KYBYYKKYYBYK..
..KYYYYKKYYYYK..
...KYYK..KYYK...
....KK....KK....
................
................""".split()


def wing():
    im = Image.new('RGBA', (128, 96)); d = ImageDraw.Draw(im); k = '#000000'
    d.polygon(((63, 46), (52, 24), (38, 12), (28, 14), (26, 28), (34, 42), (48, 50), (63, 50)), fill='#ff5555', outline=k)
    d.polygon(((63, 50), (48, 52), (38, 60), (38, 74), (48, 80), (56, 70), (63, 56)), fill='#ffa800', outline=k)
    d.ellipse((33, 20, 41, 28), fill='#ffff55', outline=k); d.ellipse((45, 32, 50, 37), fill='#ffffff', outline=k); d.ellipse((44, 62, 50, 68), fill='#5555ff', outline=k)
    return im


def before(d):
    d.new_image('128'); d.picture(wing(), 'wing')


def film(d):
    p = d.px; drag = lambda a, b, s=1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(80, 30))
    d.say('Half a butterfly. The other half is one key away.', box=TOP, tail=False); d.wait(1.6)
    d.say('`M`, a box round the wing, and `Ctrl+Alt+C`: a copy on a layer of its own.', box=TOP, tail=False); d.key('m'); drag((24, 10), (63, 82)); d.wait(.4); d.key('ctrl+alt+c'); d.wait(1.2)
    d.say('`H` flips it: left becomes right.', box=TOP, tail=False); d.key('h'); d.wait(1.4)
    d.say('`V`, and drag it to the other side.', at=d.tool('move'), box=TOP); d.key('ctrl+d'); d.key('v'); d.stroke([p(44, 46), p(84, 46)], 1.4); d.key('Return'); d.wait(1.4)
    d.say('A whole butterfly, from one wing.', box=SIDE, tail=False); d.wait(1.8)

    d.say('Without a selection the keys work on the *layer* you are on. `End`: upside down. Again: back.', box=SIDE, tail=False); d.key('End'); d.wait(1.4); d.key('End'); d.wait(.8)
    d.say('All layers together: `Ctrl`+click the rows, then `H` or `End`.', at=d.layer('LAYER 1'), box=(1180, 420)); d.hold('Control_L'); d.click(d.layer('LAYER 1')); d.let_go('Control_L'); d.wait(.5); d.key('End'); d.wait(1.4); d.key('End'); d.wait(.8)
    d.say('`Ctrl+Alt+E` makes one layer of the two.', box=SIDE, tail=False); d.key("ctrl+alt+e"); d.wait(1.2)
    d.say('`>` turns it to the right by 90 degrees, `<` to the left.', box=SIDE, tail=False); d.key('greater', 2, 1); d.key('less', 2, 1); d.wait(.6)
    d.say('`PgDn`: half the size. `PgUp`: twice the size, every pixel becomes 2 x 2.', box=SIDE, tail=False); d.key('Next'); d.wait(1.6); d.key('Prior'); d.wait(1.8)
    d.say('See? Half the size loses detail for good. `Ctrl+Z` is better than `PgUp`.', box=SIDE, tail=False); d.key('ctrl+z', 2, .9); d.wait(1.2)
    d.say('`Ctrl+Home`: only twice as wide. `Ctrl+End`: only twice as high.', box=SIDE, tail=False); d.key('ctrl+Home'); d.wait(1.4); d.key('ctrl+z'); d.wait(.5); d.key('ctrl+End'); d.wait(1.4); d.key('ctrl+z'); d.wait(.6)
    d.say('Is your drawing crooked? Look at it in a mirror: IMAGE > FLIP CANVAS HORIZONTAL turns every layer.', box=SIDE, tail=False); d.menu('image', 'FLIP CANVAS H'); d.wait(1.4); d.menu('image', 'FLIP CANVAS H'); d.wait(.8)
    d.say('`H`, `End`, `>` and `PgUp`: draw half, get the rest for free.', box=SIDE, tail=False); d.move(p(116, 84)); d.wait(3)
