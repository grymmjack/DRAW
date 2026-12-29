"""EP4.03: MULTIPLY for shadow, SCREEN and ADD for light, COLOR for a mood: a cave lit by a torch; the wheel over the blend mode."""
import random
from PIL import Image, ImageDraw
TITLE = '4.03 - Blend modes, shadow and light'
WHITE, BLACK, GOLD, ORANGE, BLUE, PALE = 31, 0, 21, 20, 2, 4
TOP = (1880, 300)
SIDE = (1880, 760)
ROW = (1180, 560)
LEARN = ['What a blend mode is', 'MULTIPLY for shadow', 'SCREEN and ADD: light', 'COLOR for a mood', 'Try them by wheel']
NEXT = ['Layer groups', 'Color and light adjustments']
COLORS = dict(A='#201830', B='#4a3a50', C='#8a6040', D='#d09040', E='#ffe080', K='#000000', S='#5a2c00')
ART = """
AAAAAAAAAAAAAAAA
AAAAAABBBBAAAAAA
AAAABBCCCCBBAAAA
AAABCCDDDDCCBAAA
AABCCDDEEDDCCBAA
AABCDDEEEEDDCBAA
ABCCDEEEEEEDCCBA
ABCCDEEEEEEDCCBA
ABCCDDEEEEDDCCBA
AABCCDDSSDDCCBAA
AABBCCDSSDCCBBAA
AAABBCCSSCCBBAAA
AAAABBBSSBBBAAAA
AAAAAAASSAAAAAAA
KKKKKKKSSKKKKKKK
KKKKKKKKKKKKKKKK""".split()


def cave():
    im = Image.new('RGBA', (128, 128), '#6a6470'); g = ImageDraw.Draw(im); r = random.Random(5)
    for y in range(0, 100, 12):
        for x in range(-(y // 12 % 2) * 9, 128, 18): c = r.randrange(-10, 11); g.rectangle((x, y, x + 16, y + 10), fill=(106 + c, 100 + c, 112 + c))
    g.rectangle((0, 100, 127, 127), fill='#4c4038')
    for _ in range(40): x, y = r.randrange(128), r.randrange(102, 126); g.line((x, y, x + r.randrange(2, 7), y), fill='#5e5046')
    g.rectangle((40, 62, 43, 80), fill='#5a2c00'); g.polygon(((36, 60), (41, 44), (47, 60), (42, 64)), fill='#ffa300'); g.polygon(((39, 60), (41, 51), (44, 60)), fill='#fff28c')
    g.rectangle((78, 76, 89, 92), fill='#3a6ab0'); g.rectangle((79, 64, 88, 75), fill='#e0b090'); g.rectangle((78, 62, 89, 66), fill='#503018'); g.rectangle((78, 93, 82, 104), fill='#303040'); g.rectangle((85, 93, 89, 104), fill='#303040'); g.point((81, 70), '#000000')
    return im


def before(d):
    d.picture(cave(), 'cave'); d.key('b')


def film(d):
    p = d.px; S = lambda pts, secs=1.2: d.stroke([p(*q) for q in pts], secs)
    def mode(up, n): d.move(d.layer_bar('blend')); d.wheel(up, n, .35); d.wait(.6)
    def layer(name): d.key('ctrl+shift+n'); d.wait(.6); d.rename('', name); d.wait(.3)
    d.move(p(110, 118))
    d.say('A cave and a torch. But the torch lights nothing: every stone is equally bright.', box=TOP, tail=False); d.wait(2.2)
    d.say('A new layer, SHADOW, and a pale blue over the side away from the fire.', at=d.layer(''), box=ROW); layer('SHADOW'); d.key('b'); d.click(d.chip(PALE)); d.click(d.bar(26)); d.key(']', 14, .05)
    S([(116, 14), (116, 120), (100, 120), (102, 14), (92, 14), (112, 60)], 2); S([(10, 8), (120, 8), (120, 14), (10, 12)], 1.6); S([(6, 116), (120, 116)], 1.2); d.wait(.8)
    d.say('It covers the wall. That is what NORMAL does.', at=d.layer_bar('blend'), box=ROW); d.wait(1.8)
    d.say('Turn the *wheel* over it: MULTIPLY. Now it makes the stones [darker]{gold}, and every joint is still there.', at=d.layer_bar('blend'), box=ROW); mode(False, 1); d.wait(2)
    d.say('Light is the other way round. A layer LIGHT, an orange disc round the flame.', at=d.layer(''), box=ROW); layer('LIGHT'); d.click(d.chip(ORANGE)); d.key('shift+c'); S([(16, 30), (66, 80)], 1.2); d.wait(1)
    d.say('SCREEN: it *adds light*, softly.', at=d.layer_bar('blend'), box=ROW); mode(False, 2); d.wait(1.6)
    d.say('Two notches on is ADD, which is brighter. Less OPACITY, and it glows.', at=d.layer_bar('opacity', .5), box=ROW); mode(False, 2); d.wait(.8); d.stroke([d.layer_bar('opacity', .97), d.layer_bar('opacity', .4)], 1.4); d.wait(1.6)
    d.say('And the night: a layer MOOD, all blue, with `Backspace`.', at=d.layer(''), box=ROW); layer('MOOD'); d.click(d.chip(BLUE)); d.key('BackSpace'); d.wait(1)
    d.say('COLOR, almost at the end of the list, changes only the *tint*. A third of it is enough.', at=d.layer_bar('blend'), box=ROW); mode(False, 17); d.wait(1); d.stroke([d.layer_bar('opacity', .97), d.layer_bar('opacity', .3)], 1.4); d.wait(1.6)
    d.say('The three *eyes* off, and on again.', at=d.layer('LIGHT', 'eye'), box=ROW)
    for n in ('MOOD', 'LIGHT', 'SHADOW'): d.click(d.layer(n, 'eye')); d.wait(.6)
    d.wait(1.2)
    for n in ('SHADOW', 'LIGHT', 'MOOD'): d.click(d.layer(n, 'eye')); d.wait(.8)
    d.wait(1)
    d.say('There are 19 modes. These four do most of the work.', box=TOP, tail=False); d.key('b'); d.move(p(110, 118)); d.wait(3)
