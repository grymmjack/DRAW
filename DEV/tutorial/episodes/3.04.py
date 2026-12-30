"""EP3.04: the SWATCHES panel: a set chosen, its layout, a set made from a picture, colors in and out, a ramp, onto the strip."""
from PIL import Image, ImageDraw
TITLE = '3.04 - Swatches'
WHITE, BLACK = 31, 0
TOP = (380, 84)
LOW = (380, 1000)
SIDE = (1880, 760)
LEARN = ['A second set of colors', 'Lay it out your way', 'A set from a picture', 'Ramps inside a set', 'Bring them to the strip']
NEXT = ['Colors in 3D', 'Palette Ops']
COLORS = dict(A='#1c3a1c', B='#2f6b2f', C='#4fa64f', D='#9ad66a', T='#5a3416', U='#8a5a2a', V='#c08a4a', S='#6aa8e0', K='#22222a')
ART = """
KKKKKKKKKKKKKKKK
KAAAKBBBKCCCKDDK
KAAAKBBBKCCCKDDK
KAAAKBBBKCCCKDDK
KKKKKKKKKKKKKKKK
KTTTKUUUKVVVKSSK
KTTTKUUUKVVVKSSK
KTTTKUUUKVVVKSSK
KKKKKKKKKKKKKKKK
KBBBKDDDKAAAKUUK
KBBBKDDDKAAAKUUK
KBBBKDDDKAAAKUUK
KKKKKKKKKKKKKKKK
KVVVKSSSKTTTKCCK
KVVVKSSSKTTTKCCK
KKKKKKKKKKKKKKKK""".split()


def tree():
    im = Image.new('RGBA', (128, 128), '#6aa8e0'); g = ImageDraw.Draw(im)
    g.rectangle((0, 104, 127, 127), fill='#2f6b2f'); g.rectangle((57, 66, 70, 110), fill='#8a5a2a'); g.rectangle((66, 66, 70, 110), fill='#5a3416'); g.rectangle((57, 66, 59, 110), fill='#c08a4a')
    for x, y, r, c in ((64, 46, 34, '#1c3a1c'), (60, 42, 30, '#2f6b2f'), (55, 37, 21, '#4fa64f'), (50, 31, 11, '#9ad66a')): g.ellipse((x - r, y - r, x + r, y + r), fill=c)
    return im


def before(d):
    d.picture(tree(), 'tree')


def film(d):
    p = d.px; w = d.swatches
    d.move(p(110, 118))
    d.say('The strip holds *one* palette. Sometimes you want a second one beside it.', box=TOP, tail=False); d.wait(2)
    d.say('VIEW > PANELS > SWATCHES.', box=TOP, tail=False); d.menu('view', 'PANELS', 'SWATCHES'); d.wait(1.6)
    d.say('Left click: the color you paint with. Right click: the one behind it.', at=w('grid'), box=TOP); d.click(w(12)); d.wait(.8); d.right_click(w(4)); d.wait(1.2)
    d.say('A click on the name: sets that come with DRAW, all the palettes, and yours.', at=w('set'), box=TOP); d.click(w('set')); d.wait(2.4); d.wheel(False, 6, .25); d.wait(1); d.key('Escape'); d.wait(.6)
    d.say('The cog: how many in a row, how big.', at=w('gear'), box=TOP); d.click(w('gear')); d.wait(1); d.click(w('COLUMNS=8')); d.wait(1); d.click(w('CELL=16')); d.wait(1); d.key('Escape'); d.wait(.8)
    d.say('Now a set of our own, out of this picture. The menu: NEW SET FROM IMAGE.', at=w('menu'), box=TOP); d.click(w('menu')); d.wait(1); d.click(w('NEW SET FROM IMAGE')); d.wait(2)
    d.say('Eight colors, and it has the picture\'s name.', at=w('set'), box=TOP); d.wait(1.8)
    d.say('One is missing. Take it anywhere, put the pointer on the panel, and press `Insert`.', at=w('grid'), box=TOP); d.click(d.chip(22)); d.wait(.6); d.move(w('grid')); d.wait(.4); d.key('Insert'); d.wait(1.6)
    d.say('A click picks one, `Shift`+click all up to there.', at=w(2), box=TOP); d.click(w(2)); d.wait(.4); d.hold('Shift_L'); d.click(w(5)); d.let_go('Shift_L'); d.wait(1.4)
    d.say('Menu > RAMP: from the first to the last in even steps.', at=w('menu'), box=TOP); d.click(w('menu')); d.wait(1); d.click(w('RAMP')); d.wait(1.8)
    d.say('Drag them onto the strip: now the *palette* has them too.', at=d.chip(6), box=(380, 1000)); d.stroke([w(3), d.chip(6)], 1.6); d.wait(1.8)
    d.say('The menu > SAVE AS: `.gpl`, `.ase`, `.aco`, `.hex` or a small `.png`, for any other program.', at=w('menu'), box=TOP); d.click(w('menu')); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('One strip for the picture, and drawers full of colors beside it.', box=TOP, tail=False); d.move(p(110, 118)); d.wait(3)
