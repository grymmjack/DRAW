"""EP9.06: the list of all code effects, a burning word (FIRE), an evening SKY, a BRICK-WALL in a box, Ctrl+F for a tower of the same bricks."""
import os
from PIL import Image, ImageDraw
TITLE = '9.06 - Fire, snow and other code effects'
TOP = (380, 84)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe'), 'CODE_EDITOR': '/bin/true'}
LEARN = ['All in one list', 'Try before you decide', 'Set a word on fire', 'A sky, a wall', 'Repeat the last one']
NEXT = ['Live effects, shadow and glow', 'The effect window', 'Write your own code layer']
COLORS = dict(N='#281e46', V='#5a2850', O='#ff8c1e', Y='#ffe65a', R='#dc3214', B='#8c3c28', M='#b4a08c', K='#50140a')
ART = """
NNNNNNNNNNNNNNNN
NNNNNYNNNNNNNNNN
NNYNNNNNNYNNNYNN
NNNOYNNNOYNNONNN
NYNOONNOYONNOYNN
NOYOYONOYYOYOONN
VOYYYOOYYYOYYOVV
VOKYKYKKYKKKYOVV
VRKYKYKYKYKYYRVV
VRKKKYKYKYKYRRVV
VRKRKRKKKRKRRVVV
BBBMBBBBMBBBBMBB
MMMMMMMMMMMMMMMM
BMBBBBMBBBBMBBBB
MMMMMMMMMMMMMMMM
BBBMBBBBMBBBBMBB""".split()


def word():
    import cards
    s = Image.new('L', (24, 8)); ImageDraw.Draw(s).text((0, 0), 'HOT', 255, cards.font(8)); b = s.getbbox(); s = s.crop(b).point(lambda v: 255 * (v > 90)); s = s.resize((s.width * 5, s.height * 5), 0)
    im = Image.new('RGBA', (160, 100)); im.paste(Image.new('RGBA', s.size, '#8c1400'), ((160 - s.width) // 2, 52), s); return im


def before(d): c = Image.new('RGBA', (160, 100)); d.layers(('SKY', c), ('WALL', c), ('WORD', word())); d.wait(.6); d.move((2000, 1150))


def film(d):
    w = d.win
    LOW = (400, 1200)
    def pick(row): d.click(w('EFFECT', .4, (11 + 19.15 * row) / 459)); d.shown(); d.wait(1.5)
    d.say('A word on a clear layer. EFFECTS > ==CODE EFFECT==.', box=TOP, tail=False); d.click(d.layer('WORD')); d.wait(.4); d.menu('effects', 'CODE EFFECT'); d.shown(); d.wait(.5)
    d.say('Each of these is a small program that changes a picture. Click one, and look: ==SNOW==.', at=w('EFFECT', .4, .98), box=LOW); pick(23)
    d.say('==ICICLES==, ==DRIP==, ==ELECTRIFY==. Nothing is done to your picture yet.', at=w('PREVIEW'), box=LOW); pick(19); pick(15); pick(16)
    d.say('And ==FIRE==.', at=w('EFFECT', .4, (11 + 19.15 * 17) / 459), box=LOW); pick(17); d.move(w('PREVIEW')); d.wheel(True, 2); d.wait(1)
    d.say('HEIGHT and WIND: pull, and the preview follows.', at=w('HEIGHTP'), box=LOW); d.slide('HEIGHTP', .17, .12); d.shown(); d.slide('WIND', .5, .7); d.shown(); d.wait(1.2)
    d.say('PRESET has more fires: the wheel goes through them.', at=w('PRESET'), box=(1300, 1200)); d.move(w('PRESET')); [(d.wheel(False, 1), d.shown(), d.wait(.7)) for _ in range(7)]; [(d.wheel(True, 1), d.shown()) for _ in range(6)]; d.wait(1)
    d.say('==OK==. One `Ctrl+Z` would take it back.', at=w('OK'), box=(1300, 1200)); d.click(w('OK')); d.wait(2)
    d.say('Under the word wait two empty layers. The lowest: EFFECTS > RENDER > ==SKY==.', at=d.layer('SKY'), box=TOP); d.click(d.layer('SKY')); d.wait(.4); d.menu('effects', 'RENDER', 'SKY'); d.shown()
    d.say('SKY: ==SUNSET==. And ==M==: see it together with the other layers.', at=w('TIME'), box=LOW); d.move(w('TIME')); d.wheel(False, 2, .5); d.shown(); d.wait(.6); d.click(w('UX_GM')); d.wait(1.8); d.click(w('OK')); d.wait(2)
    d.say('Then the wall. `M`, and a box where the bricks shall be.', at=d.layer('WALL'), box=TOP); d.click(d.layer('WALL')); d.wait(.3); d.key('m'); d.stroke([d.px(0, 72), d.px(159, 99)], 1.2); d.wait(.6)
    d.say('EFFECTS > TEXTURE > ==BRICK-WALL==. The preset ==PIXEL BRICKS== is made for small pictures.', box=TOP, tail=False); d.menu('effects', 'TEXTURE', 'BRICK-WALL'); d.shown(); d.move(w('PRESET')); d.wheel(False, 7, .5); d.shown(); d.wait(1.4); d.click(w('OK')); d.wait(1.8)
    d.say('A tower? Another box, and `Ctrl+F`: the last effect again, the same values, *no window*.', at=d.px(12, 60), box=TOP); d.stroke([d.px(0, 34), d.px(21, 71)], 1); d.wait(.4); d.key('ctrl+f'); d.wait(3); d.key('ctrl+d'); d.wait(.6)
    with d.cut(): d.move((2000, 1150)); d.wait(.6)
    d.say('A few clicks, and not one pixel of it painted by hand.', box=TOP, tail=False); d.wait(2.4)
