"""EP3.13: a photo (CC0, Bonnie Moreland) into pixel art: resize, contrast, REMAP TO PALETTE with dither and a pair by hand, touched up."""
import os
from PIL import Image
TITLE = '3.13 - Turn a photo into pixel art'
DARK = 25  # (of ENDESGA-32)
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
    d.say('A small picture needs *contrast*: IMAGE > BRIGHTNESS/CONTRAST.', box=TOP, tail=False); d.menu('image', 'BRIGHTNESS'); d.wait(1.6); d.slide('CONTRAST', .5, .56); d.wait(1); d.click(w('OK')); d.wait(1.4)
    d.say('Then *few colors*. A palette first: ENDESGA-32 is made for this.', at=d.palette_name(), box=(1180, 1000)); d.click(d.palette_name()); d.wait(.9); d.key('e'); d.wait(.6); d.key('e'); d.wait(.6); d.key('e'); d.wait(.8); d.key('Return'); d.wait(1)
    d.say('PALETTE > REMAP TO PALETTE. Every color goes to the nearest of the 32.', box=TOP, tail=False); d.menu('palette', 'REMAP TO'); d.wait(2.6)
    d.say('Calm, flat areas. DITHER mixes two colors into a third: smoother, and rougher.', at=w('DITHER'), box=TOP); d.click(w('DITHER')); d.wait(1); d.key('Down'); d.key('Down'); d.key('Return'); d.wait(2.6)
    d.say('For this one: off again.', at=w('DITHER'), box=TOP); d.click(w('DITHER')); d.wait(.8); d.key('Up'); d.key('Up'); d.key('Return'); d.wait(1.6)
    d.say('Under PICTURE is each color of the photo, under GOES TO what it becomes. Not what you want? Drag another one onto it.', at=w('ROW0'), box=TOP); d.wait(2.6)
    d.say('OK: 32 colors, and one `Ctrl+Z`.', at=w('OK'), box=TOP); d.click(w('OK')); d.wait(2)
    d.say('The rest is yours: `B`, one pixel wide. Clean the edge, sharpen the basket.', box=TOP, tail=False)
    with d.near(p(70, 58)): d.key('b'); d.click(d.chip(DARK)); d.stroke([p(68, 57), p(72, 57)], .7); d.stroke([p(68, 57), p(68, 61)], .5); d.stroke([p(68, 61), p(72, 61)], .7); d.stroke([p(72, 61), p(72, 57)], .5); d.wait(1.4)
    d.say('A photo gives you the shapes and the light. The *drawing* starts here.', box=TOP, tail=False); d.move((1880, 1100)); d.wait(3)
