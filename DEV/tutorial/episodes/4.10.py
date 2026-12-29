"""EP4.10: the Transparency tool: a reflection fades, stops, RADIAL light, remove and apply."""
from PIL import Image, ImageDraw
TITLE = '4.10 - Fade things out'
YELLOW, WHITE = 30, 31
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Fade along a line', 'Make it longer', 'Change it later', 'A round light', 'Make it final']
NEXT = ['Live effects, shadow and glow', 'Crop and resize']
COLORS = dict(N='#202848', T='#c0a080', D='#806050', W='#283868', L='#605868', Y='#ffe080')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNTNNNNNNNNN
NNNNNTTTNNNNYYNN
NNNNNTTTNNNYYYYN
NNNNNTYTNNNYYYYN
NNNNNTTTNNNNYYNN
NNNNTTTTTNNNNNNN
NNNNTTTTTNNNNNNN
NNNDDDDDDDNNNNNN
WWWDDDDDDDWWWWWW
WWWWLLLLLWWWWWWW
WWWWLLLLLWWWWWWW
WWWWWLLLWWWWWWWW
WWWWWWLWWWWWWWWW
WWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWW""".split()


def scene():
    back = Image.new('RGBA', (128, 128), '#202848'); g = ImageDraw.Draw(back); g.rectangle((0, 70, 127, 127), fill='#283868')
    for i in range(26): g.point(((i * 37) % 128, (i * 23) % 60), fill='#a0a8d0')
    t = Image.new('RGBA', (128, 128)); g = ImageDraw.Draw(t)
    g.rectangle((38, 26, 58, 69), fill='#c0a080', outline='#604838'); g.polygon(((34, 26), (48, 8), (62, 26)), fill='#a04040', outline='#402020'); g.rectangle((30, 60, 68, 69), fill='#806050', outline='#604838')
    for y in (32, 46): g.rectangle((45, y, 51, y + 7), fill='#ffe080', outline='#604838')
    m = t.crop((0, 10, 128, 70)).transpose(Image.FLIP_TOP_BOTTOM); r = Image.new('RGBA', (128, 128)); r.paste(m, (0, 70))
    l = Image.new('RGBA', (128, 128)); ImageDraw.Draw(l).ellipse((78, 6, 122, 50), fill='#ffe080')
    return [('NIGHT', back), ('TOWER', t), ('REFLECTION', r), ('MOON', l)]


def before(d):
    d.layers(*scene()); d.fit()


def film(d):
    p = d.px; b = d.bar
    d.move(p(112, 118))
    d.say('The tower in the water is a flipped copy, and it looks like one. It has to *fade out*.', box=TOP, tail=False); d.click(d.layer('REFLECTION')); d.wait(2)
    d.say('`Alt+T`, the [Transparency]{gold} tool. Drag from the shore down.', box=SIDE, tail=False); d.key('alt+t'); d.wait(.5); d.stroke([p(48, 71), p(48, 104)], 1.6); d.wait(1.6)
    d.say('Drag the end of the line: a longer fade.', at=p(48, 104), box=SIDE); d.stroke([p(48, 104), p(48, 122)], 1.2); d.wait(1.4)
    d.say('The start is too strong for water. The *wheel* over a mark: 5 % a notch.', at=p(48, 71), box=SIDE); d.move(p(48, 71)); d.wheel(False, 8, .2); d.wait(1.6)
    d.say('The moon is a flat disk. RADIAL, and drag from its middle outward.', at=d.layer('MOON'), box=ROW); d.click(d.layer('MOON')); d.wait(.6)
    d.click(b(226)); d.wait(.6)
    d.stroke([p(100, 28), p(121, 28)], 1.4); d.wait(1.6)
    d.say('All pixels are still there, even in the saved file. LAYER > TRANSPARENCY GRADIENT removes the fade, or applies it for good.', box=TOP, tail=False); d.wait(3)
    d.say('No eraser, no soft brush: one drag, and it stays open.', box=TOP, tail=False); d.key('b'); d.move(p(112, 118)); d.wait(3)
