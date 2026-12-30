"""EP2.16: DODGE / BURN on a flat ball (KEEPS GOING, PALETTE ONLY), BLUR, SHARPEN and PIXELATE on a photo (CC0, Jazze7)."""
from PIL import Image, ImageDraw
TITLE = '2.16 - Light, shade and blur'
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Brush in light and shade', 'How strong, how often', 'Stay in the palette', 'Sharp here, soft there', 'Hide what is private']
NEXT = ['Trace a photo', 'Repair a photo']
COLORS = dict(R='#ff5555', D='#aa0000', M='#550000', W='#ffffff', G='#00aa00')
ART = """
................
........GG......
.......GG.......
....RRRRRRRR....
...RRRRRRRRRR...
..RRWWRRRRRRRR..
..RRWWRRRRRRRD..
..RRRRRRRRRRRD..
..RRRRRRRRRRDD..
..RRRRRRRRRRDD..
..RRRRRRRRRDDM..
...RRRRRRDDDM...
....RRDDDDMM....
.....DDDMMM.....
................
................""".split()


def apples():
    im = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(im)
    for x in (4, 68): g.ellipse((x, 36, x + 55, 95), fill='#c20000'); g.line((x + 28, 38, x + 32, 24), fill='#603010', width=3); g.chord((x + 32, 20, x + 50, 34), 0, 360, fill='#30a030')
    return im


def before(d):
    d.picture(apples(), 'apples'); d.menu('tools', 'RETOUCH', 'DODGE'); d.wait(.4)


def film(d):
    from film import ROOT
    p = d.px; b = d.bar; S = lambda pts, secs, **k: d.stroke([p(*q) for q in pts], secs, **k)
    d.move(p(64, 110))
    d.say('Two apples, as flat as paper. Light and shade make them round.', box=SIDE, tail=False); d.wait(1.8)
    d.say('DODGE makes *lighter*. KEEPS GOING: the longer you rub, the more.', box=TOP, tail=False); d.click(b('U1')); d.wait(.4); S([(16, 52), (28, 46), (18, 60), (26, 54), (20, 50), (26, 48)], 2.4); d.wait(.8)
    d.say('The __right__ button makes *darker*: the side away from the light.', box=SIDE, tail=False); S([(54, 60), (52, 78), (38, 90), (22, 91), (40, 88), (53, 76), (55, 64)], 3, button=3); d.wait(1.2)
    d.say('Soft, but full of new colors. For pixel art: PALETTE ONLY, ONCE A STROKE, and strong.', at=b('C1'), box=TOP); d.click(b('C1')); d.wait(.6); d.click(b('U0')); d.wait(.4); d.click(b('ST', .62)); d.wait(.8)
    d.say('The same two strokes: clean bands, and nothing that is not in your palette.', box=SIDE, tail=False); S([(80, 52), (92, 46), (82, 60), (90, 54), (84, 50), (90, 48)], 2.4); S([(118, 60), (116, 78), (102, 90), (86, 91), (104, 88), (117, 76), (119, 64)], 3, button=3); d.move(p(64, 114)); d.wait(1.6)
    with d.cut():
        d.hush(); d.click(b('C0')); d.click(b('U0')); d.picture(Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/FOOD-VEGETABLES.jpg').convert('RGBA').resize((320, 180), Image.LANCZOS), 'market'); d.menu('tools', 'RETOUCH', 'BLUR'); d.wait(.4); d.click(b('RA', .3)); d.click(b('ST', .98)); d.move(p(160, 150))
    d.say('In a photo: BLUR takes the eye off what is not important. The wall, the street.', box=TOP, tail=False); d.wait(.6)
    for y in (12, 34, 46): S([(8, y), (112 - y, y)], 1.1)
    S([(8, 128), (40, 150), (10, 168), (60, 172), (150, 172)], 1.8); d.wait(1)
    d.say('SHARPEN brings it back to where you want it.', box=TOP, tail=False); d.menu('tools', 'RETOUCH', 'SHARPEN'); d.wait(.4); S([(180, 92), (186, 120), (214, 132), (222, 108), (246, 90)], 2.4); d.wait(1.4)
    d.say('And PIXELATE hides a face, a name, a number.', box=TOP, tail=False); d.menu('tools', 'RETOUCH', 'PIXELATE'); d.wait(.4); S([(250, 28), (286, 30), (252, 36)], 1.4); d.wait(1.6)
    d.say('`[` and `]` for the size, `Alt`+wheel for the soft edge, `Esc` during a stroke if it goes wrong.', box=SIDE, tail=False); d.move(p(130, 60), 1); d.key(']', 4, .2); d.key('[', 4, .2); d.wait(1.4)
    d.say('Small brushes for light, shade and focus. That is retouching.', box=SIDE, tail=False); d.move(p(300, 160)); d.wait(3)
