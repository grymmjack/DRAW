"""EP3.01: the color window (square, hue, sliders, HEX, LEVELS, nearest, FG TO BG) and the COLOR MIXER panel: a sunset in bands."""
TITLE = '3.01 - Any color you want'
WHITE, BLACK, GOLD, NAVY = 31, 0, 21, 1
TOP = (380, 84)
LOW = (380, 1130)
SIDE = (1880, 760)
LEARN = ['The color window', 'Hue, light, numbers', 'Hex codes', 'The colors of an old computer', 'A mixer that stays open']
NEXT = ['Ramps and color schemes', 'Choose a palette']
COLORS = dict(A='#40206a', B='#7a2f7a', C='#c04468', D='#f07040', E='#ffb040', W='#fff0a0', K='#201040', L='#603070')
ART = """
AAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAA
BBBBBBBBBBBBBBBB
BBBBBBBBBBBBBBBB
CCCCCCCCCCCCCCCC
CCCCCCWWWWCCCCCC
DDDDDWWWWWWDDDDD
DDDDWWWWWWWWDDDD
EEEEWWWWWWWWEEEE
EEEEWWWWWWWWEEEE
KKKKKKKKKKKKKKKK
KKKKLLLLLLLLKKKK
KKKKKKKKKKKKKKKK
KKKKKLLLLLLKKKKK
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK""".split()


def before(d):
    d.new_image('128'); d.key('Shift_L+r')


def film(d):
    p = d.px; w = d.win; band = lambda y, h=16, s=.8: d.stroke([p(0, y), p(127, y + h - 1)], s)
    def drag(name, a, b, secs=1.2): x, y = a if isinstance(a, tuple) else (a, .5); u, v = b if isinstance(b, tuple) else (b, .5); d.stroke([w(name, x, y), w(name, u, v)], secs); d.wait(.3)
    def window(): d.right_click(d.swatch()); d.wait(1.4)
    def hexa(code): d.click(w('HEX')); d.key('ctrl+a'); d.type(code, 130); d.wait(.7)
    d.move(p(64, 60))
    d.say('A palette has 32 colors, or 256. Your screen has [16 million]{gold}. Here is the way to all of them.', box=TOP, tail=False); d.wait(2.2)
    d.say('A **right**-click on the color in the status bar.', at=d.swatch(), box=LOW); window()
    d.say('The narrow strip is the *hue*. The square: how strong, and how light.', at=w('SV'), box=TOP); drag('HUE', .2, (.5, .9)); drag('SV', (.5, .5), (.75, .45)); drag('SV', (.75, .45), (.68, .55), .8); d.wait(1)
    d.say('WAS is the old color, NOW the new one. `Enter` takes it.', at=w('NOW'), box=TOP); d.wait(1.6); d.key('Return'); d.wait(.6); band(0); d.wait(.6)
    d.say('Or with sliders. A little more red, a little less blue, for the next band.', at=d.swatch(), box=LOW); window(); drag('T0', .4, .55); drag('T2', .4, .42, .8); d.wait(.6); d.key('Return'); d.wait(.5); band(16); d.wait(.6)
    d.say('A color from a web page has a *hex code*. Type it, or paste it with `Ctrl+V`.', at=d.swatch(), box=LOW); window(); hexa('c04468'); d.key('Return'); d.wait(.5); band(32)
    with d.fast(2):
        for y, c in ((48, 'f07040'), (64, 'ffb040')): window(); hexa(c); d.key('Return'); d.wait(.4); band(y)
    d.wait(.8)
    d.say('LEVELS on 4: only the 64 colors a PC of 1984 could show.', at=d.swatch(), box=LOW); window(); d.click(w('LV_4')); d.wait(.8); drag('HUE', .5, (.5, .1), 2); d.wait(1); d.click(w('LV_0')); d.wait(.6)
    d.say('USE THE NEAREST: the color of *your palette* that comes closest.', at=w('NEAR'), box=TOP); hexa('fff0b0'); d.click(w('NEAR')); d.wait(1.2); d.key('Return'); d.wait(.5); d.key('Shift_L+c'); d.stroke([p(64, 66), p(84, 86)], 1); d.wait(1)
    with d.cut(): d.hush(); d.key('Shift_L+r'); d.right_click(d.chip(GOLD)); d.click(d.chip(NAVY))
    d.say('Two colors in hand? FG TO BG has the steps between them. A click takes one.', at=d.swatch(), box=LOW); window(); d.move(w('MIX', .1)); d.wait(.4); d.move(w('MIX', .9), 1.6); d.wait(.4); d.click(w('MIX', .18)); d.wait(1); d.key('Return'); d.wait(.5); band(80, 48); d.wait(1)
    d.say('A window that opens and closes is slow for painting. VIEW > PANELS > COLOR MIXER stays.', box=TOP, tail=False); d.menu('view', 'PANELS', 'COLOR MIXER'); d.wait(2)
    q = d.panel
    d.say('A color, a stroke. A slider, a stroke. Nothing to close.', box=TOP, tail=False)
    d.key('b')
    for a, y, x0, x1 in ((.80, 88, 50, 98), (.62, 98, 40, 88), (.44, 108, 56, 104), (.3, 118, 46, 82)): d.stroke([q('SV', .5, .35), q('SV', a, .3)], .7); d.stroke([p(x0, y), p(x1, y)], .9)
    d.wait(1)
    d.say('`Ctrl+Shift+M` is its bigger sister: a wheel, and rows of darker, lighter, warmer shades.', box=TOP, tail=False); d.key('ctrl+shift+m'); d.wait(3); d.key('ctrl+shift+m'); d.wait(.6)
    d.say('A sunset, and not one of its colors came from the palette.', box=TOP, tail=False); d.menu('view', 'PANELS', 'COLOR MIXER'); d.move(p(110, 122)); d.wait(3)
