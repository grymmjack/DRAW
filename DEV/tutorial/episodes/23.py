"""EP23: the EXPORT window: PNG and JPEG compared, the backdrop, a file for each layer, EXPORT AGAIN, a preset."""
from PIL import Image, ImageDraw
import os
TITLE = '23 - EXPORT, one window for all'
WHITE, GOLD = 31, 21
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['All formats together', 'Before and after', 'A file for each layer', 'Again with one key', 'Keep it as a preset']
NEXT = ['Find any command', 'Art for old computers']
COLORS = dict(K='#000000', W='#ffffff', G='#a8a8a8', B='#5555ff', E='#55ff55', D='#00a800')
ART = """
..KKKKKKKKK.....
..KWWWWWWWKK....
..KWWWWWWWKGK...
..KWWWWWWWKKKK..
..KWWWWWWWWWWK..
..KWWWWEEWWWWK..
..KWWWWEEWWWWK..
..KWWWWEEWWWWK..
..KWWWWEEWWWWK..
..KWWEEEEEEWWK..
..KWWWEEEEWWWK..
..KWWWWEEWWWWK..
..KWWWWWWWWWWK..
..KWWWWWWWWWWK..
..KKKKKKKKKKKK..
................""".split()


def island():
    im = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(im)
    d.ellipse((6, 34, 57, 60), fill='#a85400', outline='#000000'); d.ellipse((6, 30, 57, 48), fill='#55ff55', outline='#000000'); return im


def palm():
    im = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(im)
    d.line((34, 40, 32, 30, 34, 18), fill='#000000', width=5); d.line((34, 40, 32, 30, 34, 18), fill='#a85400', width=3)
    for a in ((16, 12, 34, 24), (33, 12, 51, 24), (19, 6, 36, 17), (32, 6, 49, 17)): d.chord(a, 180, 360, fill='#00a800', outline='#000000')
    return im


def chest():
    im = Image.new('RGBA', (64, 64)); d = ImageDraw.Draw(im)
    d.rectangle((14, 32, 27, 42), fill='#ffa800', outline='#000000'); d.line((14, 36, 27, 36), fill='#000000'); d.rectangle((19, 35, 22, 38), fill='#ffffff', outline='#000000'); return im


def before(d):
    d.layers(('ISLAND', island()), ('PALM', palm()), ('CHEST', chest())); os.makedirs(d.home + '/pictures/island', exist_ok=True)


def listed(d, *names):
    t = open(d.dump + '.flw', encoding='latin-1').read()
    if not all(n in t.lower() for n in names): print(t[:3000]); raise SystemExit('film: the files are not in the list')


def film(d):
    w = d.win; p = d.px
    d.move(p(50, 20))
    d.say('A `.draw` file is for you. For everybody else, a game, a web page, a friend, there is [EXPORT]{gold}.', box=TOP, tail=False); d.wait(2)
    d.say('`Alt+Shift+E`. All formats are in this one window.', box=TOP, tail=False); d.key('alt+shift+e'); d.wait(2)
    d.say('COMMON has what you need most. **PNG** for pixel art: exact, and see-through where nothing is.', at=w('TAB_COMMON'), box=TOP); d.click(w('TAB_COMMON')); d.wait(1.6)
    png, jpeg = w('FMT', .15, .025), w('FMT', .15, .216)  # (rows 1 and 6 of the list)
    d.say('**JPEG** is for photos. Right of the line is what you would get ...', at=jpeg, box=TOP); d.click(jpeg); d.wait(2)
    d.say('... nothing is see-through any more, it is *black*. And its colors are only nearly the same.', box=TOP, tail=False); d.move(w('PREVIEW', .62, .42)); d.wheel(True, 5, .4); d.wait(2.4)
    d.say('So back to PNG.', at=png, box=TOP); d.click(png); d.wait(1.2)
    d.say('LAYERS AS: one picture, or a **file for each layer**.', at=w('LAYERS_AS'), box=TOP); d.click(w('LAYERS_AS')); d.wait(1); d.click(w('LAYERS_AS', .3, 2.5)); d.wait(1.4)
    d.say('You will want this again? SAVE keeps it all as a preset, in the USER tab.', at=w('SAVE'), box=TOP); d.click(w('SAVE')); d.wait(.8); d.key('ctrl+a'); d.type('LAYERS PNG', 110); d.key('Return'); d.wait(1.4)
    d.say('EXPORT, a place, a name ...', at=w('OK'), box=TOP); d.click(w('OK')); d.save_as(d.home + '/pictures/island/island.png'); d.wait(2)
    d.say('... and there they are: three files, named after the layers.', box=TOP, tail=False); d.key('ctrl+o'); d.file_window(); d.key('ctrl+l'); d.wait(.5); d.type(d.home + '/pictures/island', 20); d.wait(.8); d.key('Return'); d.wait(2.8); listed(d, 'palm', 'chest'); d.key('Escape'); d.wait(.8)
    d.say('You change something? `Ctrl+Shift+E` writes the **same files again**, without a question.', box=SIDE, tail=False); d.click(d.chip(GOLD)); d.key('Shift_L+c'); d.stroke([p(50, 4), p(60, 14)], .8); d.wait(.6); d.key('ctrl+shift+e'); d.wait(2)
    d.say('The other tabs, for old computers, text screens and QBasic, get episodes of their own.', box=SIDE, tail=False); d.move(p(60, 60)); d.wait(3)
