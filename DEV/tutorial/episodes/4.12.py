"""EP4.12: FILE > IMPORT IMAGE into a drawn picture frame: a box, wheel and drag inside it, turn, flip, Enter."""
from PIL import Image, ImageDraw
TITLE = '4.12 - Place a picture'
BLACK = 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Open or import', 'Drag where it goes', 'Show only a part', 'Turn it, flip it', 'Drop files on DRAW']
NEXT = ['Trace a photo', 'Turn a photo into pixel art']
COLORS = dict(F='#a07030', D='#604018', S='#80b8e8', G='#408040', Y='#ffe060', W='#d8d0c0', H='#306030')
ART = """
WWWWWWWWWWWWWWWW
WDDDDDDDDDDDDDDW
WDFFFFFFFFFFFFDW
WDFSSSSSSSSSSFDW
WDFSSSSSSSYYSFDW
WDFSSSSSSSYYSFDW
WDFSSSHSSSSSSFDW
WDFSSHHHSSSSSFDW
WDFSHHHHHSHSSFDW
WDFHHHHHHHHHHFDW
WDFGGGGGGGGGGFDW
WDFGGGGGGGGGGFDW
WDFFFFFFFFFFFFDW
WDDDDDDDDDDDDDDW
WWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWW""".split()


def wall():
    im = Image.new('RGBA', (192, 128), '#c8b89c'); g = ImageDraw.Draw(im)
    for x in range(0, 192, 16): g.line((x, 0, x, 111), fill='#bcac90')
    g.rectangle((0, 112, 191, 127), fill='#70482c'); g.rectangle((36, 14, 155, 99), fill='#604018'); g.rectangle((39, 17, 152, 96), fill='#a07030'); g.rectangle((46, 24, 145, 89), fill='#282420'); return im


def before(d):
    import os
    from film import ROOT
    at = d.home + '/photos'; os.makedirs(at)
    Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/LANDSCAPE-BALLOON.jpg').save(at + '/balloon.png')
    d.picture(wall(), 'wall'); d.wait(.4)


def film(d):
    p = d.px
    d.move(p(176, 120))
    d.say('An empty frame, and a photo. OPEN would *replace* this picture. We want it **in** here.', box=TOP, tail=False); d.wait(2.2)
    d.say('FILE > IMPORT IMAGE.', box=TOP, tail=False); d.menu('file', 'IMPORT IMAGE'); d.file_window(); d.key('ctrl+l'); d.type(d.home + '/photos', 12); d.key('Return'); d.wait(1); d.key('Home'); d.key('Return'); d.wait(2)
    d.say('Drag a box where it should go.', box=SIDE, tail=False); d.stroke([p(46, 24), p(146, 90)], 1.6); d.wait(1.6)
    d.say('The *wheel* makes the photo in the box larger, the box stays. A drag moves what you see.', box=SIDE, tail=False); d.move(p(96, 56)); d.wheel(True, 4, .35); d.wait(.6); d.stroke([p(96, 56), p(88, 66)], 1.2); d.wait(1.4)
    d.say('`Home` flips it, `End` turns it upside down. `<` and `>` turn it.', box=SIDE, tail=False); d.key('Home'); d.wait(1.2); d.key('Home'); d.wait(1)
    d.say('`Enter`, and it hangs there, on a layer of its own. `Esc` would have left everything alone.', at=d.layer(''), box=ROW); d.key('Return'); d.wait(2.4)
    d.say('Quicker: drop a file from your file manager. On the picture it waits for `Enter`, on the Layers panel it is a new *layer*, on the menu bar a new *window*.', box=TOP, tail=False); d.wait(3.4)
    d.say('Aseprite and Photoshop files come in through OPEN, and keep their layers.', box=TOP, tail=False); d.wait(3)
