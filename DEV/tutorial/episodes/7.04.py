"""EP7.04: modulators on lanes: a sign that swings (LFO SINE + pivot), a torch that flickers (NOISE), a firefly that wanders, hills that drift as a group, a BLUR lane."""
from PIL import Image, ImageDraw
import random
TITLE = '7.04 - Wobble without keys'
SIDE = (1560, 760)
LEARN = ['Let a layer sway', 'How far, how fast', 'Flicker like fire', 'Move a group', 'Blur over time']
NEXT = ['One drawing that moves', 'Record with your tools', 'Clips that keep playing']
COLORS = dict(N='#14143c', S='#ffffff', B='#7a4a20', Y='#ffff55', O='#ff8c1e', G='#2c2c64', K='#101024', P='#aaaaaa')
ART = """
NSNNNNNNNNNSNNNN
NNNNNPPPPPPNNNNN
NNNNNNNNNNPNNNNN
NNNNNNBBBBBBBNNN
NYNNNNBYYBYYBNNN
NNNNNNBBYYBBBNNN
NNNNNNBBBBBBBNNN
NNNYNNNNNNNNNNNN
NNNNNNNNNNNNNYNN
NNNNNNNNNNNNNONN
GGNNNNNNNNNNOYON
GGGGNNNNNGGGOOOG
GGGGGGGGGGGGGPGG
KKKKKKKKKKKKKPKK
KKKKKKKKKKKKKPKK
KKKKKKKKKKKKKKKK""".split()
W, H = 96, 64


def pic(f):
    im = Image.new('RGBA', (W, H)); f(ImageDraw.Draw(im)); return im


def sky(g):
    g.rectangle([0, 0, W, H], fill='#14143c'); r = random.Random(3)
    for _ in range(34): g.point((r.randrange(W), r.randrange(38)), fill=r.choice(('#ffffff', '#8888cc')))
    g.ellipse([72, 5, 82, 15], fill='#ffffcc'); g.ellipse([69, 3, 79, 13], fill='#14143c')


def hill1(g): g.polygon([(-10, 64), (-10, 50), (12, 41), (34, 50), (60, 43), (88, 51), (110, 44), (110, 64)], fill='#24245a')
def hill2(g): g.polygon([(-10, 64), (-10, 57), (20, 52), (48, 57), (78, 50), (110, 58), (110, 64)], fill='#101030')
def post(g): g.rectangle([30, 8, 33, 63], fill='#5a3414'); g.rectangle([22, 10, 62, 12], fill='#5a3414'); g.rectangle([80, 42, 82, 63], fill='#5a3414'); g.rectangle([78, 40, 84, 43], fill='#777788')
def sign(g):
    for x in (40, 58): g.line([x, 13, x, 18], fill='#aaaaaa')
    g.rectangle([36, 19, 62, 33], fill='#8c5a28', outline='#5a3414'); g.rectangle([42, 22, 50, 30], fill='#ffff55'); g.rectangle([51, 24, 53, 28], outline='#ffff55'); g.rectangle([42, 21, 50, 23], fill='#ffffff')
def flame(g): g.ellipse([76, 30, 86, 41], fill='#ff5a1e'); g.polygon([(77, 34), (81, 23), (85, 34)], fill='#ff5a1e'); g.ellipse([78, 33, 84, 41], fill='#ffc828'); g.ellipse([80, 36, 82, 40], fill='#ffffff')
def fly(g): g.rectangle([12, 34, 15, 37], fill='#7da03c'); g.rectangle([13, 35, 14, 36], fill='#ffffaa')


def before(d):
    d.sheet((W, H), 24, 12, ('SKY', pic(sky)), ('HILL 1', pic(hill1)), ('HILL 2', pic(hill2)), ('POST', pic(post)), ('SIGN', pic(sign)), ('FLAME', pic(flame)), ('FIREFLY', pic(fly)), name='night', cols=5)
    d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.taller(4); d.click(d.layer('SIGN')); d.key('KP_End'); d.wait(.4); d.move((2000, 1150))


def film(d):
    L, q = d.xlane, d.pane
    def play(s=4): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    def ask(name, lane, item, v): d.right_click(L(name, lane, 3)); d.wait(.6); d.click(d.xitem(item)); d.wait(.7); d.key('ctrl+a'); d.type(str(v), 120); d.wait(.3); d.key('Return'); d.wait(.6)
    def mod(name, lane, kind): d.right_click(L(name, lane, 3)); d.wait(.7); d.click(d.xitem(kind)); d.wait(.7)
    def lanes(name): d.click(d.xname(name, 'arrow')); d.wait(.6)
    d.say('A quiet night, and nothing moves. 24 frames, each layer drawn *once*.', box=SIDE, tail=False); play(2.4)
    d.say('The sign: its lanes, + LANE, ==ROTATE==.', at=d.xname('SIGN', 'arrow'), box=SIDE); lanes('SIGN'); d.lane('SIGN', 'ROTATE', 1); d.wait(.8)
    d.say('You could set keys. Or a right-click on the row, ==LFO: SINE==, and it swings by itself.', at=L('SIGN', 'ROTATE', 3), box=SIDE); mod('SIGN', 'ROTATE', 'SINE'); d.wait(.6)
    d.say('AMOUNT is how far: 10 degrees. PERIOD how fast: once in 24 frames.', at=L('SIGN', 'ROTATE', 3), box=SIDE); ask('SIGN', 'ROTATE', 'AMOUNT', 10); ask('SIGN', 'ROTATE', 'PERIOD', 24); play()
    d.say('It turns about the middle of the frame. ==PIVOT X== and ==PIVOT Y== put that point on the beam: 49 and 12.', at=q(49, 12), box=SIDE); d.lane('SIGN', 'PIVOTX', 1); d.xkey('SIGN', 'PIVOTX', 1, 49); d.lane('SIGN', 'PIVOTY', 1); d.xkey('SIGN', 'PIVOTY', 1, 12); play()
    d.say('Fire is not even. FLAME, OPACITY, ==NOISE==: 40, a new value every 2 frames.', at=d.xname('FLAME'), box=SIDE); lanes('SIGN'); lanes('FLAME'); d.lane('FLAME', 'OPACITY', 1); d.xkey('FLAME', 'OPACITY', 1, 75); mod('FLAME', 'OPACITY', 'NOISE'); ask('FLAME', 'OPACITY', 'AMOUNT', 40); ask('FLAME', 'OPACITY', 'PERIOD', 2); play()
    d.say('The firefly: NOISE on ==X== and on ==Y==. It goes where it likes.', at=q(13, 35), box=SIDE); lanes('FLAME'); lanes('FIREFLY')
    for n, a, p in (('X', 12, 6), ('Y', 9, 8)): d.lane('FIREFLY', n, 1); mod('FIREFLY', n, 'NOISE'); ask('FIREFLY', n, 'AMOUNT', a); ask('FIREFLY', n, 'PERIOD', p)
    play(5)
    d.say('24 frames, and periods of 24, 2, 6 and 8: they fit into it, and the loop has *no jump*.', box=SIDE, tail=False); d.wait(2)
    d.say('The hills together: `Ctrl`-click both, `Ctrl+Shift+G`. A ==group== has lanes, too.', at=d.layer('HILL 1'), box=SIDE); lanes('FIREFLY'); d.click(d.layer('HILL 2')); d.hold('ctrl'); d.click(d.layer('HILL 1')); d.let_go('ctrl'); d.key('ctrl+shift+g'); d.wait(1)
    g = next(l.split(' ', 3)[3].strip() for l in open(d.dump, encoding='latin-1') if l.startswith('LAYERN ') and 'GROUP' in l.upper())
    d.say('X: 0 to -8. All of them drift.', at=d.xname(g), box=SIDE); lanes(g); d.lane(g, 'X', 1); d.xkey(g, 'X', 24, -8); play()
    d.say('And ==BLUR== on the sign: 6 on frame 1, 0 on frame 8. It comes into focus.', at=d.xname('SIGN'), box=SIDE); lanes(g); lanes('SIGN'); d.lane('SIGN', 'BLUR', 1); d.xkey('SIGN', 'BLUR', 1, 6); d.xkey('SIGN', 'BLUR', 8, 0); d.wait(.6)
    d.say('`.` on the number pad. No new drawing, and *everything* lives.', box=SIDE, tail=False); d.wait(1.2); d.hush(); d.key('KP_Delete'); d.wait(8); d.key('Escape'); d.wait(.6)
