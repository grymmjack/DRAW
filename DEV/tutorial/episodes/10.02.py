"""EP10.02: an inventory of six layers, EXPORT LAYERS: VISIBLE, TRIM, names by a template, 100 and 200 %, a preset, the folder."""
import os
from PIL import Image, ImageDraw
TITLE = '10.02 - Every layer its own file'
TOP = (660, 84)
LIST = (1680, 760)
LEARN = ['A file for each layer', 'Cut to the drawing', 'Names by a template', 'Two sizes at once', 'Keep it as a preset']
NEXT = ['Many sprites on one sheet', 'EXPORT, one window for all', 'Layer groups']
COLORS = dict(N='#1c1c30', K='#000000', W='#f0f0ff', L='#b4b4d2', Y='#ffc832', B='#a0642d', D='#6e1428', R='#dc323c', P='#3cbe5a', M='#c8ffaa', G='#e6a01e', S='#3c3c5a')
SPRITES = dict(sword="""
..............WW
.............WLW
............WLW.
...........WLW..
..........WLW...
.........WLW....
........WLW.....
..Y....WLW......
..YY..WLW.......
...YYWLW........
....YYW.........
...BYYY.........
..BB.YYY........
.BB....Y........
YB..............
YY..............""", shield="""
................
.DDDDDDDDDDDDDD.
.DRRRRRWWRRRRRD.
.DRRRRRWWRRRRRD.
.DRRRRRWWRRRRRD.
.DRRRRRWWRRRRRD.
.DWWWWWWWWWWWWD.
.DWWWWWWWWWWWWD.
.DRRRRRWWRRRRRD.
.DRRRRRWWRRRRRD.
..DRRRRWWRRRRD..
..DRRRRWWRRRRD..
...DRRRWWRRRD...
....DRRWWRRD....
.....DDWWDD.....
.......DD.......""", potion="""
................
......BBBB......
......BBBB......
.....WWWWWW.....
......WLLW......
......WLLW......
.....WLLLLW.....
....WPPPPPPW....
...WPPMPPPPPW...
..WPPPPPPPMPPW..
..WPMPPPPPPPPW..
..WPPPPPMPPPPW..
..WPPPPPPPPPPW..
...WPPPPPPPPW...
....WWWWWWWW....
................""", key="""
................
..YYYY..........
.YYGGYY.........
YYG..GYY........
YG....GY........
YG....GYYYYYYYYY
YYG..GYYGGGYYGYG
.YYGGYYG...YY.YY
..YYYYG....GG.GG
...GGG..........""", coin="""
................
.....GGGGGG.....
...GGYYYYYYGG...
..GYYYWWWWYYYG..
..GYYWYYYYGYYG..
.GYYWYYYYYYGYYG.
.GYYWYYYYYYGYYG.
.GYYWYYYYYYGYYG.
.GYYWYYYYYYGYYG.
.GYYWYYYYYYGYYG.
..GYYWYYYYGYYG..
..GYYYGGGGYYYG..
...GGYYYYYYGG...
.....GGGGGG.....""")
ART = [l.replace('.', 'N').ljust(16, 'N') for l in SPRITES['potion'].split()]
PLACE = dict(sword=(4, 9), shield=(24, 9), potion=(44, 9), key=(4, 39), coin=(24, 39))


def sprite(name):
    im = Image.new('RGBA', (16, 16)); [im.putpixel((x, y), tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,)) for y, l in enumerate(SPRITES[name].split()) for x, c in enumerate(l) if c != '.']; return im


def board():
    im = Image.new('RGBA', (64, 64), '#28283c'); d = ImageDraw.Draw(im)
    for y in (7, 37):
        for x in (2, 22, 42): d.rectangle([x, y, x + 19, y + 19], fill='#3c3c5a', outline='#14141e')
    return im


def before(d):
    ims = [('background', board())]
    for n, at in PLACE.items(): im = Image.new('RGBA', (64, 64)); im.paste(sprite(n), at); ims.append((n, im))
    d.layers(*ims); f = d.home + '/game'; os.makedirs(f, exist_ok=True); d.key('ctrl+shift+s'); d.save_as(f + '/items.draw', 10); d.wait(1.2)
    if d._up('.box', 'BOX 1'): d.click(d.answer(1)); d.wait(1)
    d.move((1500, 1350))


def film(d):
    w = d.win; out = d.home + '/game/sprites'
    d.say('An inventory. Each thing is on a layer of its own, and each layer has a *name*.', at=d.layer('sword'), box=TOP); d.wait(1)
    d.say('The game wants five small pictures, not the board. So hide that.', at=d.layer('background', 'eye'), box=TOP); d.click(d.layer('background', 'eye')); d.wait(1.2)
    d.say('FILE > EXPORT PART > ==EXPORT LAYERS==. The choices are on the left, and on the right *every file* that it will write.', box=LIST, tail=False); d.menu('file', 'EXPORT PART', 'EXPORT LAYERS'); d.wait(2)
    d.say('==VISIBLE==: the board is not among them any more.', at=w('WHICH_VISIBLE'), box=LIST); d.click(w('WHICH_VISIBLE')); d.wait(1.6)
    d.say('==TRIM TO CONTENT== is on. Each file is only as big as its drawing: the size is beside the name.', at=w('TRIM'), box=LIST); d.move(w('TRIM')); d.wait(1.6)
    d.say('==CUSTOM== names. The words between the @ are filled in for each file: the picture, the layer. A click on one of the others would add it.', at=w('NAMING_CUSTOM'), box=LIST); d.click(w('NAMING_CUSTOM')); d.wait(1.4); x, y = w('V1'); d.move((x, y)); d.wait(.4); d.glide([(x, y), (x + 640, y)], 1.6); d.wait(1)
    d.say('==200%== as well: two sets of files, one of them twice as big. Every pixel stays sharp.', at=w('MAG_200'), box=LIST); d.click(w('MAG_200')); d.wait(1.8)
    d.say('Next week you will want this again. ==SAVE==, a name, and it is in this list.', at=w('SAVE'), box=LIST); d.click(w('SAVE')); d.wait(1); d.key('ctrl+a'); d.type('GAME ITEMS', 110); d.wait(.5); d.key('Return'); d.wait(1.4)
    d.say('The folder. It is made, if it is not there.', at=w('DEST'), box=LIST); d.click(w('DEST', .9)); d.key('End'); d.type('/sprites', 110); d.wait(1)
    d.say('==EXPORT==.', at=w('EXPORT'), box=LIST); d.wait(.4); d.click(w('EXPORT')); d.wait(2); d.hush()
    d.key('ctrl+o'); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(out, 10); d.wait(.6); d.key('Return'); d.wait(.8); d.click(d.flw('VIEW_2')); d.wait(1)
    d.say('Ten files, each with its name, each cut to its drawing. Ready for the game.', box=(660, 60), tail=False); d.wait(1); d.click(d.file('items-potion-200.png')); d.wait(3); d.key('Escape'); d.wait(.6)
