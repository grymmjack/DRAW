"""EP6.12: MENU.RIP over the modem, then a skyline on a RIP layer: bars, a fill pattern, lines, a flood, a stroke font, one undo, 2400 baud, a .rip."""
import os
from PIL import Image
TITLE = '6.12 - Draw a RIP screen'
TOP = (620, 130)
LOW = (620, 1190)
LEARN = ['What RIPscrip is', 'Start a screen', 'Every tool is a command', 'Watch it arrive', 'Save a .rip']
NEXT = ['Buttons on a RIP screen', 'ANSI art, your first screen', 'A teletext page']
COLORS = dict(K='#000000', B='#0000aa', C='#55ffff', Y='#ffff55', G='#aaaaaa', D='#555555', H='#333333', R='#aa0000', T='#00aaaa')
ART = """
KBBBBBBBBBBBBBBK
KBCBCBCCBCBBYYBK
KBCCCBCBBCCBYYBK
KBBBBBBBBBBBBBBK
KBBGGBBBBDBBBBBK
KBGGGBBBBDBRRBBK
KBGYGBHHBDBTTBBK
KBGGGBHHBYBTTBBK
KBGYGBHHBDBTYDDK
KBGGGBHHBDKTTDDK
KBGGGBHHBYKKTDDK
KBGYGBHHBDYKTDDK
KBGGGBHHBDKKTDDK
KBGGGBHHBDKKTDDK
KBGGGBHHBDKKTDDK
KKKKKKKKKKKKKKKK""".split()


def before(d): d.open_one('SAMPLES/RIP/MENU.RIP')


def film(d):
    p, o = d.px, d.props; bar = lambda x1, y1, x2, y2, s=.5: (d.stroke([p(x1, y1), p(x2, y2)], s), d.wait(.2))
    fg = lambda n: d.click(d.chip(n))
    def opt(n, i): x, y = o(n); d.click((x, y)); d.wait(.9); d.click((x, y + 44 + 38.5 * i)); d.wait(.6)
    d.say('1992. A *bulletin board* wants to send a picture, but the modem is slow. So it sends how to *draw* it: ==RIPscrip==.', box=TOP, tail=False); d.wait(1)
    d.say('VIEW > MODEM PREVIEW, or `.` on the number pad: this is what a caller saw.', box=TOP, tail=False); d.key('KP_Decimal'); d.wait(.3); d.hush(); d.wait(5)
    d.say('790 bytes. And you can read them: a color, a line, a line ...', at=d.modem('BACK'), box=(1300, 500)); d.key('Home'); d.wait(.4)
    for i in range(14): d.key('Right', gap=.05); d.wait(.22)
    d.wait(1); d.hush(); d.key('Escape'); d.wait(.6)
    d.say('Now one of your own. `Ctrl+N`, SYSTEMS, ==RIPSCRIP==: 640 x 350, 16 colors.', box=(420, 130), tail=False); d.key('ctrl+n'); d.wait(1.2)
    with d.cut(): d._dont_save()
    d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('RIPSCRIP')); d.wait(2.2); d.hush()
    with d.cut():
        q = [l.split() for l in open(d.dump, encoding='latin-1') if l.startswith('WIN preview')]
        if q: x, y, w, h = map(int, q[0][2:6]); d.click(((x + w - 4) * d.k, (y + 4) * d.k)); d.wait(.6)
        d.move((1500, 1250))
    d.say('The layer is a *recording*. Each tool adds a command at its end. A night sky: `Shift+R`.', at=d.layer('', 'name'), box=TOP); d.click(d.chip(1)); d.key('shift+r'); d.wait(.3); bar(0, 0, 639, 349, 1); d.wait(.8)
    d.say('8 commands for all of this, and the panel knows how long they take at 2400 baud.', at=(2250, 760), box=TOP); fg(14); d.key('shift+c'); bar(500, 30, 560, 80, .7); d.key('shift+r'); fg(7); bar(40, 150, 130, 349); bar(130, 110, 200, 349); d.wait(1)
    d.say('FILL has twelve ==patterns==. HATCH, for a front of glass.', at=o('FILL'), box=TOP); opt('FILL', 7); fg(8); bar(205, 180, 290, 349, .8); d.wait(.8); opt('FILL', 1)
    d.say('A few more, and light in the windows.', box=TOP, tail=False)
    with d.fast(3):
        for c, *b in ((8, 295, 130, 350, 349), (0, 355, 200, 460, 349), (3, 465, 160, 530, 349), (8, 535, 220, 639, 349)): fg(c); bar(*b, .4)
        fg(14)
        for x, y in ((60, 170), (90, 170), (60, 200), (150, 130), (170, 160), (310, 150), (330, 180), (380, 220), (410, 250), (490, 180)): bar(x, y, x + 12, y + 14, .2)
    d.wait(.4)
    d.say('`L` for a roof, and `F` ==floods== it, up to the color around it.', at=p(497, 145), box=TOP); d.key('l'); fg(4)
    for a, b in (((466, 160), (497, 128)), ((497, 128), (529, 160)), ((529, 160), (466, 160))): d.stroke([p(*a), p(*b)], .5)
    d.wait(.3); d.key('f'); d.click(p(497, 150)); d.wait(1.2)
    d.say('`T`, a click, and the name of the board. FONT: the letters every caller had. GOTHIC, size 5.', at=o('FONT'), box=TOP); d.key('t'); opt('FONT', 4); d.double_click(o('TEXT_SIZE')); d.key('ctrl+a'); d.type('5'); d.key('Return'); d.wait(.4); fg(11); d.click(p(40, 30)); d.type('NIGHT CITY', 170); d.wait(.6); d.key('Escape'); d.wait(.6)
    d.say('A recording only goes forward. `Ctrl+Z` takes the *last* thing back, and no more.', at=o('ONE_UNDO'), box=TOP); d.key('l'); fg(12); d.stroke([p(100, 300), p(600, 60)], .7); d.wait(.9); d.key('ctrl+z'); d.wait(.8); d.stroke([p(322, 130), p(322, 70)], .6); d.wait(.8)
    d.say('`.` again: your city arrives, in the order in which you drew it.', box=TOP, tail=False); d.wait(.4); d.hush(); d.key('KP_Decimal'); d.wait(1.2)
    d.say('Too fast to see? `Down`: 1200 baud, 300.', at=d.modem('SPEED'), box=(1300, 500)); d.key('Down', 2, .5); d.key('Home'); d.key('space'); d.wait(7); d.hush(); d.wait(2); d.key('Up', 2, .3); d.key('Escape'); d.wait(.6)
    at = os.path.join(d.home, 'rip'); os.makedirs(at, exist_ok=True)
    d.say('EXPORT writes the ==.rip==. A whole city, smaller than this *sentence* would be as a picture.', at=o('EXPORT'), box=TOP); d.click(o('EXPORT')); d.save_as(os.path.join(at, 'city.rip'), 14); d.wait(2.4)
