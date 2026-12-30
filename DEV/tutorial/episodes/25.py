"""EP25: ten small tips: Alt+click, middle button, held E, straight lines, a command by name, the lock, held Space, sums, copy all."""
from PIL import Image, ImageDraw
TITLE = '25 - Ten tips that save time'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, DARK = 31, 0, 2, 22, 21, 11, 10
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Colors from the picture', 'A borrowed eraser', 'Straight lines', 'Move while you draw', 'Sums in number boxes']
NEXT = ['The next playlist: Drawing in detail']
COLORS = dict(K='#000000', Y='#ffff55', W='#ffffff', G='#a8a8a8', O='#ffa800')
ART = """
.....KKKKKK.....
...KKYYYYYYKK...
..KYYWWYYYYYYK..
..KYWWYYYYYYYK..
.KYYWYYYYYYYYYK.
.KYYYYYYYYYYYYK.
.KYYYYYYYYYYYYK.
..KYYYYYYYYYYK..
..KYYYYOOYYYYK..
...KYYYOOYYYK...
....KYYOOYYK....
.....KKKKKK.....
.....KGGGGK.....
.....KKKKKK.....
.....KGGGGK.....
......KKKK......""".split()


def scene():
    im = Image.new('RGBA', (128, 128), '#55ffff'); d = ImageDraw.Draw(im)
    d.rectangle((0, 92, 127, 127), fill='#00a800'); d.rectangle((10, 52, 52, 96), fill='#a85400', outline='#000000'); d.polygon(((4, 52), (31, 28), (58, 52)), fill='#a80000', outline='#000000')
    d.rectangle((26, 74, 36, 96), fill='#000000'); return im


def robot():
    im = Image.new('RGBA', (128, 128)); d = ImageDraw.Draw(im)
    d.rectangle((78, 56, 102, 76), fill='#a8a8a8', outline='#000000'); d.rectangle((83, 62, 87, 67), fill='#ffffff', outline='#000000'); d.rectangle((93, 62, 97, 67), fill='#ffffff', outline='#000000')
    d.rectangle((82, 78, 98, 98), fill='#5555ff', outline='#000000'); d.rectangle((84, 99, 88, 108), fill='#a8a8a8', outline='#000000'); d.rectangle((92, 99, 96, 108), fill='#a8a8a8', outline='#000000'); d.line((90, 50, 90, 56), fill='#000000'); return im


def before(d):
    d.layers(('HOUSE', scene()), ('ROBOT', robot())); d.click(d.layer('HOUSE')); d.key('ctrl+d')


def film(d):
    p = d.px; drag = lambda a, b, s=.8, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(66, 20))
    d.say('Ten small things that make you faster.', box=TOP, tail=False); d.wait(1.4)
    d.say('**1.** `Alt`+click takes a color from the picture. The *right* button takes it as background color.', at=p(16, 60), box=SIDE); d.key('b'); d.move(p(16, 60)); d.hold('Alt_L'); d.click(p(16, 60)); d.let_go('Alt_L'); d.wait(.6); d.key(']', 4, .1); d.stroke([p(62, 98), p(74, 98)], .5); d.wait(.5)
    d.say('**2.** The *middle* button drags the view. Twice quickly, and it is back.', box=SIDE, tail=False); drag((60, 60), (84, 74), 1, button=2); d.wait(.8); d.click(d.px(60, 60), 2); d._button(2, True); d._button(2, False); d.wait(1); d.fit(); d.wait(.6)
    d.say('**3.** __Hold__ `E`: the eraser. Let go, and you have your tool again.', box=SIDE, tail=False); d.move(p(110, 112)); d.hold('e'); drag((106, 112), (118, 112), .6); d.let_go('e'); d.wait(.6); d.key('ctrl+z'); d.wait(.4)
    d.say('**4.** `Shift`+*right*-click: a straight line from the last point. A fence is quick.', box=SIDE, tail=False); d.click(d.chip(WHITE)); d.key('[', 5, .08); d.click(p(56, 104))
    for q in ((72, 104), (72, 114), (56, 114), (56, 104)): d.move(p(*q)); d.hold('Shift_L'); d.right_click(p(*q)); d.let_go('Shift_L')
    d.wait(.5)
    d.say('**5.** `?`, and any command by its name.', box=TOP, tail=False); d.key('question'); d.wait(.8); d.type('toggle grid'); d.wait(1.2); d.key('Return'); d.wait(1.2); d.key("'"); d.wait(.4)
    d.say('**6.** The lock of a layer, and a huge brush: a new color in one stroke.', at=d.layer('ROBOT', 'lock'), box=(1180, 420)); d.click(d.layer('ROBOT')); d.click(d.layer('ROBOT', 'lock')); d.click(d.chip(GOLD)); d.key(']', 9, .06); d.stroke([p(84, 90), p(96, 90), p(84, 95), p(96, 95)], 1.2); d.wait(.8)
    d.click(d.layer('HOUSE'))
    d.say('**7.** __Hold__ `Space` while you drag a shape: it *moves*. Let go, and it grows again.', box=SIDE, tail=False); d.key('Shift_L+c'); d.click(d.chip(WHITE)); pts = [p(70, 14), p(84, 22)]
    d.move(pts[0]); d._button(1, True); d.glide([pts[0], pts[1]], .7); d.hold('space'); d.glide([pts[1], p(100, 24)], .9); d.let_go('space'); d.glide([p(100, 24), p(112, 30)], .7); d._button(1, False); d.wait(.6)
    d.key('b'); d.wait(.4)
    d.say('**8.** Number boxes can count: double-click one and type `6*4+1`.', at=d.bar(24, 1.3), box=(700, 300)); d.double_click(d.bar(24, 1.3)); d.wait(.4); d.key('ctrl+a'); d.type('6*4+1', 200); d.wait(.5); d.key('Return'); d.wait(1)
    d.say('**9.** `Ctrl+Shift+C` copies what you *see*, all layers together. `Ctrl+V` puts it down as one.', box=SIDE, tail=False); d.key('ctrl+shift+c'); d.wait(.6); d.key('ctrl+v'); d.wait(1.8); d.key('ctrl+z'); d.wait(.4)
    d.say('**10.** A `.draw` file is a PNG inside. Name a copy `.png`, and every program shows it.', box=SIDE, tail=False); d.wait(2.2)
    d.say('That was the first playlist. Now draw something!', box=TOP, tail=False); d.move(p(70, 60)); d.wait(3)
