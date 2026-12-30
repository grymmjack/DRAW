"""EP13: copy and paste onto a layer, into the same layer, stamped copies, cut to a layer, from other programs."""
import math
from PIL import Image, ImageDraw
TITLE = '13 - Copy, cut and paste'
GOLD, BLUE = 21, 2
TOP = (380, 84)
SIDE = (1880, 620)
LEARN = ['Copy and paste', 'Into the same layer', 'Stamp copies', 'Cut out to a layer', 'From other programs']
NEXT = ['Layers, the basics', 'Move tool and smart guides']
COLORS = dict(K='#000000', B='#55ffff', W='#ffffff', G='#a8a8a8')
ART = """
KKKKKKKKK.......
KBBBKBBBK.......
KBBBKBBBK.......
KBBBKBBBK.......
KKKKKKKKK.......
KBBBKBBBK.......
KBBBKBBBKGGGGGGG
KBBBKBBBKGWWGWWG
KKKKKKKKKGWWGWWG
.......GGGGGGGGG
.......GWWGWWGWG
.......GWWGWWGWG
.......GGGGGGGGG
.......GWWGWWG..
.......GWWGWWG..
.......GGGGGGG..""".split()


def house():
    im = Image.new('RGBA', (128, 128), '#55ffff'); d = ImageDraw.Draw(im); k = '#000000'
    d.rectangle((0, 108, 127, 127), fill='#00a800'); d.rectangle((20, 34, 107, 108), fill='#ffc0ff', outline=k)
    d.polygon(((12, 34), (30, 12), (97, 12), (115, 34)), fill='#a80000', outline=k)
    d.rectangle((28, 42, 41, 57), fill='#5555ff', outline=k); d.line((28, 49, 41, 49), fill=k); d.line((35, 42, 35, 57), fill=k); d.rectangle((26, 58, 43, 59), fill='#ffffff')
    d.rectangle((56, 76, 72, 108), fill='#783c00', outline=k); d.rectangle((59, 80, 69, 90), fill='#a85400'); d.rectangle((68, 94, 69, 95), fill='#ffa800')
    return im


def cat():  # as if it came from another program
    im = Image.new('RGBA', (26, 22)); d = ImageDraw.Draw(im); c = '#ffa800'
    d.ellipse((3, 9, 21, 20), fill=c); d.ellipse((13, 2, 25, 13), fill=c); d.polygon(((14, 5), (15, 0), (18, 4)), fill=c); d.polygon(((21, 4), (24, 0), (25, 6)), fill=c)
    d.line((3, 14, 0, 6), fill=c, width=2); d.point(((17, 7), (22, 7)), fill='#000000'); d.point((20, 9), fill='#ff5555')
    for x in (7, 10, 17): d.rectangle((x, 18, x + 1, 21), fill=c)
    return im


def before(d):
    d.new_image('128'); d.picture(house(), 'house')


def film(d):
    p = d.px; WIN = ((26, 42), (43, 59)); drag = lambda a, b, s=1, **k: d.stroke([p(*a), p(*b)], s, **k)
    d.move(p(64, 70))
    d.say('This house has one window. Must we draw the others? No!', box=TOP, tail=False); d.wait(1.8)
    d.say('`M`, a box round it. `Ctrl+C` copies, `Ctrl+V` pastes.', box=TOP, tail=False); d.key('m'); drag(*WIN); d.wait(.4); d.key('ctrl+c'); d.wait(.5); d.key('ctrl+v'); d.wait(1)
    d.say('The copy is on a **new layer**, in the same place, and the Move tool is in your hand.', at=d.layer(''), box=(1180, 420)); d.wait(2)
    d.say('Drag it.', box=SIDE, tail=False); drag((35, 50), (64, 50)); d.wait(1)
    d.say('`Ctrl+Z` until its row is gone. Now the other way.', box=SIDE, tail=False); d.key('ctrl+z', 3, .6); d.wait(.6)
    d.say('`Ctrl+Alt+V`: the copy floats on the layer you are on. Drag it, and `Enter` puts it down.', box=SIDE, tail=False); d.key('ctrl+alt+v'); d.wait(.8); drag((35, 50), (64, 50)); d.wait(.5); d.key('Return'); d.wait(.8)
    d.say('A whole row? __Hold__ `Alt` when you let go: it stamps one, and goes on floating.', box=SIDE, tail=False); d.key('ctrl+alt+v'); d.wait(.6)
    here = (35, 50)
    for to in ((93, 50), (93, 88)):
        d.move(p(*here)); d.hold('Alt_L'); drag(here, to, .9); d.let_go('Alt_L'); d.wait(.4); here = to
    d.say('`Enter` ends it.', box=SIDE, tail=False); d.key('Return'); d.key('ctrl+d'); d.wait(1)

    d.say('Now the door. A box round it, and `Ctrl+Alt+X` cuts it out to a layer of its own.', box=SIDE, tail=False); d.key('m'); drag((56, 76), (72, 108)); d.wait(.3); d.key('ctrl+alt+x'); d.wait(1.6)
    d.say('It is free of the wall: move it aside, and the house is open.', at=d.layer(''), box=(1180, 420)); d.key('v'); drag((64, 92), (47, 92)); d.wait(1.4)
    d.say('`Ctrl+Alt+C` does the same, but the wall stays as it is.', box=SIDE, tail=False); d.wait(2)
    d.say('`Ctrl+Shift+C` copies what you *see*, of all layers together.', box=SIDE, tail=False); d.wait(2)
    d.hush()
    with d.cut(): d.key('ctrl+d'); d.clipboard(cat())
    d.say('A picture copied in another program? `Ctrl+Shift+V`, and it is here, on a new layer.', box=SIDE, tail=False); d.key('ctrl+shift+v'); d.wait(1.4)
    d.say('Drag it where it belongs.', box=SIDE, tail=False); drag((60, 62), (20, 108)); d.wait(1)
    d.say('Two more keys: `Delete` clears what is selected, `Backspace` fills it.', box=SIDE, tail=False); d.wait(2.2)
    d.say('`Ctrl+C`, `Ctrl+V`, and one window becomes a home.', box=SIDE, tail=False); d.move(p(112, 118)); d.wait(3)
