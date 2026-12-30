"""EP2.17: a reference image (Ctrl+R) behind a 64 x 64 canvas, its strength and place, colors taken from it (CC0 photo, Bonnie Moreland)."""
import math, os
from PIL import Image
TITLE = '2.17 - Trace a photo'
WHITE, BLACK, BROWN, YELLOW, TEAL = 31, 0, 19, 30, 7
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Put a photo behind your picture', 'Fade it, move it, size it', 'Draw the big shapes', 'Take colors from it', 'Hide it and compare']
NEXT = ['Pixel art analyzer', 'Lines, rectangles, ellipses']
COLORS = dict(R='#ff5555', Y='#ffff55', B='#0000aa', S='#aaaaff', K='#000000', W='#ffffff')
ART = """
SSSSSKKKKKSSSSSS
SSSKKRRYRRKKSSSS
SSKRRRRYRRRRKSSS
SKRRRRYYYRRRRKSS
SKBBBBYYYBBBBKSS
SKBBBBYYYBBBBKSS
SKRRRRYYYRRRRKSS
SSKRRRRYRRRRKSSS
SSSKRRRYRRRKSSSS
SSSSKRRYRRKSSSSS
SSSSSKRYRKSSSSSS
SSSSSSKYKSSSSSSS
SSSSSSKKKSSSSSSS
SSSSSSKKKSSSSSSS
SSSSSSSSSSSSSSSS
SSSSSSSSSSSSSSSS""".split()


def before(d):
    from film import ROOT
    at = d.home + '/photos'; os.makedirs(at)
    Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/LANDSCAPE-BALLOON.jpg').crop((208, 10, 848, 650)).save(at + '/balloon.png')
    d.new_image('64'); d.key('b')


def film(d):
    p = d.px; S = lambda pts, secs=1: d.stroke([p(*q) for q in pts], secs)
    d.move(p(40, 40))
    d.say('Tracing is how many people learn to draw. DRAW puts a photo *behind* your picture.', box=TOP, tail=False); d.wait(2)
    d.say('`Ctrl+R` asks for one.', box=TOP, tail=False); d.key('ctrl+r'); d.file_window(); d.key('ctrl+l'); d.type(d.home + '/photos', 12); d.key('Return'); d.wait(1); d.key('Home'); d.key('Return'); d.wait(2)
    d.say('`Ctrl+Shift`+wheel makes it stronger or fainter.', box=SIDE, tail=False); d.move(p(32, 32)); d.hold('Control_L'); d.hold('Shift_L'); d.wheel(True, 6, .2); d.wait(.8); d.wheel(False, 3, .25); d.let_go('Shift_L'); d.let_go('Control_L'); d.wait(1.2)
    d.say('VIEW > REPOSITION REFERENCE: drag it, the wheel for its size, `Enter`.', box=SIDE, tail=False); d.menu('view', 'REPOSITION'); d.wait(1); S([(32, 32), (36, 28), (32, 32)], 1.6); d.wait(.8); d.key('Return'); d.wait(1)
    def color(x, y): d.key('i'); d.wait(.2); d.hold('r'); d.click(p(x, y)); d.let_go('r'); d.wait(.3); d.key('b')
    def area(*pts):
        d.key('shift+p'); d.wait(.2)
        for q in pts: d.click(p(*q)); d.wait(.12)
        d.key('Return'); d.wait(.4)
    d.say('Colors from the photo: `I`, hold `R`, click.', box=SIDE, tail=False); color(8, 40); d.wait(1)
    d.say('Now the *big* shapes, with a filled polygon. The trees are one shape, not a thousand leaves.', box=SIDE, tail=False); area((0, 34), (5, 30), (12, 33), (19, 38), (30, 42), (42, 40), (50, 37), (58, 34), (63, 35), (63, 47), (0, 47)); d.wait(1)
    d.say('The balloon on a layer of its own.', box=SIDE, tail=False); d.key('ctrl+shift+n'); d.wait(.5); color(30, 27); area((26, 17), (34, 17), (40, 21), (42, 27), (40, 33), (35, 40), (32, 46), (29, 46), (25, 40), (20, 33), (18, 27), (20, 21)); d.wait(1)
    d.say('Its *lock* on: the stripes stay on the balloon.', at=d.layer('', 'lock'), box=(1180, 420)); d.click(d.layer('', 'lock')); d.wait(.5)
    d.click(d.chip(YELLOW)); d.wait(.3); d.key('shift+r'); S([(16, 22), (44, 25)], .7); S([(16, 34), (44, 36)], .7)
    d.say('Four colors are enough. The eye does the rest.', box=SIDE, tail=False); color(24, 22); d.key('shift+r'); S([(16, 29), (44, 31)], .7); d.wait(.4); d.click(d.layer('', 'lock')); d.click(d.chip(BROWN)); S([(29, 47), (32, 49)], .5); d.wait(1)
    d.say('The water is gray in the photo. Ours may be *blue*: it is your picture. The sky comes from the bucket.', box=SIDE, tail=False); d.click(d.layer('BACKGROUND')); d.wait(.4); d.click(d.chip(TEAL)); d.wait(.4); d.key('shift+r'); S([(0, 48), (63, 63)], .8); color(8, 8); d.key('f'); d.wait(.3); d.click(p(4, 4)); d.wait(1.4)
    d.say('The balloon in the water: a few dashes.', box=SIDE, tail=False); color(30, 27); d.key('b')
    for y, a, b in ((52, 28, 33), (54, 26, 35), (57, 24, 37), (60, 27, 34)): S([(a, y), (b, y)], .5)
    d.wait(1)
    d.say('Compare: both *eyes* off, and there is the photo.', at=d.layer('BACKGROUND', 'eye'), box=(1180, 420)); d.click(d.layer('BACKGROUND', 'eye')); d.click(d.layer('LAYER 2', 'eye')); d.wait(1.8); d.click(d.layer('BACKGROUND', 'eye')); d.click(d.layer('LAYER 2', 'eye')); d.wait(1.4)
    d.say('`Ctrl+R` hides it for good. It is saved in your `.draw`, and it is *never* in a PNG.', box=SIDE, tail=False); d.key('ctrl+r'); d.move(p(60, 60)); d.wait(2.4)
    d.say('Do not copy the photo. Take its shapes.', box=SIDE, tail=False); d.wait(3)
