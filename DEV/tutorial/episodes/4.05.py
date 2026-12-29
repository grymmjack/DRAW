"""EP4.05: several layers picked, ALIGN TOP, DISTRIBUTE H, a title centered on the canvas, one change for all of them."""
from PIL import Image, ImageDraw
TITLE = '4.05 - Line up and spread layers'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Pick several layers', 'Line up their edges', 'The same gap for all', 'Center on the canvas', 'One change for all']
NEXT = ['Symbols, draw once, use often', 'Layer groups']
COLORS = dict(R='#e04040', G='#40b050', B='#4060e0', Y='#f0c030', K='#303038', W='#ffffff')
ART = """
................
KKKKKKKKKKKKKKKK
................
RRR.GGG.BBB.YYY.
RWR.GWG.BWB.YWY.
RRR.GGG.BBB.YYY.
................
KKKKKKKKKKKKKKKK
................
.WWWWWWWWWWWWWW.
...WWWWWWWWWW...
................
....RRR..BBB....
....RWR..BWB....
....RRR..BBB....
................""".split()


def icons():
    out = [('BACK', Image.new('RGBA', (128, 128), '#303040'))]
    for n, (name, x, y, c) in enumerate((('SWORD', 6, 58, '#c0c0d0'), ('SHIELD', 27, 44, '#4060e0'), ('POTION', 52, 66, '#e04040'), ('KEY', 66, 50, '#f0c030'), ('BOW', 96, 72, '#a06030'))):
        im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im); g.rectangle((x, y, x + 15, y + 15), fill='#181820', outline='#8080a0')
        if n == 0: g.line((x + 4, y + 11, x + 11, y + 4), fill=c, width=2); g.line((x + 4, y + 8, x + 7, y + 11), fill='#a06030')
        if n == 1: g.polygon(((x + 4, y + 3), (x + 11, y + 3), (x + 11, y + 8), (x + 7, y + 12), (x + 4, y + 8)), fill=c)
        if n == 2: g.ellipse((x + 4, y + 6, x + 11, y + 13), fill=c); g.rectangle((x + 6, y + 3, x + 9, y + 6), fill='#c0e0f0')
        if n == 3: g.ellipse((x + 3, y + 5, x + 8, y + 10), outline=c); g.line((x + 8, y + 7, x + 13, y + 7), fill=c); g.line((x + 12, y + 7, x + 12, y + 10), fill=c)
        if n == 4: g.arc((x + 2, y + 2, x + 11, y + 13), 270, 90, fill=c, width=2); g.line((x + 6, y + 2, x + 6, y + 13), fill='#ffffff')
        out.append((name, im))
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im); g.rectangle((9, 14, 60, 27), fill='#f0c030'); g.rectangle((11, 16, 58, 25), fill='#181820')
    for i in range(4): g.rectangle((16 + i * 11, 18, 21 + i * 11, 23), fill='#f0c030')
    return out + [('TITLE', im)]


def before(d):
    d.layers(*icons()); d.fit()


def film(d):
    p = d.px; NAMES = ('SWORD', 'SHIELD', 'POTION', 'KEY', 'BOW')
    d.move(p(110, 110))
    d.say('Five things for the hero\'s belt, each on its own layer. By hand you would count pixels.', box=TOP, tail=False); d.wait(2.2)
    d.say('Click the first row. Then __hold__ `Ctrl` and click the others: all five are picked.', at=d.layer('SWORD'), box=ROW); d.click(d.layer('SWORD')); d.hold('Control_L')
    for n in NAMES[1:]: d.click(d.layer(n)); d.wait(.3)
    d.let_go('Control_L'); d.wait(1.2)
    d.say('LAYER > ALIGN TOP: all of them go up to the highest one.', box=TOP, tail=False); d.menu('layer', 'ALIGN TOP'); d.wait(2)
    d.say('LAYER > DISTRIBUTE H: the first and the last stay, and between them every *gap* is the same.', box=TOP, tail=False); d.menu('layer', 'DISTRIBUTE H'); d.wait(2.2)
    d.say('Picked layers move together, too. `V`, and drag.', box=SIDE, tail=False); d.key('v'); d.stroke([p(14, 52), p(17, 90)], 1.6); d.wait(.6); d.key('Return'); d.wait(1)
    d.say('Now the title. Only *one* layer picked: then it lines up with the [canvas]{gold}.', at=d.layer('TITLE'), box=ROW); d.click(d.layer('TITLE')); d.wait(1); d.menu('layer', 'ALIGN CENTER H'); d.wait(2)
    d.say('All five again. The opacity of one is the opacity of all, and so are eye and lock.', at=d.layer_bar('opacity', .5), box=ROW); d.click(d.layer('SWORD')); d.hold('Control_L')
    for n in NAMES[1:]: d.click(d.layer(n))
    d.let_go('Control_L'); d.wait(.4); d.stroke([d.layer_bar('opacity', .97), d.layer_bar('opacity', .4)], 1.4); d.wait(1.4); d.stroke([d.layer_bar('opacity', .4), d.layer_bar('opacity', .995)], 1); d.wait(1)
    d.say('Two clicks, and it looks as if you had *measured* it.', box=TOP, tail=False); d.key('b'); d.move(p(110, 118)); d.wait(3)
