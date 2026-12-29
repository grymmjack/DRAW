"""EP2.18: HELP > PIXEL ART ANALYZER on a rough 32 x 32 mushroom: islands, jaggies, eyes two wide on purpose, the gray picture."""
from PIL import Image, ImageDraw
TITLE = '2.18 - Pixel art analyzer'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Let DRAW look at your picture', 'Go through its list', 'Lost pixels', 'Jagged curves', 'When to say no']
NEXT = ['Brush, Dot and Freehand', 'Undo and the history']
COLORS = dict(R='#d03030', W='#ffffff', K='#000000', C='#ffe0b0')
ART = """
................
....KKKKKKKK....
..KKRRRRRRRRKK..
.KRRWWRRRRWWRRK.
.KRRWWRRRRWWRRK.
KRRRRRRWWRRRRRRK
KRRRRRRWWRRRRRRK
KRRRRRRRRRRRRRRK
.KKKKKKKKKKKKKK.
....KCKCCKCK....
....KCKCCKCK....
....KCCCCCCK....
....KCCKKCCK....
....KCCCCCCK....
.....KKKKKK.....
................""".split()


def rough():
    im = Image.new('RGBA', (32, 32)); g = ImageDraw.Draw(im); K = '#000000'
    g.chord((3, 4, 28, 26), 180, 360, fill='#d03030', outline=K); g.rectangle((10, 15, 21, 28), fill='#ffe0b0', outline=K); g.line((4, 15, 27, 15), fill=K)
    for x, y in ((9, 8), (16, 6), (21, 10)): g.ellipse((x - 1, y - 1, x + 2, y + 2), fill='#ffffff')
    for x in (13, 17): g.rectangle((x, 18, x + 1, 21), fill=K); g.point((x, 18), '#ffffff')          # eyes, each with a glint
    for q in ((4, 27), (26, 21), (28, 3)): g.point(q, '#7a4a3a')                                  # lost pixels
    for q in ((5, 11), (7, 8)): g.point(q, K)
    return im


def before(d):
    d.picture(rough(), 'mushroom')


def film(d):
    p = d.px
    d.move(p(30, 30))
    d.say('A small picture, drawn quickly. Something is not right, but what?', box=TOP, tail=False); d.wait(2)
    d.say('HELP > PIXEL ART ANALYZER.', box=TOP, tail=False); d.menu('help', 'PIXEL ART'); d.wait(2)
    d.say('It has a list. Each kind of trouble has a color.', box=TOP, tail=False); d.wait(1)
    for _ in range(3): d.key('Down'); d.wait(1)
    d.say('`9` clears the ticks, `2` is ISLANDS: single pixels that belong to nobody.', box=TOP, tail=False); d.key('9'); d.key('2'); d.wait(1); spots = [d.found()]
    for _ in range(2): d.key('Down'); d.wait(1); spots.append(d.found())
    print(spots, file=__import__('sys').stderr)
    d.say('`Enter`: GO THERE. The window closes, and the place is in the middle.', box=TOP, tail=False); d.key('Return'); d.wait(1.6)
    d.say('The eraser. And the two others, too.', box=TOP, tail=False); d.key('e')
    for x, y in ((28, 3), (26, 21), (4, 27)): d.key('ctrl+0') if x == 26 else None; d.wait(.5); d.click(p(x, y)); d.wait(.6)
    d.fit(); d.wait(.8)
    d.say('Again, with `1`: JAGGIES. A curve that stumbles.', box=TOP, tail=False); d.menu('help', 'PIXEL ART'); d.wait(1.2); d.key('9'); d.key('1'); d.wait(1); print(d.found(), file=__import__('sys').stderr); d.wait(1.6); d.key('Escape'); d.wait(.8)
    d.say('Two black pixels too many. The red one beside them: `I`, click, and the Dot.', at=p(6, 9), box=SIDE)
    d.key('i'); d.click(p(10, 12)); d.wait(.3); d.key('d')
    for q in ((5, 11), (7, 8)): d.click(p(*q)); d.wait(.6)
    d.wait(.8)
    d.say('FAT PIXELS, `4`: his eyes are *two* pixels wide.', box=TOP, tail=False); d.menu('help', 'PIXEL ART'); d.wait(1.2); d.key('9'); d.key('4'); d.wait(2.4)
    d.say('Yes, they are. I want them so. It is a second pair of eyes, not a judge.', box=TOP, tail=False); d.wait(2.4)
    d.say('And `G`, the picture in *gray*. Can you still tell the hat from the face? Then light and dark are right.', box=TOP, tail=False); d.key('g'); d.wait(3); d.key('g'); d.wait(.5); d.key('Escape'); d.wait(.8)
    d.say('A minute of looking, before you show it to the world.', box=TOP, tail=False); d.move(p(30, 30)); d.wait(3)
