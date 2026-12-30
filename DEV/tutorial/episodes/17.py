"""EP17: the Move tool: drag, arrow keys, Shift+click picks the layer, Alt stamps copies, smart guides and snapping to them."""
from PIL import Image, ImageDraw, ImageFont
import os
TITLE = '17 - Move tool and smart guides'
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Move a layer', 'Nudge by one pixel', 'Pick what you click', 'Stamp copies', 'Lines that help']
NEXT = ['Choose a palette', 'Grid and snap']
COLORS = dict(K='#000000', W='#ffffff', G='#a8a8a8')
ART = """
.......KK.......
......KWWK......
.....KWWWWK.....
....KKKWWKKK....
...K..KWWK..K...
..KWK.KWWK.KWK..
.KWWKKKWWKKKWWK.
KWWWWWWWWWWWWWWK
KGWWWWWWWWWWWWGK
.KGWKKKWWKKKWGK.
..KGK.KWWK.KGK..
...K..KWWK..K...
....KKKWWKKK....
.....KGWWGK.....
......KGGK......
.......KK.......""".split()
WORDS = os.path.join(os.path.dirname(__file__), '../../../ASSETS/FONTS/RETRO/unscii-8.ttf')
SIZE = (160, 120)


def words(text, big, at, color, back='#000000'):
    im = Image.new('RGBA', SIZE); f = ImageFont.truetype(WORDS, 8); t = Image.new('1', (8 * len(text), 8)); ImageDraw.Draw(t).text((0, 0), text, 1, font=f)
    b = t.getbbox(); t = t.crop(b).resize(((b[2] - b[0]) * big, (b[3] - b[1]) * big), Image.NEAREST)
    im.paste(back, (at[0] + 1, at[1] + 1), t); im.paste(color, at, t); return im


def sky():
    im = Image.new('RGBA', SIZE, '#0000a8'); d = ImageDraw.Draw(im)
    for i in range(40): im.putpixel((i * 37 % 160, i * 23 % 84), (255, 255, 255, 255))
    d.rectangle((0, 96, 159, 119), fill='#00a800'); return im


def hero():
    im = Image.new('RGBA', SIZE); d = ImageDraw.Draw(im); x, y = 26, 48
    d.ellipse((x, y, x + 27, y + 27), fill='#55ff55', outline='#000000')
    for e in (6, 16): d.rectangle((x + e, y + 8, x + e + 4, y + 14), fill='#ffffff'); d.rectangle((x + e + 2, y + 10, x + e + 4, y + 14), fill='#000000')
    d.line((x + 8, y + 20, x + 19, y + 20), fill='#000000'); return im


def button():
    im = Image.new('RGBA', SIZE); ImageDraw.Draw(im).rounded_rectangle((92, 78, 137, 91), 3, fill='#a80000', outline='#000000')
    im.alpha_composite(words('START', 1, (96, 82), '#ffffff')); return im


def post():
    im = Image.new('RGBA', SIZE); d = ImageDraw.Draw(im)
    d.rectangle((2, 100, 8, 117), fill='#a85400', outline='#000000'); d.polygon(((2, 100), (5, 96), (8, 100)), fill='#a85400', outline='#000000'); d.rectangle((9, 105, 13, 107), fill='#a85400'); return im


def before(d):
    d.layers(('SKY', sky()), ('FENCE', post()), ('START', button()), ('HERO', hero()), ('LOGO', words('SLIME', 3, (14, 8), '#ffff55')))


def film(d):
    p = d.px; d.logo = p(43, 28); drag = lambda a, b, s=1.1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(130, 40))
    d.say('A title screen, and nothing is in its place. The [MOVE]{gold} tool puts it right.', box=TOP, tail=False); d.wait(1.8)
    d.say('`V` is Move. Drag, and the layer you are on goes along: here the LOGO.', at=d.tool('move'), box=TOP); d.key('v'); d.wait(.3); drag((40, 18), (60, 26)); d.wait(.8)
    d.say('The arrow keys are for the last pixels, one at a time. With `Shift` it is ten.', box=SIDE, tail=False); d.key('Right', 4, .15); d.key('shift+Down', 1); d.key('shift+Up', 1); d.wait(.6); d.key('Return'); d.wait(.4)
    d.say('Another layer? __Hold__ `Shift` and click the thing itself: its layer is picked.', at=d.layer('HERO'), box=(1180, 420)); d.key('v'); d.hold('Shift_L'); d.click(p(38, 58)); d.let_go('Shift_L'); d.wait(1.6)

    d.say('But where is the middle? VIEW > [SMART GUIDES]{gold} knows it.', box=SIDE, tail=False); d.menu('view', 'SMART GUIDES'); d.wait(.6)
    d.say('Drag slowly: a line shows when the hero is in line with the picture, or with another layer.', box=SIDE, tail=False); d.stroke([p(38, 60), p(70, 60), p(78, 62)], 3.4); d.wait(.6)
    d.say('It can jump to these lines, too: EDIT > SNAPPING > SNAP SMART GUIDES.', box=SIDE, tail=False); d.menu('edit', 'SNAPPING', 'SNAP SMART'); d.wait(.6)
    d.say('Now `Shift`+click the button, and drag it below the hero. It holds on by itself.', box=SIDE, tail=False); d.key('v'); d.hold('Shift_L'); d.click(p(94, 80)); d.let_go('Shift_L'); d.wait(.4); d.stroke([p(114, 84), p(90, 86), p(80, 87)], 3); d.wait(.8)
    d.say('The logo, as well.', box=SIDE, tail=False); d.hold('Shift_L'); d.click(d.logo); d.let_go('Shift_L'); d.wait(.3); d.stroke([d.logo, p(31, 24), p(28, 22)], 2.4); d.wait(.8); d.key('Return')

    d.say('One post is no fence. Drag it, and __hold__ `Alt` when you let go: a copy stays there.', box=SIDE, tail=False); d.key('v'); d.hold('Shift_L'); d.click(p(5, 108)); d.let_go('Shift_L'); d.wait(.3)
    d.hold('Alt_L'); drag((5, 108), (17, 108), .9); d.let_go('Alt_L'); d.wait(.6)
    d.say('Or keep `Alt` down and drag again and again.', box=SIDE, tail=False)
    for x in range(17, 53, 12): d.hold('Alt_L'); drag((x, 108), (x + 12, 108), .5); d.let_go('Alt_L')
    d.wait(.8); d.key('Return')
    d.say('`Ctrl+Z` takes back a move, like everything. `Esc` stops a drag while you hold the button.', box=SIDE, tail=False); d.wait(2.2)
    d.say('`V` moves, `Shift` picks, `Alt` copies, and the guides find the middle.', box=SIDE, tail=False); d.move(p(150, 60)); d.wait(3)
