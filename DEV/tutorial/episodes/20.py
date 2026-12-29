"""EP20: the Text tool, a second text, the Text bar's fonts, words changed later, moved."""
from PIL import Image, ImageDraw
import os
TITLE = '20 - Write on your picture'
WHITE, GOLD, RED = 31, 21, 22
TOP = (380, 100)
SIDE = (1880, 760)
LEARN = ['The Text tool', 'Hundreds of fonts', 'Change the words later']
NEXT = ['Your first game character', 'Letters with style']
COLORS = dict(K='#000000', Y='#ffff55', O='#ffa800')
ART = """
................
.KKKKKKKKKKKKKK.
.KYYYYYYYYYYYYK.
.KYYYYYYYYYYYYK.
.KYYKKYYYYKKYYK.
.KYK.KYYYYK.KYK.
.KKK.KYYYYK.KKK.
.....KYYYYK.....
.....KYYYYK.....
.....KYYYYK.....
.....KYYYYK.....
.....KOOOOK.....
....KKOOOOKK....
....KOOOOOOK....
....KKKKKKKK....
................""".split()


def sky():
    im = Image.new('RGBA', (160, 120), '#000054'); d = ImageDraw.Draw(im)
    for i in range(80):
        x, y = i * 53 % 160, i * 31 % 120
        if not (30 < x < 120 and y < 50) and not (x < 64 and y > 95): im.putpixel((x, y), (255, 255, 255, 255) if i % 3 else (85, 255, 255, 255))  # (none behind the words)

    d.ellipse((120, 70, 200, 150), fill='#a800a8'); d.ellipse((126, 74, 200, 150), fill='#ff55ff')
    ship = Image.open(os.path.join(os.path.dirname(__file__), '../../../SAMPLES/Ship.png')).convert('RGBA'); im.alpha_composite(ship, (14, 52)); return im


def before(d):
    d.picture(sky(), 'title')


def film(d):
    p = d.px
    d.move(p(100, 40))
    d.say('A night sky, a ship. It wants a name.', box=TOP, tail=False); d.wait(1.6)
    d.say('`T` is the Text tool. A bar of its own comes with it.', at=d.tool('text'), box=(420, 380)); d.key('t'); d.wait(1.4)
    d.say('A color, a click where the words begin, and type. `Enter` starts a new line.', box=SIDE, tail=False); d.click(d.chip(GOLD)); d.click(p(40, 10)); d.wait(.4); d.type('STAR', 160); d.key('Return'); d.type('RAIDER', 160); d.wait(.6)
    d.say('`Esc`: done. The words have a layer of their own.', at=d.layer(''), box=(1180, 420)); d.key('Escape'); d.wait(1.6)
    d.say('A click somewhere else begins another text.', box=SIDE, tail=False); d.click(d.chip(WHITE)); d.click(p(10, 98)); d.wait(.4); d.type('PRESS FIRE', 120); d.key('Escape'); d.wait(1)

    d.say('The nice thing: text **stays** text. `T`, and a click on the word: the cursor is back.', box=SIDE, tail=False); d.key('t'); d.click(p(60, 14)); d.wait(.8); d.key('End'); d.type('S', 200); d.wait(.7); d.key('BackSpace'); d.wait(.6)
    d.say('`Ctrl+A` takes all of it. Now another font, from the list in the Text bar.', at=d.text_bar(), box=(900, 300)); d.key('ctrl+a'); d.wait(.6); d.click(d.text_bar()); d.wait(1)
    d.say('The folders are DRAW\'s own: arcade machines, home computers, old DOS. `Right` goes into one.', at=d.text_bar(), box=(1180, 760)); d.key('a', 2, .6); d.wait(.4); d.key('Right'); d.wait(.6); d.key('Down', 6, .5); d.wait(.6); d.key('Return'); d.wait(1.4)
    d.say('SIZE is beside it. 8 is right for this font, 16 is twice as large.', at=d.text_bar('size'), box=(1180, 760)); d.wait(1.6)
    d.key('Escape'); d.wait(.6)
    d.say('`V`, and drag the title to its place.', box=SIDE, tail=False); d.key('v'); d.stroke([p(60, 16), p(70, 20)], 1.2); d.wait(.8); d.key('Return')
    d.say('In a `.draw` file it can still be changed next year. A typing mistake is never for good.', box=SIDE, tail=False); d.move(p(140, 60)); d.wait(3)
