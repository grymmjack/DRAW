"""EP6.02: the word DRAW three times: a color font, a TheDraw font (FIND, F2, WORDS, SCALE), a font file of your own; the last one made pixels and cracked."""
import os, shutil
from PIL import Image, ImageDraw
TITLE = '6.02 - The font collection'
TOP = (1000, 300)
SIDE = (1880, 620)
LOW = (380, 1040)
LEARN = ['Fonts with colors', 'TheDraw fonts', 'Find one by name', 'Keep a favorite', 'Your own font file', 'Letters as pixels']
NEXT = ['Letters with style', 'ANSI art, your first screen', 'Make a brush from your art']
COLORS = dict(N='#14142c', B='#24244c', G='#e0a030', Y='#fff0a0', R='#c00000', D='#700000', W='#ffffff')
ART = """
NNNNNNNNNNNNNNNN
NNGGGGNNNNGGGGNN
NGYYGGGNNGGYYGGN
NGGNNGGNNGGNNGGN
NGGGGGGNNGGGGGGN
NGGNNGGNNGGNNGGN
NGGNNGGNNGGNNGGN
NNNNNNNNNNNNNNNN
BBBBBBBBBBBBBBBB
BBRRRRBBBBWWWWBB
BRRBBRRBBWWBBWWB
BRRRRRRBBWWWWWWB
BDDBBDDBBWWBBWWB
BDBBBDBBBWWBBWWB
BBBBBDBBBWWBBWWB
BBBBBBBBBBBBBBBB""".split()


def wall():
    im = Image.new('RGBA', (320, 200), '#14142c'); g = ImageDraw.Draw(im)
    for y in range(0, 200, 10):
        for x in range(-20 + (y // 10 % 2) * 10, 320, 20): g.rectangle((x, y, x + 18, y + 8), fill='#1a1a36')
    return im


def before(d):
    d.mine = os.path.join(d.home, 'my fonts'); os.makedirs(d.mine, exist_ok=True)
    shutil.copy('/usr/share/fonts/truetype/lato/Lato-Black.ttf', os.path.join(d.mine, 'MyFont.ttf')); d.picture(wall(), 'WALL')


def film(d):
    p = d.px; w = d.win
    def size(n):
        at = d.text_bar('size'); d.click(at); d.wait(.9); d.click((at[0], at[1] + round((n * 12 + 16) * 2.5)))
    d.move(p(250, 120))
    d.say('Letters come in *many* kinds. `T`, and the list of fonts on the bar.', at=d.text_bar(), box=(1300, 300)); d.key('t'); d.wait(.6); d.click(d.text_bar()); d.wait(1.6)
    d.say('Folders first. A letter jumps to the next name, `Right` goes in, `Left` comes back. In COLOR_BITMAP are the fonts with [colors of their own]{gold}.', box=(1500, 1000), tail=False); d.key('Escape'); d.font('COLOR_BITMAP/DPAINT', 'DP COINEDMETAL 35', .5)
    d.say('A click, a word. *Gold*, without painting any.', at=p(100, 30), box=SIDE); d.click(p(70, 12)); d.wait(.4); d.type('DRAW', 220); d.wait(1.2); d.key('Escape'); d.wait(.6)
    d.say('**TDF**: the fonts of the BBS days, made of text blocks. DRAW has ==3757== of them.', at=d.text_btn('TDF'), box=(1500, 200)); d.click(d.text_btn('TDF')); d.wait(2.2)
    d.say('FIND takes a part of a name. `Down` goes through what is left.', at=w('FIND'), box=(1900, 200)); d.click(w('FIND')); d.type('bloody', 130); d.wait(1); d.key('Down', 4, .8); d.key('Up', 4, .5); d.wait(.8)
    d.say('WORDS: your own word, to see how it will look.', at=w('SAMPLE', .3), box=(1900, 200)); d.click(w('SAMPLE')); d.key('ctrl+a'); d.type('PIXELS', 130); d.wait(1); d.key('ctrl+a'); d.type('DRAW', 130); d.wait(1)
    d.say('`F2` makes it a *favorite*. FAVORITES shows only those.', at=w('SHOW_F'), box=(1900, 200)); d.key('F2'); d.wait(1); d.click(w('FIND')); d.key('ctrl+a'); d.key('BackSpace'); d.click(w('SHOW_F')); d.wait(1.8)
    d.say('SCALE 40, less than half as big. **USE THIS FONT**, and type.', at=w('N_SCALE', .3), box=(1900, 200)); d.number("N_SCALE", 40); d.wait(.8); d.click(w('OK')); d.wait(1); d.click(p(70, 58)); d.wait(.5); d.type('DRAW', 220); d.wait(1.2); d.key('Escape'); d.wait(.6)
    d.say('A font file of *your own*? Middle-click the Text button: a .ttf or an .otf.', at=d.tool('text'), box=(420, 380)); d.click(d.tool('text'), 2); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(d.mine, 8); d.key('Return'); d.wait(1); d.key('End')
    d.wait(1); d.key('Return'); d.wait(1.2)
    d.say('Size 48, white, and there it is. `Ctrl+T` comes back to it, on any day.', at=d.text_bar('size'), box=(1500, 200)); size(19); d.wait(.5); d.click(d.chip(31)); d.click(p(80, 134)); d.wait(.4); d.type('DRAW', 220); d.wait(1.2); d.key('Escape'); d.wait(.6)
    d.say('These are still letters. Layer > RASTERIZE TEXT makes them __pixels__.', box=SIDE, tail=False); d.menu("layer", "RASTERIZE TEXT"); d.wait(1.6); d.key('Return'); d.wait(1.2)
    d.say('Now the brush can touch them. `I`, a click on the wall for its color, `B`, and a *crack* through the W.', at=p(230, 160), box=(1880, 420)); d.key('i'); d.wait(.4); d.click(p(290, 104)); d.wait(.5); d.key('b'); d.key('bracketright', 2, .3)
    d.stroke([p(206, 140), p(212, 152), p(208, 160), p(216, 170), p(211, 188)], 1.8); d.wait(1)
    d.say('One word, three fonts, and thousands more to look through.', box=SIDE, tail=False); d.move(p(300, 190)); d.wait(3)
