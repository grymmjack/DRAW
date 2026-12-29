"""EP3.13: a photo (CC0, Bonnie Moreland) into pixel art: resize, contrast, REMAP TO PALETTE with dither and a pair by hand, touched up."""
import os
from PIL import Image
TITLE = '3.13 - Turn a photo into pixel art'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Make it small first', 'Lift the contrast', 'Give it a palette', 'With a dither, or without', 'Finish it by hand']
NEXT = ['Trace a photo', 'Choose a palette']
COLORS = dict(R='#c42430', Y='#ffc825', B='#0c2e44', S='#94b8d8', G='#5ac54f', D='#1e6f50', K='#131313', W='#c7cfdd')
ART = """
SSSSSRRRRRRSSSSS
SSSRRBBYYBBRRSSS
SSRRBBYYYYBBRRSS
SSRRBBYYYYBBRRSS
SRRRYYRRRRYYRRRS
SRRRYYRRRRYYRRRS
SBBBYYBBBBYYBBBS
SSBBRRBBBBRRBBSS
SSYYRRYYYYRRYYSS
SSSYYRRYYRRYYSSS
DDSSYYRRRRYYSSDD
GDDSSKKRRKKSSDDG
GGDDSSKKKKSSDDGG
DGGDDDDKKDDDDGGD
BWBBBBBBBBBBBBWB
BBBWWBBBBBBWWBBB""".split()


def before(d):
    from film import ROOT
    at = d.home + '/photos'; os.makedirs(at)
    Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/LANDSCAPE-BALLOON.jpg').convert('RGB').save(at + '/balloon.png')
    d.open(at + '/balloon.png'); d.fit()


def film(d):
    p = d.px; w = d.win
    d.move((1880, 1100))
    d.say('A photo: a million pixels, and as many colors. Pixel art has few of both.', box=TOP, tail=False); d.wait(2.2)
    d.say('First *few pixels*. IMAGE > RESIZE IMAGE WITH CONTENT, 160 wide.', box=TOP, tail=False); d.menu('image', 'RESIZE IMAGE'); d.wait(1.6); d.number('W', 160); d.wait(1); d.click(w('OK')); d.wait(1.6); d.fit(); d.wait(1)
    d.say('Now you can count them.', box=TOP, tail=False); d.wait(1.6)
    d.say('A small picture needs *contrast*: IMAGE > BRIGHTNESS/CONTRAST.', box=TOP, tail=False); d.menu('image', 'BRIGHTNESS'); d.wait(1.6); d.slide('CONTRAST', .5, .64); d.wait(1); d.click(w('OK')); d.wait(1.4)
    d.say('Then *few colors*. A palette first: ENDESGA-32 is made for this.', at=d.palette_name(), box=(1180, 1000)); d.click(d.palette_name()); d.wait(.9); d.key('e'); d.wait(.6); d.key('e'); d.wait(.6); d.key('e'); d.wait(.8); d.key('Return'); d.wait(1)
    print(d.state('PALNAME'))
    d.say('PALETTE > REMAP TO PALETTE. Every color goes to the nearest of the 32.', box=TOP, tail=False); d.menu('palette', 'REMAP TO'); d.wait(2.6)
    for l in open(d.dump + '.fxw', encoding='latin-1'): print(l.strip()[:110])
