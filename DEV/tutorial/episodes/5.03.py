"""EP5.03: patterns: brick from FG-BG Patterns 2 in the wall, another in the roof, the brush, a wave drawn as a new pattern, the pond."""
from PIL import Image, ImageDraw
TITLE = '5.03 - Patterns that repeat'
WHITE, NAVY, BLUE, PALE, RED, DRED, BROWN, ORANGE, SKIN, CYAN, DARK, GRAY = 31, 1, 2, 4, 22, 24, 19, 20, 29, 5, 10, 15
TOP = (380, 84)
SIDE = (1880, 760)
LOW = (380, 1000)
LEARN = ['Fill with a pattern', 'It takes your colors', 'Paint with a pattern', 'Draw a tile of your own', 'Edges that fit']
NEXT = ['Gradients for painting', 'A tile without seams']
COLORS = dict(R='#c04030', M='#f0c0a0', B='#3060c0', W='#a0d0ff')
ART = """
RRRRRRRMRRRRRRRM
RRRRRRRMRRRRRRRM
RRRRRRRMRRRRRRRM
MMMMMMMMMMMMMMMM
RRRMRRRRRRRMRRRR
RRRMRRRRRRRMRRRR
RRRMRRRRRRRMRRRR
MMMMMMMMMMMMMMMM
BBBBBBBBBBBBBBBB
BBWWBBBBBBWWBBBB
BWBBWBBBBWBBWBBB
WBBBBWWWWBBBBWWW
BBBBBBBBBBBBBBBB
BBBBBBWWBBBBBBWW
BBBBBWBBWBBBBWBB
WWWWWBBBBWWWWBBB""".split()


def house():
    im = Image.new('RGBA', (128, 96), '#b0d8f0'); g = ImageDraw.Draw(im); K = '#181820'
    g.rectangle((0, 66, 127, 95), fill='#78b050')
    g.rectangle((20, 34, 74, 76), fill='#e8e0d0', outline=K); g.polygon(((12, 34), (47, 8), (82, 34)), fill='#d0a080', outline=K)
    g.rectangle((40, 54, 52, 76), fill='#604020', outline=K); g.rectangle((58, 44, 68, 54), fill='#ffe890', outline=K)
    g.ellipse((78, 72, 124, 92), fill='#80b0e0', outline=K); return im


def before(d):
    d.picture(house(), 'house'); d.wait(.3)


def film(d):
    p = d.px; b = d.bin
    d.move(p(100, 30))
    d.say('A house in plain colors. A [pattern]{gold} gives it bricks, and nobody draws them one by one.', box=TOP, tail=False); d.wait(2)
    d.say('`F3`: the Drawer shows *patterns*. Right-click one, and at the side are more sets: FG-BG PATTERNS 2.', at=b(1), box=LOW); d.key('F3'); d.wait(1); d.right_click(b(1)); d.wait(1); d.click(d.bin_menu('FG-BG PATTERNS 2')); d.wait(1.2); d.key('Escape'); d.wait(.6)
    d.say('These take *your* two colors: light for the joints, red for the bricks. `F`, and a click on the wall.', at=b(11), box=LOW); d.click(d.chip(SKIN)); d.right_click(d.chip(DRED)); d.click(b(11)); d.wait(.5); d.key('f'); d.click(p(28, 70)); d.wait(1.6)
    d.say('Two other colors, another pattern: the roof.', at=b(7), box=LOW); d.click(d.chip(ORANGE)); d.right_click(d.chip(BROWN)); d.click(b(7)); d.wait(.5); d.click(p(47, 22)); d.wait(1.6)
    d.say('The *brush* paints it as well: a garden path. However you go over it, every stroke fits the others.', box=SIDE, tail=False); d.click(d.chip(17)); d.right_click(d.chip(14)); d.click(b(13)); d.wait(.4); d.key('b'); d.key(']', 4, .1); d.stroke([p(46, 82), p(42, 88), p(28, 92), p(4, 91)], 1.6); d.stroke([p(6, 87), p(26, 88), p(40, 83)], 1.4); d.wait(1)
    d.say('Water is missing. `Shift`+wheel scrolls the bins; right-click an empty one: NEW PATTERN.', at=b(24), box=LOW); d.click(d.chip(PALE)); d.right_click(d.chip(BLUE)); d.move(b(22)); d.hold('Shift_L'); d.wheel(False, 12, .1); d.let_go('Shift_L'); d.wait(.6); d.right_click(b(22)); d.wait(1); d.click(d.bin_menu('NEW PATTERN')); d.wait(1.6)
    d.say('A tile of 8 x 8, and only our two colors. `Shift`+`Backspace` for the water ...', box=TOP, tail=False); d.key('shift+BackSpace'); d.wait(1.2)
    d.say('... and one wave. The copies round it show whether the edges fit.', box=TOP, tail=False); d.key('[', 4, .1); d.stroke([p(0, 4), p(1, 3), p(2, 2), p(3, 2), p(4, 3), p(5, 4), p(6, 5), p(7, 5)], 1.6); d.wait(1.6)
    d.say('`Ctrl`+`Enter`: DONE. It is in the bin, and in the pond with one click.', at=b(22), box=LOW); d.key('ctrl+Return'); d.wait(1.4); d.click(b(22)); d.wait(.4); d.key('f'); d.click(p(100, 82)); d.wait(2)
    d.say('Eight pixels drawn, a whole pond filled. `F1` brings the brushes back.', box=TOP, tail=False); d.key('F1'); d.move(p(100, 30)); d.wait(3)
