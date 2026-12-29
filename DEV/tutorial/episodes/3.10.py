"""EP3.10: a game logo: OUTLINE / STROKE, BEVEL, LONG SHADOW, GRADIENT MAP on gray metal, its reflection with WAVE, STAINED GLASS behind."""
import random
from PIL import Image, ImageDraw, ImageFont
TITLE = '3.10 - Shadow, glow and other effects'
WHITE, BLACK, NAVY, GOLD, BROWN = 31, 0, 1, 21, 19
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Gold out of gray', 'Outline and bevel', 'A long shadow', 'A reflection in water', 'A window of glass']
NEXT = ['Live effects, shadow and glow', 'The effect window']
COLORS = dict(A='#fff0a0', B='#ffc030', C='#c07010', D='#603000', N='#101040', M='#203070', P='#6a5020')
ART = """
NNNNNNNNNNNNNNNN
NNDDDDDDDDDDDDNN
NDAAAAAAAAAAAADN
NDBBBBBBBBBBBBDN
NDBDDDDBBDDDDBDN
NDBDNNDBBDNNDBDN
NNDDNNDBBDNNDDNN
NNNNNNDBBDNNNNNN
NNNNNNDCCDNNNNNN
NNNNNDDCCDDNNNNN
NNNNNDCCCCDNNNNN
NNNNNDDDDDDNNNNN
MMMMMMMMMMMMMMMM
MMMMMPPPPPPMMMMM
MMMMMMPPPPMMMMMM
MMMMMMMPPMMMMMMM""".split()


def word():
    s = Image.new('L', (60, 14)); g = ImageDraw.Draw(s); g.text((0, 1), 'DRAGON', 255, ImageFont.load_default_imagefont() if hasattr(ImageFont, 'load_default_imagefont') else ImageFont.load_default())
    s = s.crop(s.getbbox()); s = s.resize((s.width * 4, s.height * 4), 0); im = Image.new('RGBA', (192, 128)); r = random.Random(3); ox, oy = (192 - s.width) // 2, 20
    for y in range(s.height):
        v = 90 + int(150 * abs(((y + 6) % 24) / 12 - 1)); q = r.randrange(-12, 12)
        for x in range(s.width):
            if s.getpixel((x, y)) > 100: c = max(20, min(255, v + q + r.randrange(-10, 10))); im.putpixel((ox + x, oy + y), (c, c, c, 255))
    return im


def before(d):
    back = Image.new('RGBA', (192, 128)); g = ImageDraw.Draw(back)
    for y in range(128): g.line((0, y, 191, y), fill=(16 + y // 6, 16 + y // 4, 60 + y // 2))
    d.layers(('BACK', back), ('LOGO', word())); d.fit(); d.right_click(d.chip(BROWN)); d.click(d.chip(31)); d.click(d.layer('LOGO')); d.wait(.4)


def film(d):
    p = d.px; w = d.win; fx = lambda m, n: (d.menu('effects', m, n), d.wait(1.8)); ok = lambda: (d.click(w('OK')), d.wait(1.6))
    d.move(p(96, 120))
    d.say('Gray letters on a layer of their own. A few effects, one after the other, and this is a logo.', box=TOP, tail=False); d.wait(2.2)
    d.say('First [gold]{gold}. ADJUST > GRADIENT MAP: dark gray becomes the *right* color, light gray the *left* one.', box=TOP, tail=False); fx('ADJUST', 'GRADIENT MAP'); d.wait(1.4); ok()
    d.say('LAYER FX > BEVEL: light on one side, shade on the other. Now it is thick.', box=TOP, tail=False); fx('LAYER FX', 'BEVEL'); d.number('N_HEIGHT', 2); d.wait(1); ok()
    d.say('STYLIZE > OUTLINE / STROKE, 2 pixels, in black.', box=TOP, tail=False); d.click(d.chip(BLACK)); fx('STYLIZE', 'OUTLINE'); d.wait(1); ok()
    print(d.state('LPGEO'))
