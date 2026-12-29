"""EP3.08: BRIGHTNESS/CONTRAST, HUE/SATURATION, LEVELS, COLOR BALANCE, DESATURATE and POSTERIZE: one dull forest four times, a season each."""
import random
from PIL import Image, ImageDraw
TITLE = '3.08 - Color and light adjustments'
WHITE, BLACK = 31, 0
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Brighter, and more contrast', 'Another hue', 'From gray to clear', 'Warm or cold light', 'Fewer colors']
NEXT = ['The effect window', 'Turn a photo into pixel art']
COLORS = dict(A='#50c050', B='#2a8a2a', C='#e08020', D='#a04a10', E='#d8e8ff', F='#90a8d0', G='#e0d040', H='#a09018', T='#5a3416', S='#8ac8ff', W='#ffffff')
ART = """
SSSSSSSSSSSSSSSS
SSAASSSSSSSCCSSS
SAAAASSSSSCCCCSS
SAAABBSSSCCCCDDS
AAAABBSSSCCCCDDS
AAABBBBSSCCCDDDD
SSSTSSSSSSSSTSSS
SSSTSSSSSSSSTSSS
SSGGSSSSSSSEESSS
SGGGGSSSSSEEEESS
SGGGHHSSSEEEEFFS
GGGGHHSSSEEEEFFS
GGGHHHHSSEEEFFFF
SSSTSSSSSSSSTSSS
SSSTSSSSSSSSTSSS
WWWWWWWWWWWWWWWW""".split()


def forest(n):
    im = Image.new('RGBA', (256, 112)); g = ImageDraw.Draw(im); r = random.Random(7); x0 = 64 * n
    g.rectangle((x0, 0, x0 + 63, 111), fill='#7d868c'); g.rectangle((x0, 84, x0 + 63, 111), fill='#5c6a56'); g.ellipse((x0 + 42, 8, x0 + 54, 20), fill='#9a9c8e')
    for x, y, h in ((12, 84, 46), (50, 80, 40), (31, 94, 64)):
        g.rectangle((x0 + x - 2, y - 14, x0 + x + 1, y + 6), fill='#564c44')
        for i in range(3):
            t = y - 12 - i * h // 4; s = 13 - 3 * i
            g.polygon((x0 + x - s, t, x0 + x + s, t, x0 + x, t - h // 2.4), fill='#4c6450'); g.polygon((x0 + x - s, t, x0 + x - 2, t, x0 + x - 1, t - h // 2.4), fill='#66805f')
    for _ in range(40): g.point((x0 + r.randrange(64), r.randrange(86, 112)), '#6e7c62')
    return im


def before(d):
    d.layers(('SPRING', forest(0)), ('SUMMER', forest(1)), ('AUTUMN', forest(2)), ('WINTER', forest(3))); d.fit()


def film(d):
    p = d.px; w = d.win; item = lambda n: (d.menu('image', n), d.wait(1.6)); ok = lambda: (d.click(w('OK')), d.wait(1.4))
    d.move(p(128, 106))
    d.say('Four times the same forest, and four times it is dull. No brush today: only the IMAGE menu.', box=TOP, tail=False); d.wait(2.2)
    d.click(d.layer('SPRING')); d.wait(.5)
    d.say('SPRING. BRIGHTNESS/CONTRAST. Left of the line is before, right of it is after.', box=TOP, tail=False); item('BRIGHTNESS'); d.slide('BRIGHTNESS', .5, .62); d.slide('CONTRAST', .5, .72); d.wait(1)
    d.say('Drag the line to compare.', at=w('PREVIEW'), box=TOP); d.stroke([w('PREVIEW'), w('PREVIEW', .8), w('PREVIEW', .2), w('PREVIEW')], 3); d.wait(.6); ok()
    d.say('SUMMER. LEVELS: the darkest gray becomes black, the lightest white.', box=TOP, tail=False); d.click(d.layer('SUMMER')); d.wait(.4); item('LEVELS'); d.slide('INMIN', .01, .26); d.slide('INMAX', .99, .64); d.wait(1); ok()
    d.say('And HUE/SATURATION: only SATURATION, for a sunny day.', box=TOP, tail=False); item('HUE'); d.slide('SATSHIFT', .5, .82); d.wait(1); ok()
    d.say('AUTUMN. The same window, but turn the *hue*. Green becomes orange.', box=TOP, tail=False); d.click(d.layer('AUTUMN')); d.wait(.4); item('HUE'); d.slide('SATSHIFT', .5, .85); d.slide('HUESHIFT', .5, .26, 2.4); d.wait(1); ok()
    d.say('COLOR BALANCE: more red, less blue. An evening sun.', box=TOP, tail=False); item('COLOR BALANCE'); d.slide('REDSHIFT', .5, .58); d.slide('BLUESHIFT', .5, .44); d.wait(1); ok()
    d.say('WINTER. DESATURATE has no window: all color is gone at once.', box=TOP, tail=False); d.click(d.layer('WINTER')); d.wait(.4); item('DESATURATE')
    d.say('Brighter, and a little blue in it. Snow.', box=TOP, tail=False); item('BRIGHTNESS'); d.click(w('RESET')); d.wait(.6); d.slide('BRIGHTNESS', .5, .66); d.slide('CONTRAST', .5, .62); ok(); item('COLOR BALANCE'); d.click(w('RESET')); d.wait(.6); d.slide('REDSHIFT', .5, .45); d.slide('BLUESHIFT', .5, .56); d.wait(.8); ok()
    d.say('One more: POSTERIZE leaves only a few steps of each color, like an old computer.', box=TOP, tail=False); item('POSTERIZE'); d.slide('LEVELS', .02, .06); d.wait(1.6)
    d.say('Not today? `Esc`. And every OK is *one* `Ctrl+Z`.', box=TOP, tail=False); d.key('Escape'); d.wait(1.6)
    d.say('One drawing, a whole year. With a selection, only that part changes.', box=TOP, tail=False); d.move(p(128, 106)); d.wait(3)
