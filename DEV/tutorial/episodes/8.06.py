"""EP8.06: TRACE BITMAP: an ink drawing (OUTLINE), a 16x16 sprite (PIXEL ART) that grows, the balloon photo (POSTER 6 COLORS) with a new sky, RASTERIZE back to pixels."""
from PIL import Image
import os
TITLE = '8.06 - Trace a picture into shapes'
TOP = (380, 84)
LOW = (400, 1150)
LEARN = ['Trace a drawing', 'Smooth a sprite', 'Make it huge', 'A photo as a poster', 'Back to pixels']
NEXT = ['Combine and cut shapes', 'Turn a photo into pixel art', 'SVG files, in and out']
COLORS = dict(K='#281428', R='#dc3232', r='#aa1e32', W='#fff5e6', w='#dcc8b4', E='#281428')
ART = """
................
.....KKKKKK.....
...KKRRWWRRKK...
..KRRRRWWRRRRK..
.KRWWRRRRRRWWRK.
.KRWWRRRRRRWWRK.
KRRRRRRWWRRRRRRK
KRRRRRRWWRRRRRRK
KrrrRRRRRRRRrrrK
.KKrrrrrrrrrrKK.
...KKWWWWWWKK...
...KWWEWWEWWK...
...KWWEWWEWWK...
...KwWWWWWWwK...
....KwwwwwwK....
.....KKKKKK.....""".split()


def sprite():
    im = Image.new('RGBA', (112, 80))
    for y, r in enumerate(ART):
        for x, c in enumerate(r):
            if c != '.': im.putpixel((4 + x, 4 + y), tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    return im


def ink(d):
    """A pixel of the drawing that is ink, near its middle."""
    im = Image.open(os.path.join(os.path.dirname(__file__), '../../../SAMPLES/COLORING PAGES/UNDER WATER.png')).convert('L')
    return next((x, y) for y in range(40, 90) for x in range(70, 120) if all(im.getpixel((x + i, y + j)) < 60 for i in (0, 1) for j in (0, 1)))


def before(d): d.open_one('SAMPLES/COLORING PAGES/UNDER WATER.png'); d.wait(1); d.move((2000, 1150))


def film(d):
    p = d.px
    def pop(k, y): a = [int(v) for v in d._lines('POPUP')[k][2:6]]; d.click(((a[0] + 55) * d.k, (a[1] + y) * d.k)); d.wait(.9)
    def trace(): d.right_click(d.layer('LAYER 1')); d.wait(.8); pop(0, 79); pop(1, 9); d.wait(1.6)
    def line(x, s=1.1): a = d.win('PREVIEW'); d.stroke([a, (a[0] + x, a[1])], s)
    d.say('A page to color, 247 pixels wide. Every line is stairs. Right-click its layer: ==TURN IT INTO== > VECTOR: TRACE BITMAP.', at=d.layer('LAYER 1'), box=(1300, 500)); trace()
    d.say('On the left of the line what it was, on the right what it will be. Pull the line. For ink: ==OUTLINE==.', at=d.win('PREVIEW'), box=(400, 1190)); d.click(d.win('c_MODE', .1)); d.wait(1.5); a = d.win('PREVIEW'); line(-480); d.wait(.6); d.stroke([(a[0] - 480, a[1]), a], .9); d.wait(.4); d.click(d.win('OK')); d.wait(2)
    d.say('A vector layer over the old one. All the ink is one *shape*: `V`, a click on a line, a right-click on a color.', at=p(87, 62), box=LOW); d.key('v'); d.wait(.3); o = ink(d); d.click(p(*o)); d.wait(.7); d.right_click(d.chip(2)); d.wait(1.2); d.key('Escape'); d.wait(.6); d.hush()
    with d.cut(): d.picture(sprite(), 'SPRITE'); d.wait(.8); d.move((2000, 1150))
    d.say('A sprite, 16 by 16. The same way, and the mode ==PIXEL ART==.', at=p(12, 12), box=LOW); trace(); d.click(d.win('c_MODE', .9)); d.wait(1.2); a = d.win('PREVIEW'); line(-460); d.wait(1); d.click(d.win('OK')); d.wait(1.5)
    d.say('`Ctrl+A`, `Shift`, and pull its corner. Five times as big, and *not one* stair.', at=p(60, 60), box=LOW); d.key('v'); d.wait(.3); d.key('ctrl+a'); d.wait(.6);
    for _ in range(2):  # a busy machine can lose the press
        o = [x[2] for x in d.objects()]; b = (min(x[0] for x in o), min(x[1] for x in o), max(x[2] for x in o), max(x[3] for x in o))
        if b[2] > 40: break
        d.stroke([d.grip(b), p(b[0] + 72, b[1] + 69)], 1.4, holding=('shift',)); d.wait(.8)
    d.key('Escape'); d.wait(1.4); d.hush()
    with d.cut(): d.open_one('SAMPLES/COLOR-TEST/PHOTOS/LANDSCAPE-BALLOON.jpg'); d.wait(1.5); d.move((2000, 1150))
    d.say('A photo has too many colors for that. The preset ==POSTER 6 COLORS==: large, flat pieces.', at=d.layer('LAYER 1'), box=(1300, 500)); trace(); d.click(d.win('PRESET')); d.wait(.8); q = d.win('PRESET'); d.click((q[0], q[1] + 240)); d.wait(3); a = d.win('PREVIEW'); line(-420); d.wait(1); d.click(d.win('OK')); d.wait(3)
    d.say('Every piece is an object. A click on the sky with `V`, a right-click on a color, and once more: *evening*.', at=p(200, 80), box=LOW); d.key('v'); d.wait(.3); d.click(p(200, 80)); d.wait(.9); d.right_click(d.chip(21)); d.wait(1); d.click(p(640, 90)); d.wait(.7); d.right_click(d.chip(30)); d.wait(1.2); d.key('Escape'); d.wait(.8)
    d.say('And back: VECT > CONVERT > ==RASTERIZE TO PIXEL LAYER==. Now you can paint on it.', at=p(640, 60), box=LOW); d.menu('vect', 'CONVERT', 'RASTERIZE TO PIXEL'); d.wait(1.6); d.key('b'); d.click(d.chip(0)); d.key(']', 12, .05); d.wait(.3)
    for x, y in ((850, 230), (930, 180), (1010, 250)): d.stroke([p(x - 40, y - 14), p(x, y + 10), p(x + 40, y - 14)], .6); d.wait(.2)
    d.say('(The mode ==PIXELS== makes no curves: every pixel stays, as a shape.)', box=TOP, tail=False); d.move((2000, 1150)); d.wait(2)
