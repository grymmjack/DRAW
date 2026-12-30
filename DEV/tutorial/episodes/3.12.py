"""EP3.12: keys on live effects: a lamp's OUTER GLOW grows over 16 frames, a ghost dissolves, the rows on the X-sheet."""
from PIL import Image, ImageDraw
TITLE = '3.12 - An effect that grows'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 420)
LOW = (900, 1262)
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


def lane(d, what, n):
    """The X-sheet: ('OPEN', n) = the arrow of layer row n (0 ...)."""
    at = [list(map(int, l.split()[1:])) for l in open(d.dump, encoding='latin-1') if l.startswith('ANIMXSLO ')][n]
    return (at[2] + 4) * 3, (at[3] + 7) * 3


def film(d):
    p = d.px; q = d.props
    with d.cut():
        d.menu('file', 'NEW ANIMATION'); d.wait(1); d.key('ctrl+a'); d.type('96x64 16 @12', 40); d.key('Return'); d.wait(1.5)
        d.clipboard(Image.new('RGBA', (384, 256), '#1c1c30')); d.key('ctrl+shift+v'); d.wait(1.5); d.key('Return'); d.wait(.6); d.rename('', 'NIGHT'); d.key('i'); d.click(p(50, 60)); d.key('f'); d.click(p(50, 0)); d.wait(.6); d.key('b')
        for n, im in (('LAMP', lamp()), ('GHOST', ghost())):
            d.clipboard(im); d.key('ctrl+shift+v'); d.wait(1.5); d.key('Return'); d.wait(.6); d.rename('', n); d.menu('anim', 'SET UP', 'LAYER SAME'); d.wait(.8)
    d.move(p(48, 62))
    d.say('Sixteen frames, and a lamp and a ghost that are the *same* on each of them. Nothing moves yet.', box=TOP, tail=False); d.wait(2.2)
    d.say('The lamp, and EFFECTS > LIVE EFFECTS: OUTER GLOW.', at=d.layer('LAMP'), box=ROW); d.click(d.layer('LAMP')); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1.2); d.effect('OUTER GLOW'); d.wait(1.4)
    d.say('Its COLOR: gold.', at=q('I_COLOR'), box=TOP); d.double_click(q('I_COLOR', .6)); d.key('ctrl+a'); d.type('#ffc040'); d.key('Return'); d.wait(1.2)
    d.say('POWER down to nothing: the lamp is off.', at=q('I_POWER'), box=TOP); d.stroke([q('I_POWER', .5), q('I_POWER', .02)], 1.2); d.wait(1.2)
    d.say('The *diamond* beside it: a [key]{gold}. On frame 1, POWER is this.', at=d.diamond('I_POWER'), box=TOP); d.click(d.diamond('I_POWER')); d.wait(1.8)
    d.say('`Num 9`: the last frame. Pull POWER up, and it makes a second key by itself.', at=q('I_POWER'), box=TOP); d.key('KP_9'); d.wait(1); d.stroke([q('I_POWER', .05), q('I_POWER', .97)], 1.6); d.wait(1.6)
    d.say('`Num Enter` plays it. DRAW filled in the *fourteen* frames between.', box=TOP, tail=False); d.key('KP_Enter'); d.wait(5.5); d.key('KP_Enter'); d.wait(.6); d.key('KP_1'); d.wait(.8)
    d.say('The ghost: DISSOLVE. DONE is how much of him is gone.', at=d.layer('GHOST'), box=ROW); d.click(d.layer('GHOST')); d.menu('effects', 'LIVE EFFECTS...'); d.wait(1.2); d.effect('DISSOLVE'); d.wait(1.4)
    d.say('0 here, with a key ...', at=q('I_DONE'), box=TOP); d.stroke([q('I_DONE', .5), q('I_DONE', .0)], 1); d.wait(.5); d.click(d.diamond('I_DONE')); d.wait(1)
    d.say('... and 100 at the end.', at=q('I_DONE'), box=TOP); d.key('KP_9'); d.wait(.8); d.stroke([q('I_DONE', .02), q('I_DONE', .99)], 1.4); d.wait(1)
    d.say('The light comes on, and he is off.', box=TOP, tail=False); d.key('KP_Enter'); d.wait(5.5); d.key('KP_Enter'); d.wait(.6); d.key('KP_1'); d.wait(.6)
    d.key('KP_8'); d.wait(1.2); d.say('`Num 8`, the *X-sheet*: a row for every layer. The arrow of LAMP opens its keys.', at=lane(d, 'OPEN', 1), box=LOW); d.click(lane(d, 'OPEN', 1)); d.wait(1.5)
    d.say('POWER, from its first key to its last. Drag the last one to frame *6*.', at=(655 * 3 + 36, 82 * 3), box=LOW); d.stroke([(655 * 3 + 36, 82 * 3), (405 * 3 + 36, 82 * 3)], 1.8); d.wait(1.6)
    d.say('Now the light is on *before* he goes. The timing is the story.', box=LOW, tail=False); d.key('KP_Enter'); d.wait(5.5); d.key('KP_Enter'); d.wait(.6); d.key('KP_1'); d.wait(.6)
    d.say('Two keys an effect, and *none* of the frames drawn by hand.', box=LOW, tail=False); d.key('KP_8'); d.move(p(48, 62)); d.wait(3)
