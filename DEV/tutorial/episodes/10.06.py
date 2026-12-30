"""EP10.06: a C=128 picture and its 15:32 pixels, the PX box, a round circle, the CRT effect and its presets; AA zoomed out and ACTUAL PIXELS."""
import os, subprocess
from PIL import Image, ImageDraw
from film import ROOT
TITLE = '10.06 - True pixels and an old screen'
TOP = (380, 1190)
LEARN = ['Pixels not square', 'Its own shape', 'The glow of a tube', 'Smooth when far out', 'Only the view changes']
NEXT = ['Preview and full screen', 'Start a new picture', 'Art for old computers']
COLORS = dict(K='#1c1c30', M='#505064', G='#3cff5a', g='#1e8c32', D='#082810', L='#aaaabe', R='#e63c3c')
ART = """
................
.KKKKKKKKKKKKKK.
KMLLLLLLLLLLLLMK
KLKKKKKKKKKKKKLK
KLKDDGGGGGGDDKLK
KLKDGGGGGGGGDKLK
KLKDGKKGGKKGDKLK
KLKDggggggggDKLK
KLKDGGGGGGGGDKLK
KLKDGKGGGGKGDKLK
KLKDggKKKKggDKLK
KLKDDGGGGGGDDKLK
KLKKKKKKKKKKKKLK
KMMMMMMMMMMMRMMK
.KKKKKKKKKKKKKK.
...KKKKKKKKKK...""".split()


def bridge():
    """1920 x 1200: thin lines, the kind that breaks up when it is shown small."""
    im = Image.new('RGBA', (1920, 1200), '#f0e6d2'); d = ImageDraw.Draw(im); d.fontmode = '1'; ink = '#28325a'
    d.ellipse([1300, 140, 1560, 400], fill='#f08250'); d.rectangle([0, 960, 1919, 1199], fill='#96bec8')
    for y in range(980, 1200, 24): d.line([(0, y), (1919, y)], fill='#6496aa', width=2)
    for x in (480, 1440): d.rectangle([x - 26, 260, x - 14, 1010], fill=ink); d.rectangle([x + 14, 260, x + 26, 1010], fill=ink); [d.line([(x - 20, y), (x + 20, y + 60), (x - 20, y + 60), (x + 20, y)], fill=ink, width=3) for y in range(280, 940, 60)]
    d.rectangle([0, 800, 1919, 816], fill=ink); d.line([(0, 850), (1919, 850)], fill=ink, width=3)
    for x in range(0, 1920, 40): d.line([(x, 816), (x + 20, 850), (x + 40, 816)], fill=ink, width=2)
    y = lambda x: 270 + 500 * (1 - abs(x - 960) / 480) ** 2 * 1 if False else (270 + 500 * (1 - (abs(x - 960) / 480) ** 2) if abs(x - 960) <= 480 else 270 + (abs(x - 960) - 480) * 530 / 480)
    for a in range(0, 1919, 6): d.line([(a, y(a)), (a + 6, y(a + 6))], fill=ink, width=4)
    for x in range(12, 1920, 24): d.line([(x, y(x)), (x, 800)], fill=ink, width=2)
    return im


def box(d):
    a, b, y = d.state('PXV')[3:6]; return (int(a) + int(b)) // 2 * d.k, int(y) * d.k


def before(d):
    """A fair as a C=128 picture: DRAW itself makes it from the scene (160 x 120, drawn wide first)."""
    os.makedirs(d.home + '/c128', exist_ok=True); im = Image.open(os.path.join(ROOT, 'SAMPLES/ANIMPROJECTS/carnival/carnival.gif')).convert('RGB'); im.resize((640, 200), Image.NEAREST).save(d.home + '/wide.png')
    subprocess.run([os.path.join(ROOT, os.environ.get('DRAW_BIN', 'DRAW.run')), d.home + '/wide.png', '--export', d.home + '/c128/fair.prg', '--export-set', 'FORMAT=C128-PRG', '--export-set', 'DITHER=NONE'], env=d.env, cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    d.new_image('32'); d.move((1500, 1350))


def film(d):
    p = d.px; w = d.win
    d.say('Every screen of today has *square* pixels. The old ones often had not. `Ctrl+N`, ==SYSTEMS==: the C=128 with its 80 columns.', box=TOP, tail=False)
    d.key('ctrl+n'); d.wait(1); d._dont_save(); d.click(d.field('TAB1')); d.wait(1); at = d.system('C=128 80 COLUMNS'); d.click(at); d.wait(1.6); d.double_click(at); d.wait(1.4)
    d.say('640 x 200 pixels, and yet it stands tall: *each pixel* is twice as high as wide. ==PX 15:32== says so.', at=box(d), box=TOP); d.wait(1.5)
    d.say('A circle with `Shift` is round on the *screen*. In pixels it is wide.', at=p(320, 100), box=TOP); d.key('c'); d.stroke([p(230, 20), p(410, 104)], 1.4, holding=('shift',)); d.wait(1.6); d.hush()
    with d.cut(): d.open(d.home + '/c128/fair.prg'); d.key('b'); d.move((1500, 1350)); d.wait(1)
    d.say('A finished picture for it. *Click* the box: square pixels, and the wheel is an egg.', at=box(d), box=TOP); d.click(box(d)); d.wait(2.2)
    d.say('A click again: as people saw it back then. *Only the view* changes, never the picture.', at=box(d), box=TOP); d.click(box(d)); d.wait(2)
    d.say('What is still missing? The old *monitor*. `Ctrl+Alt+O`.', at=p(320, 100), box=TOP); d.key('ctrl+alt+o'); d.wait(2.4)
    d.say('VIEW > ==CRT EFFECT SETTINGS==: lines, glow, dark corners. Or a ==PRESET==: AMBER ...', box=TOP, tail=False); d.menu('view', 'CRT EFFECT SETTINGS'); d.wait(1.2)
    pre = lambda n: (d.click(w('PRESET', .15)), d.wait(.7), d.click(w('PRESET', .15, 1.5 + n)), d.wait(1.8))
    pre(3)
    d.say('... or ==GREEN SCREEN==. ==OK== keeps it.', box=TOP, tail=False); pre(4); d.click(w('OK')); d.wait(2)
    d.say('It is a *view*, too: a file you save or export has none of it. `Ctrl+Alt+O` again, and it is off.', box=TOP, tail=False); d.key('ctrl+alt+o'); d.wait(1.6); d.hush()
    with d.cut(): d.picture(bridge(), 'bridge'); d.key('ctrl+0'); d.wait(.4); d.fit(); d.move((1500, 1350)); d.wait(.8)
    d.say('Another thing of the view: a *large* picture, shown small. Its thin lines break up.', box=TOP, tail=False); d.wait(1)
    with d.near(p(330, 640), 3.2): d.wait(2.4)
    d.say('The ==AA== button: now they are mixed from all of their pixels. Smooth.', at=d.tool('cmd:958'), box=TOP); d.click(d.tool('cmd:958')); d.wait(1.4); d.hush()
    with d.near(p(330, 640), 3.2): d.wait(2.4)
    d.say('`Ctrl+Alt+0`, ==ACTUAL PIXELS==: one of the picture is one of your screen. The status bar says ==1:1==.', box=TOP, tail=False); d.key('ctrl+alt+0'); d.wait(2.6)
