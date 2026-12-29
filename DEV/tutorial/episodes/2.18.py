"""EP2.18: HELP > PIXEL ART ANALYZER on a rough 32 x 32 mushroom: islands, a fat line, jaggies, the gray picture."""
from PIL import Image, ImageDraw
TITLE = '2.18 - Pixel art analyzer'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Let DRAW look at your picture', 'Go through its list', 'Lost pixels', 'Fat lines and jagged curves', 'When to say no']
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
    g.line((11, 17, 11, 27), fill=K)                                                              # the fat line
    for x in (13, 17): g.rectangle((x, 18, x + 1, 21), fill=K); g.point((x, 18), '#ffffff')          # eyes, each with a glint
    for q in ((4, 27), (26, 21), (28, 3)): g.point(q, K)                                          # lost pixels
    for q in ((5, 11), (7, 8)): g.point(q, K)
    return im


def before(d):
    d.picture(rough(), 'mushroom')


def film(d):
    p = d.px
    d.move(p(30, 30))
    d.say('A small picture, drawn quickly. Something is not right, but what?', box=TOP, tail=False); d.wait(2)
    d.say('HELP > PIXEL ART ANALYZER.', box=TOP, tail=False); d.menu('help', 'PIXEL ART'); d.wait(2)
    for k in '12345678':
        d.key('9'); d.key(k); d.wait(.4); d.key('Down'); d.wait(.6); d.say(f'{k} {d.found()}', box=TOP, tail=False); d.wait(.6)
        for i in range(3): d.key('Down'); d.wait(.5); print(k, d.found(), file=__import__('sys').stderr)
