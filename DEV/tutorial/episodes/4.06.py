"""EP4.06: a coin as a symbol: CONVERT TO SYMBOL, CREATE INSTANCE, one change for all, DETACH INSTANCE, SELECT PARENT."""
from PIL import Image, ImageDraw
TITLE = '4.06 - Symbols, draw once, use often'
WHITE, BLACK, RED, BROWN = 31, 0, 22, 19
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['What a symbol is', 'Copies that follow', 'Change them all at once', 'Cut the link', 'Back to the original']
NEXT = ['Layer groups', 'Move tool and smart guides']
COLORS = dict(K='#503000', Y='#f0c030', L='#fff0a0', D='#c08010')
ART = """
.....KKKKKK.....
...KKYYYYYYKK...
..KYYYYYYYYYDK..
..KYLLYYYYYYDK..
.KYLLYYDDYYYYDK.
.KYLYYYDDYYYYDK.
.KYLYYYDDYYYYDK.
.KYYYYYDDYYYYDK.
.KYYYYYDDYYYYDK.
.KYYYYYDDYYYYDK.
.KYYYYYDDYYYDDK.
..KYYYYYYYYYDK..
..KYYYYYYYYDDK..
...KKDDDDDDKK...
.....KKKKKK.....
................""".split()


def level():
    im = Image.new('RGBA', (128, 128), '#5080d0'); g = ImageDraw.Draw(im)
    for x, y, w in ((0, 104, 128), (28, 74, 40), (84, 52, 34)):
        g.rectangle((x, y, x + w - 1, 127 if y == 104 else y + 9), fill='#704820'); g.rectangle((x, y, x + w - 1, y + 3), fill='#40a040')
    return im


def coin():
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im); g.ellipse((8, 86, 21, 99), fill='#f0c030', outline='#503000'); g.rectangle((14, 90, 15, 95), fill='#c08010'); return im


def before(d):
    d.layers(('LEVEL', level()), ('COIN', coin())); d.fit()


def film(d):
    p = d.px; S = lambda *q: d.stroke([p(*a) for a in q], .7)
    d.move(p(110, 20))
    d.say('One coin. The level needs five. Copy it four times? Then a new idea means five repairs.', box=TOP, tail=False); d.wait(2.4)
    d.say('LAYER > CONVERT TO SYMBOL. Its row gets a mark: this is the [original]{gold}.', at=d.layer(''), box=ROW); d.menu('layer', 'CONVERT TO SYMBOL'); d.wait(1.8)
    d.say('LAYER > CREATE INSTANCE, and `V` to put it in its place.', box=TOP, tail=False); d.menu('layer', 'CREATE INSTANCE'); d.wait(1); d.key('v'); d.stroke([p(14, 92), p(38, 62)], 1.2); d.key('Return'); d.wait(1)
    d.say('Three more. From an instance, SELECT PARENT goes back to the original.', box=TOP, tail=False)
    for i, (x, y) in enumerate(((58, 62), (92, 40), (110, 40))):
        with d.fast(2 if i else 1): d.menu('layer', 'SELECT PARENT'); d.wait(.6); d.menu('layer', 'CREATE INSTANCE'); d.wait(.6); d.key('v'); d.stroke([p(14, 92), p(x, y)], 1); d.key('Return'); d.wait(.6)
    d.say('Now the new idea: a shine, on the original.', at=d.layer(''), box=ROW); d.menu('layer', 'SELECT PARENT'); d.wait(.6); d.key('b'); d.click(d.chip(WHITE)); S((11, 90), (11, 93)); S((12, 88), (13, 88)); d.wait(1)
    d.say('**All five** shine. You painted one.', box=TOP, tail=False); d.wait(2.2)
    d.say('A red one? Hold `F`, click the gold.', box=TOP, tail=False); d.click(d.chip(RED)); d.hold('f'); d.click(p(18, 96)); d.let_go('f'); d.wait(2); d.key('ctrl+z'); d.wait(1.2)
    d.say('One should be different. Pick it, then LAYER > DETACH INSTANCE.', box=TOP, tail=False); d.key('v'); d.hold('Shift_L'); d.click(p(110, 44)); d.let_go('Shift_L'); d.wait(.8); d.menu('layer', 'DETACH'); d.wait(1.2)
    d.say('It has pixels of its own now. A crack, and the others stay whole.', box=SIDE, tail=False); d.key('b'); d.click(d.chip(BLACK)); S((109, 35), (111, 39), (108, 42), (110, 46)); d.wait(1.6)
    d.say('Coins, trees, windows: draw it once, and keep the right to change your mind.', box=TOP, tail=False); d.move(p(70, 20)); d.wait(3)
