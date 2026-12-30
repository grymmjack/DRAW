"""EP10.04: a sheet of twelve sprites on green with stray dots: EXTRACT IMAGES (BEHIND: BG COLOR, AT LEAST, NAME), then a tile set by the 16 x 16 grid: EXTRACT TO LAYERS FROM GRID."""
import os, random
from PIL import Image, ImageDraw
from film import ROOT
TITLE = '10.04 - Cut a sheet into sprites'
TOP = (900, 1225)
IN = (190, 172)
LEARN = ['Find every sprite', 'Leave out the crumbs', 'Name the files', 'A regular grid', 'Cut into layers']
NEXT = ['Every layer its own file', 'Slices, many files from one picture', 'Make a brush from your art']
COLORS = dict(G='#28a046', g='#1e7832', R='#e63c3c', Y='#ffd23c', B='#50b4ff', W='#ffffff', K='#1c1c30', O='#ff821e')
ART = """
GGGGGGGGGGGGGGGG
GWWWWWWGGWWWWWWG
GWGGGGWGGWGGGGWG
GWGRRGWGGWGYYGWG
GWRRRRWGGWYYYYWG
GWGRRGWGGWGYYGWG
GWGGGGWGGWGGGGWG
GWWWWWWGGWWWWWWG
GGGGGGGGGGGGGGGG
GWWWWWWGGWWWWWWG
GWGGGGWGGWGGGGWG
GWGBBGWGGWGOOGWG
GWBBBBWGGWOOOOWG
GWGBBGWGGWGOOGWG
GWWWWWWGGWWWWWWG
GGGGGGGGGGGGGGGG""".split()
WHO = ('reef/shark', 'reef/crab', 'reef/fish', 'reef/fishblue', 'reef/chest', 'neon/car', 'neon/car2', 'carnival/horse2', 'carnival/balloonblue', 'farm/rooster', 'farm/owl', 'neon/cat')


def monsters():
    im = Image.new('RGBA', (160, 112), '#28a046'); x = y = 8; low = 0
    for n in WHO:
        g = Image.open(f'{ROOT}/SAMPLES/ANIMPROJECTS/{n.split("/")[0]}/brushes/{n.split("/")[1]}.gif'); g.seek(0); g = g.convert('RGBA'); g = g.crop(g.getbbox())
        if x + g.width > 154: x = 8; y += low + 12; low = 0
        im.paste(g, (x, y), g); x += g.width + 12; low = max(low, g.height)
    for q in ((52, 34), (104, 5), (30, 52), (140, 70), (90, 104), (12, 100)): im.putpixel(q, (255, 255, 255, 255))
    return im


def tiles():
    im = Image.new('RGBA', (64, 32)); d = ImageDraw.Draw(im); r = random.Random(4)
    def noise(x, y, base, more, n):
        d.rectangle([x, y, x + 15, y + 15], fill=base)
        for _ in range(n): im.putpixel((x + r.randrange(16), y + r.randrange(16)), tuple(int(more[i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    noise(0, 0, '#3ca03c', '#64c850', 34); noise(16, 0, '#2864c8', '#2864c8', 1); noise(32, 0, '#e6c878', '#c8a050', 26); noise(48, 0, '#8c8ca0', '#6e6e82', 20)
    for q in ((18, 4), (25, 8), (19, 12)): d.line([q, (q[0] + 4, q[1])], fill='#78b4ff')
    noise(0, 16, '#783c1e', '#783c1e', 1)
    for y in range(4):
        d.line([(0, 19 + 4 * y), (15, 19 + 4 * y)], fill='#46200e')
        for x in range(-4 * (y % 2), 16, 8):
            if x + 7 >= 0: d.line([(x + 7, 16 + 4 * y), (x + 7, 18 + 4 * y)], fill='#46200e')
    noise(16, 16, '#a0642d', '#8c5020', 10); [d.line([(16, y), (31, y)], fill='#6e3c14') for y in (20, 25, 30)]
    noise(32, 16, '#c83214', '#ffb428', 44); noise(48, 16, '#c8f0ff', '#ffffff', 40); d.line([(50, 28), (58, 20)], fill='#ffffff'); return im


def before(d):  # (extracted once before, so that the window shows this folder and not DRAW's own)
    f = d.home + '/game'; os.makedirs(f, exist_ok=True); d.picture(tiles(), 'first'); d.menu('file', 'EXTRACT IMAGES'); d.wait(1.5); d.click(d.win('DIR', .9)); d.key('ctrl+a'); d.type(f, 10); d.key('Tab'); d.wait(.4); d.click(d.win('OK')); d.wait(1.5); d.click(d.win('CANCEL')); d.wait(.6)
    d.picture(monsters(), 'monsters'); d.move((1500, 1350))


def film(d):
    w = d.win; p = d.px; out = d.home + '/game/sprites'; os.makedirs(d.home + '/game', exist_ok=True)
    d.say('Twelve sprites on one picture. Cut them out one by one? No.', box=TOP, tail=False); d.wait(1)
    d.say('FILE > ==EXTRACT IMAGES==. It finds one file: the green counts as a drawing, too.', at=(1200, 975), box=IN); d.menu('file', 'EXTRACT IMAGES'); d.wait(2.5)
    d.say('So close it, and tell DRAW the green. The Picker, `I`: a *right* click takes it as the background color.', at=p(150, 100), box=TOP); d.click(w('CANCEL')); d.wait(.6); d.key('i'); d.wait(.4); d.right_click(p(150, 100)); d.wait(1)
    d.say('Again, and now BEHIND: ==BG COLOR==. A box around every sprite!', at=(1680, 280), box=IN); d.menu('file', 'EXTRACT IMAGES'); d.wait(1.5); d.click(w('BG_B')); d.wait(2)
    d.say('But 18, not 12. The stray *dots* have boxes as well. ==AT LEAST== 3 x 3 pixels: they turn gray, and stay out.', at=w('MINW'), box=IN)
    for n in ('MINW', 'MINH'): d.click(w(n)); d.key('ctrl+a'); d.type('3', 100)
    d.key('Tab'); d.wait(1.8)
    d.say('A name for them, and the number comes by itself.', at=w('BASE'), box=IN); d.click(w('BASE')); d.key('ctrl+a'); d.type('sprite-', 100); d.wait(.4); d.click(w('DIMS')); d.wait(1.4)
    d.say('A folder ...', at=w('DIR'), box=IN); d.click(w('DIR', .9)); d.key('ctrl+a'); d.type(out, 40); d.wait(.8)
    d.say('... and ==EXTRACT==.', at=w('OK'), box=IN); d.wait(.3); d.click(w('OK')); d.wait(2.2); d.hush(); d.click(w('CANCEL')); d.wait(.6)
    d.key('ctrl+o'); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(out, 10); d.wait(.6); d.key('Return'); d.wait(.8); d.click(d.flw('VIEW_2')); d.wait(1)
    d.say('Twelve files. You want them *without* the green? Take it away with the Magic Wand first, then BEHIND stays TRANSPARENT.', box=(660, 60), tail=False); d.wait(3); d.key('Escape'); d.wait(.6); d.hush()
    with d.cut(): d.picture(tiles(), 'tiles'); d.key('b'); d.move((1500, 1350)); d.wait(.6)
    d.say('Tiles stand in rows, close together. For them there is the *grid*: `\'` shows it, and `.` makes the cells larger, up to 16 x 16.', box=TOP, tail=False); d.wait(.6); d.key("'"); d.wait(.6); d.key('.', 6, .25); d.wait(1.6)
    d.say('LAYER > ==EXTRACT TO LAYERS FROM GRID==: every cell is a layer now.', at=d.layer(''), box=TOP); d.menu('layer', 'EXTRACT TO LAYERS'); d.wait(2)
    d.say('Hide the whole one, and each tile goes where *you* want it. (FILE > EXTRACT FROM GRID makes files of them.)', at=d.layer('Layer 1-7'), box=TOP); d.click(d.answer(0)); d.wait(.6); d.click(d.layer('Layer 1', 'eye', 2)); d.wait(.5); d.key("'"); d.key('v'); d.click(d.layer('Layer 1-7')); d.wait(.3); d.stroke([p(40, 24), p(40, 8)], 1); d.wait(.4)
    d.click(d.layer('Layer 1-3')); d.wait(.3); d.stroke([p(40, 8), p(40, 24)], 1); d.wait(2.5)
