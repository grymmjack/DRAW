"""EP14.03: the samples: a page and a short program for each control, the page in a browser, one copied and changed, and two whole programs."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import UX, lib
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.03 - A tour of the samples'
LEARN = ['Where they are', 'A page per control', 'Open it in a browser', 'Copy one, change it', 'A whole program']
NEXT = ['Your first form', 'Sliders move a planet', 'Buttons do something']
GRAB = True
NAMES = sorted(f[:-4] for f in os.listdir(UX + '/SAMPLES/CONTROLS') if f.endswith('.BAS'))
PAGE, SRC = lib('SAMPLES/CONTROLS/slider.html').rstrip().split('\n'), lib('SAMPLES/CONTROLS/SLIDER.BAS').rstrip().split('\n')


def before(d): d.desk = Desk(d); d.desk.show(full('QB64_GJ_LIB/UX/SAMPLES/CONTROLS', [''.join(f'{n.lower():14}' for n in NAMES[i:i + 6]) for i in range(0, len(NAMES), 6)], 'text', k=5, app='A FOLDER')); d.move((2200, 1270))


def film(d):
    k = d.desk; R = (1730, 1000)
    d.say(f'UX comes with many samples. In the folder SAMPLES/CONTROLS are {len(NAMES)}, one for each control. Each is a page and a short program.', box=(370, 1040), tail=False); d.wait(4)
    a = next(i for i, l in enumerate(PAGE) if '<form' in l); rows = [l[:88] + (' ...' if len(l) > 88 else '') for l in PAGE[a:a + 6]]
    k.show(full('slider.html', rows, 'html', first=a + 1, k=3)); d.say('This is a part of slider.html. Each row has a word, a slider and its number.', box=(370, 1040), tail=False); d.wait(3)
    b = next(i for i, l in enumerate(SRC) if l.startswith('SCREEN')); k.show(full('SLIDER.BAS', [re.sub(r" +'.*", '', l) if len(l) > 88 else l for l in SRC[b:b + 20]], first=b + 1)); d.say('And this is nearly the whole program: load the page, and say what happens. You can copy it, that is what it is for.', box=(370, 1130), tail=False); d.wait(4)
    d.hush()
    with d.cut(): q = k.start('slider', win(4, None, 480, 420), 'UX - SLIDER'); q.size = (480, 420); q.place = {}; k.show()
    d.say('Started. The last line says what the program gets.', at=q.at('SPEED'), box=(1800, 1000)); f = lambda n, t: q.at(n, .04 + .92 * t); d.stroke([f('SPEED', .4), f('SPEED', .85)], 1.5); d.wait(.8); d.stroke([f('GAMMA', .4), f('GAMMA', .9)], 1.2); d.wait(1.5)
    d.hush()
    with d.cut(): k.quit(); k.browser(None, (440, 110, 1680, 980), UX + '/SAMPLES/CONTROLS/slider.html')
    d.say('The same page in a *browser*: a double-click on slider.html. So you can look at all of them before you compile anything.', box=(370, 1160), tail=False); d.wait(4.5)
    d.hush()
    i = next(i for i, l in enumerate(SRC) if 'UX_EV_CHANGE' in l); mine = list(SRC); mine[i] = '            CASE UX_EV_CHANGE: say "ENGINE AT" + STR$(UX_num#(UX_EVENT.target)) + " PERCENT"'
    with d.cut(): k.unbrowse(); k.show(full('MYSLIDER.BAS', mine[i - 5:i + 6], first=i - 4, new=(5,), k=4)); d.click((2200, 1270))
    d.say('Now make it *yours*. I have copied both files, and changed one line: what it says when I let go.', box=(370, 1040), tail=False); d.wait(4)
    d.hush()
    with d.cut(): q = k.start('mine', win(4, None, 480, 420), 'UX - MY SLIDER'); q.size = (480, 420); q.place = {}; k.show()
    d.say('And it is my program.', at=q.at('SPEED'), box=(1800, 1000)); d.stroke([f('SPEED', .4), f('SPEED', .8)], 1.5); d.wait(2.5)
    d.hush()
    with d.cut(): k.quit(); q = k.start('demo', win(4, None, 800, 480), 'UX DEMO - PLASMA'); q.size = (800, 480); q.place = {1: (480, 0)}; k.show()
    d.say('There are whole programs, too. DEMO: a plasma, live, and a form beside it.', at=q.at('SPEED'), box=(470, 1040)); d.stroke([f('SPEED', .4), f('SPEED', .95)], 1.5); d.wait(1); d.stroke([f('FREQ', .1), f('FREQ', .5)], 1.5); d.wait(2)
    d.hush()
    with d.cut(): k.quit(); q = k.start('viewer', win(3.4, None, 960, 600), 'PICTURE VIEWER'); q.size = (960, 600); q.place = {}; k.show()
    d.say('And VIEWER is the one to *study*: a picture viewer with files, menus, a panel and a line at the bottom.', at=q.at('.ux-br-item', .5, .5), box=(1130, 1070)); uxfilm.picture(d, q); d.wait(1.5)
    d.say('ADJUST opens a panel over the picture: brightness, contrast, INVERT.', at=q.at('ADJUSTB'), box=(1130, 1070)); d.click(q.at('ADJUSTB')); d.wait(1); d.stroke([f('BRIGHT', .5), f('BRIGHT', .35)], 1.2); d.click(q.at('INVERT')); d.wait(2)
    d.say('All of them are in the README of the folder SAMPLES, with a line about each.', box=(1130, 1070), tail=False); d.wait(2.5)
    d.hush()
    with d.cut(): k.close()
