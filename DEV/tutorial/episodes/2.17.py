"""EP2.17: a reference image (Ctrl+R) behind a 64 x 64 canvas, its strength and place, colors taken from it (CC0 photo, Bonnie Moreland)."""
import math, os
from PIL import Image
TITLE = '2.17 - Trace a photo'
WHITE, BLACK = 31, 0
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
    d.say('`Ctrl+Shift`+wheel makes it stronger or fainter.', box=SIDE, tail=False); d.move(p(32, 32)); d.hold('Control_L'); d.hold('Shift_L'); d.wheel(True, 8, .15); d.wait(.6); d.let_go('Shift_L'); d.let_go('Control_L'); d.wait(1.2)
    d.say('VIEW > REPOSITION REFERENCE: drag it, the wheel for its size, `Enter`.', box=SIDE, tail=False); d.menu('view', 'REPOSITION'); d.wait(1); S([(32, 32), (32, 34)], 1); d.wait(2)
