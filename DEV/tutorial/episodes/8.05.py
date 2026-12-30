"""EP8.05: VECT > PATH: UNION a cloud, SUBTRACT a moon, INTERSECT a leaf, a key from ring + shaft, a marquee that cuts, the eraser on a line, OUTLINE STROKE, DIVIDE."""
from PIL import Image, ImageDraw
TITLE = '8.05 - Combine and cut shapes'
TOP = (380, 84)
LOW = (400, 1150)
LEARN = ['Two become one', 'Cut a hole', 'Keep what they share', 'Cut with a box', 'Rub a line apart']
NEXT = ['Bend shapes with nodes', 'SVG files, in and out', 'Slices, many files from one picture']
COLORS = dict(K='#282d46', T='#3c4669', W='#ffffff', Y='#ffe678', G='#64c864', O='#ffaa3c')
ART = """
KKKKKKKKKKKKKKKK
KTTTTTTKKTTTTTTK
KTTWWTTKKTYYTTTK
KTWWWWTKKYYTTTTK
KWWWWWWKKYYTTTTK
KTTTTTTKKYYYTTTK
KTTTTTTKKTYYYYTK
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK
KTTTTGTKKTOOTTTK
KTTGGGTKKOTTOTTK
KTGGGTTKKOTTOTTK
KTGGGTTKKTOOTTTK
KTGGTTTKKTTOTTTK
KTTTTTTKKTTOOTTK
KKKKKKKKKKKKKKKK""".split()


def tiles():
    im = Image.new('RGBA', (160, 100), '#282d46'); g = ImageDraw.Draw(im)
    for x in (6, 82):
        for y in (5, 52): g.rounded_rectangle([x, y, x + 71, y + 42], 5, fill='#3c4669')
    return im


def before(d): d.picture(tiles(), 'TILES'); d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(.6); d.click(d.clear_chip()); d.right_click(d.chip(31)); d.move((2000, 1150))


def film(d):
    p = d.px; nl = d.clear_chip
    def circ(x, y, r, s=.6): d.key('c'); d.wait(.25); d.stroke([p(x - r, y - r), p(x + r, y + r)], s); d.wait(.35)
    def rect(a, b, s=.6): d.key('r'); d.wait(.25); d.stroke([p(*a), p(*b)], s); d.wait(.35)
    def both(a, *more):
        d.key('Escape'); d.key('v'); d.wait(.3); d.click(p(*a)); d.wait(.4)
        for m in more: d._key('keydown', 'shift'); d.wait(.1); d.click(p(*m)); d._key('keyup', 'shift'); d.wait(.35)
    def path(row): d.menu('vect', 'PATH', row); d.wait(.9)
    def fill(n): d.key('Escape'); d.right_click(d.chip(n)); d.wait(.3)
    d.say('Four empty tiles, four icons. A cloud first: circles and a box, one over the other.', at=p(41, 26), box=LOW); circ(28, 30, 8); circ(41, 24, 11); circ(54, 30, 8); rect((28, 30), (54, 38))
    d.say('`Ctrl+A`, and VECT > PATH > ==UNION==: now it is *one* shape.', at=p(41, 24), box=LOW); d.key('v'); d.wait(.3); d.key('ctrl+a'); d.wait(.7); path('UNION'); d.wait(.5)
    d.say('A moon: a yellow circle, and a second one that takes a bite.', at=p(118, 26), box=LOW); fill(30); circ(116, 26, 16); fill(22); circ(125, 21, 14)
    d.say('A click on one, `Shift+click` on the other, and ==SUBTRACT==. The lower one stays, and keeps its color.', at=p(106, 30), box=LOW); both((104, 30), (130, 18)); path('SUBTRACT')
    d.say('A leaf is what two circles have in common: ==INTERSECT==.', at=p(41, 74), box=LOW); fill(10); circ(34, 74, 16); circ(49, 74, 16); both((22, 74), (62, 74)); path('INTERSECT'); d.wait(.4)
    d.say('A key. A ring is a circle with a smaller one taken *out*.', at=p(96, 74), box=LOW); fill(21); circ(98, 74, 11); circ(98, 74, 5); both((89, 74), (98, 76)); path('SUBTRACT')
    d.say('The shaft and two teeth, and ==UNION== for all of it.', at=p(120, 74), box=LOW); d.key('Escape'); rect((108, 72), (142, 76)); rect((130, 75), (133, 84)); rect((138, 75), (141, 82)); both((89, 74), (120, 74), (132, 81), (140, 80)); path('UNION')
    d.say('Selections *cut*. `M`, a box over the end of the key, and pull: it breaks, right on the line.', at=p(134, 74), box=LOW); d.key('Escape'); d.key('m'); d.wait(.3); d.stroke([p(120, 64), p(148, 90)], .8); d.wait(.5); d.stroke([p(126, 74), p(131, 70)], .8) ; d.wait(1.2)
    d.say('Not good. `Ctrl+Z`: each of these is one step back.', at=p(120, 74), box=LOW); d.key('ctrl+z'); d.wait(.8); d.key('ctrl+d'); d.wait(.4)
    d.say('Wind. `L`, a line, three pixels wide. And `E`, the *eraser*, right through it, twice: ==three lines==.', at=p(41, 42), box=LOW); d.key('Escape'); d.click(d.chip(5)); d.key('l'); d.wait(.3); d.stroke([p(26, 43), p(56, 43)], .7); d.wait(.3); d.key('v'); d.click(p(40, 43)); d.wait(.6); d.click(d.props('TAB3')); d.wait(.4); d.spin('WIDTH', '3'); d.key('Escape'); d.key('e'); d.wait(.4)
    d.stroke([p(36, 40), p(36, 46)], .5); d.wait(.4); d.stroke([p(46, 40), p(46, 46)], .5); d.wait(.8)
    d.say('A line has no inside. PATH > ==OUTLINE STROKE==, and it is a shape, with corners to pull (`A`).', at=p(30, 43), box=LOW); d.key('v'); d.wait(.3); d.click(p(29, 43)); d.wait(.5); path('OUTLINE STROKE'); d.key('a'); d.wait(1.4)
    d.say('EXCLUDE leaves out what they share, DIVIDE keeps all the pieces. Try them on two circles.', box=TOP, tail=False); d.wait(1); d.key('Escape'); d.key('b'); d.move((2000, 1150)); d.wait(1.6)
