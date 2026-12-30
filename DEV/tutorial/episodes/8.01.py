"""EP8.01: a vector layer: shapes from the tools, colors, V: move, scale, turn, Alt+drag, a smart shape's numbers, order, group, anti-aliasing."""
from PIL import Image, ImageDraw
import random
TITLE = '8.01 - Vector layers, shapes that stay shapes'
TOP = (380, 84)
LOW = (400, 1130)
LEARN = ['A vector layer', 'Line and fill', 'Move, scale, turn', 'Shapes with numbers', 'Order and groups', 'Soft or hard edges']
NEXT = ['Bend shapes with nodes', 'Strokes, arrows and dashes', 'Combine and cut shapes']
COLORS = dict(S='#8cc8ff', R='#ff5555', D='#aa0000', W='#c8f0ff', K='#1e1e28', G='#808080', L='#3c3c46', Y='#ffff55', w='#ffffff')
ART = """
SSSSSSSSSSSSSSSS
SSSSSSSSSSSSSSSS
SSSSDDDDDDSSSSSS
SSSDWWWDWWDSSSSS
SSSDWWWDWWDSSSSS
SSDWWWWDWWWDSSSS
SDDDDDDDDDDDDDDS
DRRRRRRRRRRRRRYD
DRRRYRRRRRRRRRYD
DRRYYYRRRRRRRRRD
DRRRYRRRRRRRRRRD
DDKKKDDDDDDKKKDD
SKKGKKSSSSKKGKKS
LLKKKLLLLLLKKKLL
LLLLLLLLLLLLLLLL
wwLLLwwwLLLwwwLL""".split()


def street():
    im = Image.new('RGBA', (160, 100), '#8cc8ff'); g = ImageDraw.Draw(im); r = random.Random(3)
    for x, h in ((0, 34), (22, 22), (40, 42), (66, 28), (88, 38), (112, 24), (134, 44)):
        g.rectangle([x, 74 - h, x + 24, 74], fill='#6e8cb4')
        for wy in range(78 - h, 70, 8):
            for wx in range(x + 4, x + 22, 6): g.rectangle([wx, wy, wx + 2, wy + 3], fill=r.choice(('#ffffb4', '#5a78a0', '#5a78a0')))
    g.rectangle([0, 74, 160, 100], fill='#3c3c46'); g.rectangle([0, 74, 160, 76], fill='#a0a0aa')
    for x in range(4, 160, 26): g.rectangle([x, 91, x + 13, 92], fill='#ffffff')
    return im


def before(d): d.picture(street(), 'STREET'); d.move((2000, 1150))


def obs(d): return [(int(l[1]), l[3], list(map(float, l[6:10])), l[5]) for l in d._lines('VECO')]


def film(d):
    p = d.px; mid = lambda b: ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2)
    def shape(key, a, b, s=.9): d.key(key); d.wait(.3); d.stroke([p(*a), p(*b)], s); d.wait(.4)
    def sel(): return next(o[2] for o in obs(d) if o[3] != '0')
    d.say('What you paint is pixels, and pixels *forget* what they were. Not on this layer: LAYER > NEW LAYER OF KIND > ==NEW VECTOR LAYER==.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(1)
    d.say('FG is the ==line== of a shape, and BG is its ==fill==. A click for one, a right-click for the other.', at=d.chip(22), box=LOW); d.click(d.chip(0)); d.wait(.3); d.right_click(d.chip(22)); d.wait(.6)
    d.say('The same tools as always. `R`, a box, and a smaller one on it.', at=p(60, 60), box=LOW); shape('r', (22, 56), (104, 76), 1.1); shape('r', (42, 40), (80, 56)); d.right_click(d.chip(5)); shape('r', (46, 43), (76, 53), .8)
    d.say('`C`, a wheel.', at=p(40, 76), box=LOW); d.right_click(d.chip(14)); shape('c', (32, 68), (47, 83)); w = mid(obs(d)[-1][2])
    d.say('`V`, the *Move tool*. Here it picks shapes up, not pixels. Drag the wheel, and press `Alt` on the way: a ==copy==.', at=p(*w), box=LOW); d.key('v'); d.wait(.6); d.alt_drag(p(w[0] - 3, w[1] + 3), p(83, w[1] + 3)); d.wait(.6); print(len(obs(d)))
    d.say('The roof sits too far to the left. A click on it, `Shift+click` on its window, and a pull.', at=p(44, 42), box=LOW); d.click(p(44, 48)); d.wait(.6); d._key('keydown', 'shift'); d.click(p(52, 48)); d._key('keyup', 'shift'); d.wait(.8); d.stroke([p(50, 49), p(55, 49)], .9); d.wait(.6); print(obs(d))
    d.say('One click, on the roof alone. A right-click on a color, and *it* has that color. Nothing is painted over.', at=d.chip(27), box=LOW); d.click(p(49, 42)); d.wait(.4); d.right_click(d.chip(27)); d.wait(1.6); d.right_click(d.chip(22)); d.wait(.6)
    d.say('A star for the door. `S`, the smart shapes: POLYGON, from its middle outwards.', at=p(64, 66), box=LOW); d.key('Escape'); d.key('s'); d.wait(.6); d.click(d.bar(66)); d.wait(.3); d.right_click(d.chip(30)); d.wait(.3); d.stroke([p(64, 66), p(71, 73)], 1); d.wait(.8)
    d.say('A star? `V`, a click on it, and Tool Options still knows its numbers. ==POINTS==, to the left.', at=d.bar(79), box=TOP[0:1] + (300,)); d.key('v'); d.wait(.3); d.click(p(64, 66)); d.wait(.6); d.stroke([d.bar(79, .5), d.bar(79, .23)], 1.4); d.wait(1); print(obs(d)); shot('1') if 'shot' in globals() else None
    d.say('What is in front? `Ctrl+PgDn` puts the star behind the car, `Ctrl+PgUp` in front again.', at=p(64, 66), box=LOW); d.key('ctrl+Next', 5, .3); d.wait(1.2); d.key('ctrl+Prior', 5, .3); d.wait(.8)
    d.say('`Ctrl+A`, all of it, and `Ctrl+G`: a ==group==. The car is *one* thing.', at=p(64, 66), box=LOW); d.key('ctrl+a'); d.wait(.6); d.key('ctrl+g'); d.wait(1); b = sel(); print(b); shot('2') if 'shot' in globals() else None
    d.say('A corner makes it smaller, with `Shift` it keeps its shape. And big again: always *clean*.', at=p(b[0], b[1]), box=LOW); d.stroke([p(b[0] - 1.6, b[1] - 1.6), p(b[2] - (b[2] - b[0]) * .4, b[3] - (b[3] - b[1]) * .4)], 1.4, holding=('shift',)); d.wait(1.2); c = sel(); print(c); shot('3') if 'shot' in globals() else None
    d.stroke([p(c[0] - 1.6, c[1] - 1.6), p(c[2] - 98, c[3] - 98 * (c[3] - c[1]) / (c[2] - c[0]))], 1.6, holding=('shift',)); d.wait(1.2); c = sel(); print(c); shot('4') if 'shot' in globals() else None
    d.say('Click it once more, and the corners ==turn== it.', at=p(c[2], c[1]), box=TOP); d.click(p(c[0] + 14, c[3] - 25)); d.wait(.8); d.stroke([p(c[2] + 1.6, c[1] - 1.6), p(c[2] - 10, c[1] - 14)], 1.2); d.wait(1.2); shot('5') if 'shot' in globals() else None; d.key('ctrl+z'); d.wait(.6)
    d.say('VECT > ==ANTI-ALIASING==: soft edges, or hard pixels. The shapes are the same.', at=p(c[2], c[1]), box=TOP); d.key('Escape'); d.menu('vect', 'ANTI-ALIASING'); d.wait(1.8); d.menu('vect', 'ANTI-ALIASING'); d.wait(1); shot('6') if 'shot' in globals() else None
    d.say('Save it as .draw. Tomorrow, every one of these is *still* a shape.', box=TOP, tail=False); d.wait(1.5)
