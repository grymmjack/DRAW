"""EP9.09: a logo of flat colors in 24 frames, a 3D layer above it: BOARD, THICK, a stripe painted, a BALL with a picture, TURNTABLE, BANDS, OUTLINE, a GIF."""
from PIL import Image, ImageDraw
import os
TITLE = '9.09 - Your logo in 3D, turning'
TOP = (380, 84)
LEARN = ['Make a layer thick', 'Add a ball', 'Your picture on it', 'Once around', 'Save the GIF']
NEXT = ['A 3D model as pixel art', 'Move a shape over the frames', 'Vector layers, shapes that stay shapes']
COLORS = dict(N='#1c1c30', R='#ff5050', D='#8c1e28', Y='#ffd23c', O='#a06414', W='#ffffff', B='#50b4ff', b='#1e5aa0')
ART = """
NNNNNNNNNNNNNNNN
NNRRRRRRNNNNNNNN
NNRRRRRRRNNNNNNN
NNRRDDDRRRNNNNNN
NNRRDNNRRRDNNNNN
NNRRDNNRRRDNNNNN
NNRRDNNRRRDNBBNN
NNRRDNNRRRDBWBBN
NNRRDNNRRRDBBBBb
NNRRDNNRRDDBBBBb
NNRRRRRRRDDNBBbb
NNRRRRRRDDNNNbbN
NNNDDDDDDNNNNNNN
NNNNNNNNNNNNNNNN
NNYYYYYYYYYYYYNN
NNNOOOOOOOOOOOON""".split()


def logo():
    """A D, a star in it, on nothing."""
    m = Image.new('L', (128, 96)); g = ImageDraw.Draw(m)
    for (a, b, c, e), v in (((34, 14, 94, 81), 255), ((52, 31, 77, 64), 0)): g.rounded_rectangle([a, b, c, e], (e - b) // 2, fill=v, corners=(False, True, True, False))
    im = Image.new('RGBA', (128, 96)); im.paste('#ff5050', (0, 0), m); return im


def planet():
    im = Image.new('RGBA', (128, 96), '#0050be'); g = ImageDraw.Draw(im)
    for x, y, w, h in ((8, 20, 34, 26), (30, 52, 20, 30), (66, 14, 40, 22), (78, 48, 34, 24), (112, 70, 20, 14)): g.ellipse([x, y, x + w, y + h], fill='#28c850')
    g.rectangle([0, 0, 128, 7], fill='#ffffff'); g.rectangle([0, 88, 128, 96], fill='#ffffff'); return im


def before(d):
    d.sheet((128, 96), 24, 12, ('PLANET', [planet()]), ('LOGO', [logo()])); d.wait(.6); d.click(d.layer('PLANET', 'eye')); d.click(d.layer('LOGO')); d.key('KP_Insert'); d.wait(.8); d.move((2000, 1150))


def film(d):
    o = d.props
    def pos(i): l = next(l for l in d._lines('L3DN') if l[1] == str(i)); return (int(l[3]), int(l[4]))
    def press(n): d.seek(n); d.click(o(n)); d.wait(.8)
    d.say('24 frames, and a *flat* logo on the first one. Above it LAYER > NEW LAYER OF KIND > ==NEW 3D LAYER==.', at=d.layer('LOGO'), box=TOP); d.click(d.layer('LOGO')); d.wait(.4); d.menu('layer', 'NEW LAYER OF KIND', 'NEW 3D LAYER'); d.wait(1.6)
    d.say('It begins with a cube. `Delete`, and press ==BOARD==: the layer below becomes a thick board.', at=(2200, 1040), box=TOP); d.key('Delete'); d.wait(.8); press('ADD_BOARD'); d.wait(1.2)
    d.say('Hide the flat one.', at=d.layer('LOGO', 'eye'), box=TOP); d.click(d.layer('LOGO', 'eye')); d.wait(1)
    d.say('Drag with the *middle* button: it has sides.', at=d.pane(64, 48), box=TOP); d.stroke([d.pane(30, 80), d.pane(80, 70), d.pane(20, 78), d.pane(40, 84)], 3.4, button=2); d.wait(.8)
    d.say('==THICK==, in the panel. 0.2 is a sturdy one.', at=(2200, 1040), box=TOP); d.seek('DEPTH'); d.click(o('DEPTH')); d.key('ctrl+a'); d.type('0.2', 90); d.key('Return'); d.wait(1.2)
    d.say('It *follows* the layer. Show the flat one, paint a stripe, hide it again.', at=d.layer('LOGO'), box=TOP); d.click(d.layer('LOGO', 'eye')); d.click(d.layer('LOGO')); d.wait(.4); d.key('b'); d.key(']', 4, .1); d.click(d.chip(30)); d.wait(.3); d.stroke([d.pane(36, 70), d.pane(74, 70)], .9); d.wait(.8); d.click(d.layer('LOGO', 'eye')); d.click(d.layer('3D')); d.wait(1.5)
    d.say('Now a ==BALL==. `G`, and move it beside the logo.', at=(2200, 1040), box=TOP); press('ADD_SPHERE'); d.wait(.8)
    d.key('s'); d.wait(.3); d.type('0.45', 120); d.key('Return'); d.wait(.6); a = pos(2); d.move(d.pane(*a)); d.key('g'); d.wait(.4); d.key('x'); d.glide([d.pane(*a), d.pane(a[0] + 36, a[1] + 8)], 1.4); d.wait(.3); d.click(d.pane(a[0] + 36, a[1] + 8)); d.wait(1)
    d.say('PICTURE: ==LAYER==, and under it which one: the planet waits there, hidden. It wraps around the ball.', at=(2200, 1040), box=TOP); d.seek('PICTURE'); d.spin('PICTURE', '2'); d.wait(.6); d.seek('LAYER'); d.move(o('LAYER')); d.wheel(False, 1); d.wait(.6); d.wait(1.2)
    d.say('Pixel art again: ==BANDS== on 3, ==OUTLINE== OUTSIDE.', at=(2200, 1040), box=TOP); d.seek('BANDS'); d.spin('BANDS', '3'); d.wait(.6); d.seek('OUTLINE'); d.spin('OUTLINE', '1'); d.wait(1.2)
    d.say('And the best button of all: ==TURNTABLE==. The camera goes around once, in 24 frames.', at=(2200, 1040), box=TOP); press('TURNTABLE'); d.wait(2)
    d.say('`Enter` on the number pad.', at=d.pane(64, 48), box=TOP); d.click(d.pane(4, 4)); d.wait(.4); d.key('KP_Enter'); d.wait(6); d.key('KP_Enter'); d.wait(.6)
    d.say('ANIM > EXPORT > ==ANIMATED GIF==, a name, and it turns for everybody.', box=TOP, tail=False); f = os.path.join(d.home, 'turning'); os.makedirs(f, exist_ok=True); g = os.path.join(f, 'logo.gif'); d.menu('anim', 'EXPORT', 'ANIMATED GIF'); d.wait(1); d.save_as(g, 40); d.wait(1.5); d.hush(); d.show(g, 4.5)
