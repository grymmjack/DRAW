"""EP9.08: SAMPLES/3D/SHIP.obj opened, the camera (middle drag, wheel, ISO 2:1), the light moved, R Y 45, BANDS PALETTE OUTLINE, RASTERIZE and a painted window, SHEET of 8 sides."""
from PIL import Image
import os, shutil
TITLE = '9.08 - A 3D model as pixel art'
TOP = (380, 84)
LEARN = ['Open a model', 'Turn the camera', 'Light it', 'Few colors, an outline', 'Eight sides on a sheet']
NEXT = ['Your logo in 3D, turning', 'Isometric blocks, six clicks each', 'Many sprites on one sheet']
COLORS = dict(N='#1c1c30', G='#3c3c5a', W='#f0f0fa', L='#b4b4c8', D='#787890', R='#e63c3c', B='#50b4ff', K='#000000', Y='#ffd23c')
ART = """
NNNNNNNNNNNNNNYN
NNNNNNNNNNNNNYYY
NNNNKKKNNNNNNNYN
NNNKWWRKNNNNNNNN
NNNKWWRRKNNNNNNN
NNNNKWWLRKNNKKNN
NNNKKWWLLKKKRRKN
NNKWWWBBLLLLRRKN
NKWWWWBBBLLDDRKN
KWWWWWWBLLLDDKNN
KKLLLLWWLLDDKNNN
NNKKKLLLLDDDKNNN
NNNNNKKKLDDDDKNN
GGGGGGGNKKKDDDKG
NNNNNNNNNNNKKKKN
GGGGGGGGGGGGGGGG""".split()


def before(d): d.picture(Image.new('RGBA', (128, 96)), 'new'); d.move((2000, 1150))


def film(d):
    import film as F
    o = d.props; at = os.path.join(d.home, 'models'); os.makedirs(at, exist_ok=True)
    for e in ('mtl', 'obj'): shutil.copy(os.path.join(F.ROOT, 'SAMPLES/3D/SHIP.' + e), at)
    def pos(i): l = next(l for l in d._lines('L3DN') if l[1] == str(i)); return d.px(int(l[3]), int(l[4]))
    def press(n): d.seek(n); d.click(o(n)); d.wait(.8)
    d.say('`Ctrl+O` opens 3D models, too: `.obj` and `.glb`. This one is in `SAMPLES/3D`: a ship.', box=TOP, tail=False); d.open(os.path.join(at, 'SHIP.obj')); d.wait(2.5)
    d.say('It is a ==3D layer==: a small stage, with a light and a camera. Drag with the *middle* button, and you walk around it.', at=pos(1), box=TOP); d.stroke([d.px(60, 170), d.px(250, 170), d.px(250, 120), d.px(110, 160)], 3.4, button=2); d.wait(.6)
    d.say('The wheel: ==nearer==.', at=pos(1), box=TOP); d.move(d.px(160, 100)); d.wheel(True, 4, .3); d.wait(1)
    d.say('The panel on the right has everything. CAMERA, ==ISO 2:1==: the view of the old strategy games.', at=(2200, 1040), box=TOP); d.click(d.px(6, 6)); d.wait(.5); press('ISO'); d.wait(1.2)
    d.say('The small *sun* is the light. Click it, `G`, and move: the shade moves along. A click lets go.', at=pos(0), box=TOP); d.click(pos(0)); d.wait(.6); d.key('g'); d.wait(.3); d.glide([pos(0), d.px(60, 60), d.px(270, 40), d.px(140, 30)], 3.6); d.wait(.3); d.click(d.px(140, 30)); d.wait(.8)
    d.say('Now the ship: click it, `R`, `Y`, `90`, `Enter`. It has turned by exactly *90 degrees*.', at=pos(1), box=TOP); d.click(pos(1)); d.wait(.7); d.key('r'); d.wait(.5); d.key('y'); d.wait(.5); d.type('90', 200); d.wait(.6); d.key('Return'); d.wait(1.4)
    d.say('Smooth, like a photo of a toy. PIXELS makes a sprite of it. ==BANDS== on 3: three shades of light.', at=(2200, 1040), box=TOP); d.click(d.px(6, 6)); d.wait(.5); d.seek('BANDS'); d.spin('BANDS', '3'); d.wait(1.2)
    d.say('==PALETTE==: only the colors at the bottom of the window.', at=(2200, 1040), box=TOP); press('PALETTE'); d.wait(1)
    d.say('And ==OUTLINE==: OUTSIDE.', at=(2200, 1040), box=TOP); d.seek('OUTLINE'); d.spin('OUTLINE', '1'); d.wait(1.6)
    d.say('==RASTERIZE== makes an ordinary picture of it. `B`, and you paint on it: a *lamp* for the nose, and a stripe.', at=(2200, 1040), box=TOP); press('RASTER'); d.wait(1)
    d.key('b'); d.wait(.3); d.key(']', 3, .1); d.click(d.chip(22)); d.wait(.3); d.click(d.px(240, 134)); d.wait(.4); d.stroke([d.px(186, 104), d.px(216, 121)], .8); d.wait(1.6)
    d.say('`Ctrl+Z`, and it is a model again. At the end of the panel: 8 ==SIDES==, and ==SHEET...==', at=(2200, 1040), box=TOP); d.key('ctrl+z', 3, .4); d.wait(1); press('SHEET'); d.wait(1); f = os.path.join(d.home, 'sheet', 'SHIP.png'); os.makedirs(os.path.dirname(f), exist_ok=True); d.save_as(f, 30); d.wait(2)
    d.hush(); d.show(f, .5)
    d.say('Eight sides in *one* picture, ready for a game. Not one of them drawn by hand.', box=(980, 1290), tail=False); d.wait(3); d.hush()
