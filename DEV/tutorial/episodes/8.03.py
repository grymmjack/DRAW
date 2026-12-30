"""EP8.03: strokes on a treasure map: heads with E while dragging, width with Ctrl+Shift+wheel, dashes, ends, joins, align, copy / paste of a style, a brush along a line, the default style."""
from PIL import Image, ImageDraw
import random
TITLE = '8.03 - Strokes, arrows and dashes'
TOP = (380, 84)
LOW = (400, 1150)
LEARN = ['Arrow heads', 'Width with the wheel', 'Dashes and ends', 'Outside or inside', 'Copy a style', 'A brush on a line']
NEXT = ['Colors that flow, gradients on shapes', 'Bend shapes with nodes', 'Move a shape over the frames']
COLORS = dict(P='#e6cd96', D='#b99b5f', G='#82a05a', R='#d23232', K='#463219', B='#78aabe')
ART = """
DPPPPPPPPPPPPPPD
PPPPPPPPPPPPPPPP
PPGGGGPPPPRPPRPP
PGGGGGGGPPPRRPPP
PGGGGGGGGPPRRPPP
PGGGGKGGGGRPPRPP
PPGGGGGGGGGPPPPP
PPPGGGGKGGGGPPPP
PPPPGGGGGGGGPPPP
PPKPPGGGGKGGPPPP
PPPPPPGGGGGPPPPP
PKPPPPPPPPPPBBPP
PPPPPPPPPPPBBBBP
PPKPPPPPPPPPBBPP
PPPPPPPPPPPPPPPP
DPPPPPPPPPPPPPPD""".split()
FOOT = ['.ooo.oo.', 'ooooo.oo', '.ooo.oo.']


def chart():
    im = Image.new('RGBA', (160, 100), '#e6cd96'); g = ImageDraw.Draw(im); r = random.Random(7)
    for _ in range(420): g.point([r.randint(0, 159), r.randint(0, 99)], fill=r.choice(('#d7be87', '#eedaa8', '#cdb47d')))
    g.polygon([(24, 26), (44, 14), (84, 12), (118, 18), (138, 34), (140, 56), (122, 74), (92, 80), (60, 76), (36, 62), (22, 44)], fill='#96af69', outline='#6e6437')
    for x, y in ((50, 26), (58, 24), (66, 27), (54, 30), (62, 31)): g.polygon([(x - 3, y + 3), (x, y - 3), (x + 3, y + 3)], fill='#5a7841')
    for x, y in ((96, 26), (106, 29)): g.polygon([(x - 7, y + 8), (x, y - 4), (x + 7, y + 8)], fill='#a08c64', outline='#6e5a3c')
    for i, row in enumerate(FOOT):
        for j, c in enumerate(row):
            if c == 'o': g.point([8 + j, 88 + i], fill='#5a321e')
    g.rectangle([0, 0, 159, 99], outline='#aa8c55'); return im


def before(d): d.picture(chart(), 'MAP'); d.move((2000, 1150))


def film(d):
    p, o = d.px, d.props; wheel = lambda up, n: (d._key('keydown', 'ctrl'), d._key('keydown', 'shift'), d.wait(.2), d.wheel(up, n, .3), d.wait(.2), d._key('keyup', 'shift'), d._key('keyup', 'ctrl'), d.wait(.6))
    d.say('A map, and somewhere on it a treasure. A new vector layer, and red.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(.6); d.click(d.chip(22)); d.wait(.3)
    d.say('`L`, a line to the island. While you drag, `E` changes its *end*: an ==arrow==, a square, a dot. `S` its start.', at=p(20, 84), box=LOW); d.key('l'); d.wait(.3); d.stroke([p(10, 70), p(27, 52)], 1.1, tap=('e',)); d.wait(.8); print(d.objects())
    d.say('`Ctrl+Shift` and the wheel over it: ==thicker==, a pixel a notch. With any tool.', at=p(16, 63), box=LOW); d.move(p(16, 63)); wheel(True, 2)
    d.say('`B`, and the way across the island, in one stroke.', at=p(80, 50), box=LOW); d.key('b'); d.wait(.4); d.stroke([p(32, 48), p(46, 40), p(60, 46), p(70, 58), p(86, 60), p(98, 50), p(112, 48)], 2); d.wait(.6)
    d.say('`V`, a click on it, and ==FILL AND STROKE== has everything it knows. STYLE: DASHES, long ones. ENDS: ROUND.', at=o('TAB3') if d.value('TAB') else (2300, 760), box=TOP); d.key('v'); d.wait(.4); d.click(p(60, 46)); d.wait(.8); d.click(o('TAB3')); d.wait(.6); d.spin('WIDTH', '2'); d.spin('DASH', 'LONG DASHES'); d.wait(.5); d.spin('CAP', 'ROUND'); d.wait(.8)
    d.say('A camp and a lake: `R` and `C`. They should look like the way. `Ctrl+Shift+C` on it, `Ctrl+Shift+V` on them: only the ==style==.', at=p(60, 46), box=LOW); d.key('ctrl+shift+c'); d.wait(.6); d.key('Escape'); d.key('r'); d.wait(.3); d.stroke([p(40, 52), p(54, 62)], .7); d.key('c'); d.wait(.3); d.stroke([p(110, 58), p(126, 68)], .7); d.wait(.4); d.key('v'); d.wait(.3)
    d.click(p(47, 52)); d.wait(.5); d.key('ctrl+shift+v'); d.wait(.8); d.click(p(118, 58)); d.wait(.5); d.key('ctrl+shift+v'); d.wait(1)
    d.say('A closed line can lie *on* the edge, ==OUTSIDE== or ==INSIDE==. ALIGN, with a wide line you see it.', at=o('ALIGN'), box=TOP); d.click(p(47, 52)); d.wait(.6); d.spin('DASH', 'SOLID'); d.spin('WIDTH', '4'); d.wait(.5); d.spin('ALIGN', 'OUTSIDE'); d.wait(1); d.spin('ALIGN', 'INSIDE'); d.wait(1)
    d.say('And ==JOINS== are its corners: MITER, ROUND, BEVEL.', at=o('JOIN'), box=TOP); d.spin('ALIGN', 'OUTSIDE'); d.spin('JOIN', 'ROUND'); d.wait(1); d.spin('JOIN', 'BEVEL'); d.wait(1.2); print(d.objects())
    d.say('Now a real trick. Two small feet on the map: `M`, a box, `Ctrl+B`, and they are a *brush*.', at=p(12, 89), box=(400, 900)); d.click(d.layer('LAYER 1')); d.wait(.4); d.key('m'); d.wait(.3); d.stroke([p(8, 88), p(15, 90)], .7); d.wait(.3); d.key('ctrl+b'); d.wait(.8); d.key('ctrl+d'); d.wait(.4)
    d.say('The way again: STROKE, FROM ==BRUSH==, and LAID: ==ALONG==. Somebody walked here.', at=o('TAB2') if d.value('TAB') else (2300, 760), box=TOP); d.click(d.layer('VECTOR')); d.wait(.6); d.key('v'); d.wait(.3); d.click(p(60, 46)); d.wait(.8); d.click(o('TAB2')); d.wait(.6); d.click(o('S_BRUSH')); d.wait(1); d.spin('S_LAID', 'ALONG'); d.wait(.8); d.spin('S_GAP', '3'); d.wait(1)
    d.say('The arrow has the look for the rest. VECT > STYLE > ==SET DEFAULT FROM SELECTION==, and new lines are born like it. An X.', at=p(16, 63), box=LOW); d.click(p(16, 63)); d.wait(.6); d.menu('vect', 'STYLE', 'SET DEFAULT'); d.wait(.6); d.key('Escape'); d.key('l'); d.wait(.4)
    d.stroke([p(116, 42), p(126, 52)], .6); d.wait(.3); d.stroke([p(126, 42), p(116, 52)], .6); d.wait(.8); print(d.objects())
    d.say('Dig *there*.', at=p(121, 47), box=LOW); d.key('b'); d.move((2000, 1150)); d.wait(2.4)
