"""EP3.07: SAMPLES/COLOR CYCLING/waterfall.draw, Shift+Tab, a range of one's own on eight blues, speed and direction, the GIF."""
import math, os, shutil
from PIL import Image, ImageDraw
TITLE = '3.07 - Color cycling'
WHITE, BLACK = 31, 0
TOP = (380, 84)
LOW = (380, 1000)
SIDE = (1880, 760)
LEARN = ['Movement without frames', 'Start and stop', 'Make your own range', 'Speed and direction', 'Save it as a GIF']
NEXT = ['Your first animation', 'Color and light adjustments']
COLORS = dict(A='#0a1a5a', B='#1a3a9a', C='#3060d0', D='#60a0f0', E='#b0e0ff', K='#303030', G='#207030', L='#505050')
ART = """
GGGGAABBCCDDGGGG
GGGGBBCCDDEEGGGG
KKKKCCDDEEDDKKKK
KLKKDDEEDDCCKKLK
KKKKEEDDCCBBKKKK
KKLKDDCCBBAAKLKK
KKKKCCBBAABBKKKK
KLKKBBAABBCCKKKK
KKKKAABBCCDDKKLK
KKKKBBCCDDEEKKKK
KKLKCCDDEEDDKLKK
KKKKDDEEDDCCKKKK
EEEEEEEEEEEEEEEE
CCDDCCBBCCDDCCBB
BBCCDDCCBBCCDDCC
AABBAACCAABBAACC""".split()


def before(d):
    from film import ROOT
    at = d.home + '/cycling'; os.makedirs(at)
    for n in ('waterfall', 'fire', 'new-year', 'snake'): shutil.copy(f'{ROOT}/SAMPLES/COLOR CYCLING/{n}.draw', at)
    d.open(at + '/waterfall.draw'); d.fit()


def film(d):
    p = d.px
    d.move((1880, 1000))
    d.say('One picture. No frames, nothing to play.', box=TOP, tail=False); d.wait(2.2)
    d.say('`Shift+Tab` ...', box=TOP, tail=False); d.key('shift+Tab'); d.wait(4)
    d.say('... and the water *falls*. The pixels stay where they are, only the [colors]{gold} run. Look at the strip.', at=d.chip(6), box=LOW); d.wait(4)
    d.say('`Shift+Tab` again stops it.', box=TOP, tail=False); d.key('shift+Tab'); d.wait(1.4)
    with d.cut(): d.hush(); d.new_image('128'); d.click(d.chip(3)); d.menu('palette', 'GENERATE OKLCH'); d.wait(1)
    d.say('Your own. First a row of colors: a [ramp]{gold}, made as in the episode about ramps.', at=d.chip(4), box=LOW); d.wait(2)
    d.say('Rings, one color after the other: dark, lighter, light, and from the start again.', box=TOP, tail=False); d.key('shift+c')
    ring = lambda n: (d.click(d.chip(n % 8)), d.stroke([p(4 * n - 1, 4 * n - 1), p(128 - 4 * n, 128 - 4 * n)], .6))
    for n in range(3): ring(n)
    with d.fast(5):
        for n in range(3, 16): ring(n)
    d.wait(1)
    d.say('Now PALETTE OPS, hold `Ctrl`, and drag over the eight colors.', at=d.organizer(4), box=(700, 900)); d.click(d.organizer(4)); d.wait(1); d.hold('Control_L'); d.stroke([d.chip(0), d.chip(7)], 1.8); d.let_go('Control_L'); d.wait(.8)
    d.say('The band under them is a *range*: these colors run in a circle.', at=d.chip(4), box=LOW); d.wait(2)
    d.say('`Shift+Tab`!', box=TOP, tail=False); d.key('shift+Tab'); d.wait(4)
    d.say('`Ctrl`+wheel over the band: faster, slower.', at=d.chip(4), box=LOW); d.move(d.chip(3)); d.hold('Control_L'); d.wheel(True, 4, .3); d.wait(2); d.wheel(False, 6, .3); d.wait(2); d.wheel(True, 2, .3); d.let_go('Control_L'); d.wait(.6)
    d.say('`Ctrl`+click: the other way round. Once more: back and forth.', at=d.chip(4), box=LOW); d.hold('Control_L'); d.click(d.chip(3)); d.wait(2.4); d.click(d.chip(3)); d.wait(2.6); d.click(d.chip(3)); d.let_go('Control_L'); d.wait(1)
    d.say('Only a color of the range runs. A mixed one, from a soft brush, stands still.', box=TOP, tail=False); d.wait(2.4)
    d.say('To show it to others: FILE > COLOR CYCLING > EXPORT ANIMATED GIF OF THE CYCLE.', box=TOP, tail=False); d.menu('file', 'COLOR CYCLING', 'EXPORT ANIMATED GIF'); d.file_window(); d.key('ctrl+a'); d.type(d.home + '/ripples', 12); d.key('Return'); d.wait(2.4); d.key('Escape'); d.wait(.6)
    for n, t in (('fire', 'More of them in SAMPLES > COLOR CYCLING: fire ...'), ('new-year', '... rockets over a city ...'), ('snake', '... and a snake. Each is **one** picture.')):
        with d.cut(): d.hush(); d.open(d.home + '/cycling/' + n + '.draw'); d.fit(); d.move((1880, 1000)); d.key('shift+Tab'); d.wait(.6)
        d.say(t, box=TOP, tail=False); d.wait(4)
