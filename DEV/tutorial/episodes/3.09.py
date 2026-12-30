"""EP3.09: the effect window on DROP SHADOW: preview, line, BEFORE, values, MIX, a preset, Ctrl+F on the next icons, BLEND LAST EFFECT."""
from PIL import Image, ImageDraw
TITLE = '3.09 - The effect window'
WHITE, BLACK, NAVY = 31, 0, 1
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Read the preview', 'Set it, and set it back', 'Only a part: MIX', 'Save a preset', 'The same again, at once']
NEXT = ['Shadow, glow and other effects', 'Live effects, shadow and glow']
COLORS = dict(R='#ff5555', D='#aa0000', W='#ffffff', N='#0000aa', Y='#ffff55', G='#ffaa00')
ART = """
................
..RRR....RRR....
.RWWRR..RRRRR...
RWWRRRRRRRRRRR..
RWRRRRRRRRRRRRN.
RRRRRRRRRRRRRRN.
RRRRRRRRRRRRRDNN
RRRRRRRRRRRRDDNN
.RRRRRRRRRRDDNNN
..RRRRRRRRDDNNN.
...RRRRRRDDNNN..
....RRRRDDNNN...
.....RRDDNNN....
......DDNNN.....
.......NNN......
................""".split()
R, Y, G, B, W, K = '#ff5555', '#ffff55', '#55ff55', '#5555ff', '#ffffff', '#000000'


def icon(n):
    im = Image.new('RGBA', (192, 128)); g = ImageDraw.Draw(im); x, y = 16 + 60 * (n % 3), 14 + 56 * (n // 3)
    q = lambda *a: [(x + a[i], y + a[i + 1]) for i in range(0, len(a), 2)]
    if n == 0: g.ellipse(q(0, 2, 18, 20), fill=R); g.ellipse(q(17, 2, 35, 20), fill=R); g.polygon(q(1, 15, 34, 15, 17, 34), fill=R); g.ellipse(q(5, 6, 10, 10), fill=W)
    if n == 1: g.polygon(q(17, 0, 22, 12, 35, 13, 25, 21, 29, 34, 17, 26, 6, 34, 10, 21, 0, 13, 12, 12), fill=Y)
    if n == 2: g.polygon(q(8, 2, 27, 2, 35, 12, 17, 34, 0, 12), fill='#55ffff'); g.polygon(q(12, 12, 23, 12, 17, 32), fill=W)
    if n == 3: g.ellipse(q(0, 0, 18, 18), outline=Y, width=5); g.rectangle(q(16, 7, 35, 11), fill=Y); g.rectangle(q(28, 11, 32, 18), fill=Y); g.rectangle(q(21, 11, 24, 16), fill=Y)
    if n == 4: g.rectangle(q(12, 0, 22, 9), fill='#aaaaaa'); g.ellipse(q(2, 8, 32, 34), fill=G); g.ellipse(q(8, 14, 14, 20), fill=W)
    if n == 5: g.rectangle(q(0, 8, 34, 32), fill='#aa5500'); g.rectangle(q(0, 16, 34, 19), fill=Y); g.rectangle(q(14, 14, 20, 23), fill=Y)
    return im


def before(d):
    back = Image.new('RGBA', (192, 128), '#aaaaff')
    d.layers(('BACK', back), *[(n, icon(i)) for i, n in enumerate(('HEART', 'STAR', 'GEM', 'KEY', 'POTION', 'CHEST'))]); d.fit(); d.right_click(d.chip(NAVY)); d.click(d.layer('HEART')); d.wait(.4)


def film(d):
    p = d.px; w = d.win
    d.move(p(96, 122))
    d.say('Six icons for a game, each on a layer of its own. All of them want the same soft shadow.', box=TOP, tail=False); d.wait(2.2)
    d.say('EFFECTS > LAYER FX > DROP SHADOW. *Every* effect opens this window.', box=TOP, tail=False); d.menu('effects', 'LAYER FX', 'DROP SHADOW'); d.wait(1.8)
    d.say('The line again: before, and after. The wheel goes nearer, a drag moves the picture.', at=w('PREVIEW'), box=TOP); d.stroke([w('PREVIEW'), w('PREVIEW', .16)], 1.4); d.wait(.5); d.move(w('PREVIEW', .27, .36)); d.wheel(True, 2, .4); d.wait(1.4)
    d.say('`B` `W` `T` `M`: on black, on white, see-through, or with the other layers.', at=w('UX_GM'), box=TOP)
    for b in 'BWTM': d.click(w('UX_G' + b)); d.wait(.9)
    d.say('Its values: a slider, a number, a dial.', at=w('DISTANCE'), box=TOP); d.slide('DISTANCE', .03, .2, 1.6); d.number('N_DISTANCE', 5); d.stroke([w('D_ANGLE', .2, .3), w('D_ANGLE', .8, .3), w('D_ANGLE', .75, .8)], 1.6); d.number('N_ANGLE', 315); d.wait(.6)
    d.say('A *yellow* name was changed. A double-click on it: back as it was.', at=w('L_DISTANCE'), box=TOP); d.double_click(w('L_DISTANCE')); d.wait(1.6)
    d.say('SOFT 4: a blurred edge. Its color is the **right** color of your hand: navy.', at=w('SOFT'), box=TOP); d.number('N_SOFT', 4); d.wait(1.4)
    d.say('MIX AND BLEND: how much of all this. 70 percent.', at=w('MIXFOLD'), box=TOP); d.click(w('MIXFOLD')); d.wait(.8); d.number('N_MIX', 70); d.wait(1.2)
    d.say('Good? SAVE it under a name, and it is in the list for the next time.', at=w('SAVE'), box=TOP); d.click(w('SAVE')); d.wait(1); d.type('SOFT BLUE'); d.key('Return'); d.wait(1.4); d.click(w('OK')); d.wait(1.6)
    d.say('The next layer, and `Ctrl+F`: the same once more, *without* a window.', box=TOP, tail=False); d.click(d.layer('STAR')); d.wait(.5); d.key('ctrl+f'); d.wait(1.4)
    for n in ('GEM', 'KEY', 'POTION', 'CHEST'): d.click(d.layer(n)); d.wait(.4); d.key('ctrl+f'); d.wait(.9)
    d.say('Too much on the last one? `Ctrl+Shift+F`, BLEND LAST EFFECT, takes some back, *afterwards*.', box=TOP, tail=False); d.key('ctrl+shift+f'); d.wait(1.4); d.slide('S_OPACITY', .98, .4, 1.8); d.wait(1.2); d.key('Escape'); d.wait(1)
    d.say('One window to learn, and you know them all.', box=TOP, tail=False); d.move(p(96, 122)); d.wait(3)
