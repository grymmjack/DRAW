"""EP5.04: gradients: a bin in the sky, the GRADIENT EDITOR (a color added, moved, changed), ORDERED 8X8, a round one for the sun."""
from PIL import Image, ImageDraw
TITLE = '5.04 - Gradients for painting'
TOP = (380, 84)
SIDE = (1880, 760)
LOW = (380, 1000)
LEARN = ['Fill with a gradient', 'Mix your own', 'Colors on the bar', 'Dots, not a smooth run', 'A round one']
NEXT = ['Paint with MyPaint brushes', 'Patterns that repeat']
COLORS = dict(A='#301848', B='#682860', C='#b83c58', D='#f07040', E='#ffb050', F='#fff0a0', H='#181028')
ART = """
AAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAA
ABAAABAAABAAABAA
BBBABBBABBBABBBA
BBBBBBBBBBBBBBBB
CBBBCBBBCBBBCBBB
CCBCCCBCCCBCCCBC
CCCCCFFFFCCCCCCC
DCCCFFFFFFCCDCCC
DDCFFFFFFFFDDDCD
DDDFFFFFFFFDDDDD
EDDFFFFFFFFDEDDD
EEEFFFFFFFFEEEEE
HHEEFFFFFFEEHHHE
HHHHHFFFFHHHHHHH
HHHHHHHHHHHHHHHH""".split()


def hills():
    im = Image.new('RGBA', (160, 100)); g = ImageDraw.Draw(im); K = '#181028'
    g.polygon(((0, 72), (24, 62), (52, 76), (86, 66), (120, 78), (146, 64), (159, 70), (159, 99), (0, 99)), fill='#2c1c40')
    g.polygon(((0, 86), (40, 78), (90, 90), (130, 82), (159, 88), (159, 99), (0, 99)), fill=K); g.ellipse((64, 34, 96, 66), fill='#ffffff')
    g.polygon(((52, 76), (86, 66), (120, 78), (120, 84), (52, 84)), fill='#2c1c40'); g.polygon(((0, 86), (40, 78), (90, 90), (130, 82), (159, 88), (159, 99), (0, 99)), fill=K); return im


def before(d):
    d.picture(hills(), 'dusk'); d.wait(.3)


def film(d):
    p = d.px; b = d.bin; w = d.win
    strip = lambda pct, low=False: w('STRIP', .02 + pct * .0096, .8 if low else .2)
    def color(hexa):
        d.click(w('COL', .75)); d.wait(.3); d.key('ctrl+a'); d.wait(.2); d.type('#' + hexa, 90); d.key('Tab'); d.wait(.9)
    d.move(p(40, 30))
    d.say('Hills, a sun, and no sky. It is evening, so *one* color will not do.', box=TOP, tail=False); d.wait(2)
    d.say('`F2`: the Drawer shows [gradients]{gold}. Click one, then `F` and the sky.', at=b(2), box=LOW); d.key('F2'); d.wait(1); d.click(b(2)); d.wait(.6); d.key('f'); d.click(p(40, 20)); d.wait(1.8)
    d.say('It works, but these are not the colors of an evening. `Ctrl+Z`. Right-click the bin: EDIT GRADIENT.', at=b(2), box=TOP); d.key('ctrl+z'); d.wait(.5); d.right_click(b(2)); d.wait(1); d.click(d.bin_menu('EDIT GRADIENT')); d.wait(1.6)
    d.say('The bar has a mark for every color. This one: IS > OWN, and a dark violet.', at=w('STRIP', .02), box=SIDE); d.click(strip(0, True)); d.wait(.4); d.click(w('IS_OWN')); d.wait(.6); color('201040')
    d.say('The other end is empty. ALPHA 100, and orange.', at=w('STRIP', .98), box=SIDE); d.click(strip(99, True)); d.wait(.4); d.click(w('IS_OWN')); d.wait(.6); color('ffb050'); d.double_click(w('N_ALPHA', .3)); d.key('ctrl+a'); d.type('100'); d.key('Tab'); d.wait(1)
    d.say('A click *on* the bar adds one. Red, in the middle.', at=w('STRIP', .5), box=SIDE); d.click(strip(50)); d.wait(.8); color('b83058')
    d.say('Drag its mark: more night, less fire.', at=w('STRIP', .6), box=SIDE); d.stroke([strip(50, True), strip(66, True)], 1.2); d.wait(1)
    d.say('DITHER mixes the steps out of *dots*, for pixel art. ORDERED 8X8, and OK.', at=w('DITHER'), box=SIDE); d.click(w('DITHER')); d.wait(.8); d.key('Down', 3, .2); d.wait(.3); d.key('Return'); d.wait(1.6); d.click(w('OK')); d.wait(1)
    d.say('The bin has our evening now. The same click again.', at=b(2), box=LOW); d.click(b(2)); d.wait(.4); d.click(p(40, 20)); d.wait(2.2)
    d.say('The bins below mix your *two* colors. A round one, yellow and red: the sun.', at=b(14), box=LOW); d.click(d.chip(30)); d.right_click(d.chip(22)); d.click(b(14)); d.wait(.5); d.click(p(80, 48)); d.wait(2)
    d.say('Two clicks, and a whole evening. `F1` puts the brushes back in the Drawer.', box=TOP, tail=False); d.key('F1'); d.move(p(20, 95)); d.wait(3)
