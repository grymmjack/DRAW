"""EP3.12: keys on live effects: a lamp's OUTER GLOW grows over 16 frames, a ghost dissolves, the rows on the X-sheet."""
from PIL import Image, ImageDraw
TITLE = '3.12 - An effect that grows'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 420)
LEARN = ['A key on a value', 'DRAW fills in the rest', 'Make a ghost vanish', 'The keys on the X-sheet']
NEXT = ['Turn a photo into pixel art', 'Live effects, shadow and glow']
COLORS = dict(N='#101028', K='#383848', Y='#ffe080', G='#a07020', W='#c8d8ff', E='#202040')
ART = """
NNNNNNNNNNNNNNNN
NGGGGGNNNNWWWNNN
GYYYYYGNNWWWWWNN
GYYYYYGNNWEWEWNN
GYYYYYGNNWWWWWNN
NGYYYGNNNWWEWWNN
NNKKKNNNNWWWWWNN
NNKKKNNNNWWWWWNN
NNNKNNNNNWNWNWNN
NNNKNNNNNNNNNNNN
NNNKNNNNNNNNNNNN
NNNKNNNNNNNNNNNN
NNNKNNNNNNNNNNNN
NNNKNNNNNNNNNNNN
NNKKKNNNNNNNNNNN
KKKKKKKKKKKKKKKK""".split()


def lamp():
    im = Image.new('RGBA', (384, 256)); g = ImageDraw.Draw(im)  # (4 x 4 frames of 96 x 64: only the first is drawn)
    g.rectangle((22, 30, 24, 57), fill='#585868'); g.rectangle((15, 56, 31, 58), fill='#585868'); g.polygon(((16, 26), (12, 12), (34, 12), (30, 26)), fill='#ffe080'); g.rectangle((18, 27, 28, 29), fill='#787888'); return im


def ghost():
    im = Image.new('RGBA', (384, 256)); g = ImageDraw.Draw(im)
    g.ellipse((58, 14, 82, 38), fill='#c8d8ff'); g.rectangle((58, 26, 82, 50), fill='#c8d8ff')
    for x in (58, 66, 74): g.polygon(((x, 50), (x + 8, 50), (x + 4, 56)), fill='#c8d8ff')
    for x in (64, 73): g.rectangle((x, 22, x + 3, 27), fill='#202040')
    g.ellipse((67, 31, 72, 37), fill='#202040'); return im


def film(d):
    p = d.px; q = d.props
    with d.cut():
        d.menu('file', 'NEW ANIMATION'); d.wait(1); d.key('ctrl+a'); d.type('96x64 16 @12', 40); d.key('Return'); d.wait(1.5)
        d.clipboard(Image.new('RGBA', (384, 256), '#1c1c30')); d.key('ctrl+shift+v'); d.wait(1.5); d.key('Return'); d.wait(.6); d.rename('', 'NIGHT')
        for n, im in (('LAMP', lamp()), ('GHOST', ghost())):
            d.clipboard(im); d.key('ctrl+shift+v'); d.wait(1.5); d.key('Return'); d.wait(.6); d.rename('', n); d.menu('anim', 'SET UP', 'LAYER SAME'); d.wait(.8)
    d.move(p(48, 62))
    d.say('Sixteen frames, and a lamp and a ghost that are the *same* on each of them. Nothing moves yet.', box=TOP, tail=False); d.wait(2.2)
    d.say('The lamp, and EFFECTS > LIVE EFFECTS: OUTER GLOW.', at=d.layer('LAMP'), box=ROW); d.click(d.layer('LAMP')); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1.2); d.effect('OUTER GLOW'); d.wait(1.4)
    d.say('probe', box=TOP, tail=False)
    for l in open(d.dump, encoding='latin-1'):
        if l.startswith(('LPPB', 'LPPV', 'LPPK', 'LFXE', 'LAYERN')): print(l.strip()[:120])
