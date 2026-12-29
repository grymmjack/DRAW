"""EP2.11: symmetry with F7: half a face, four and eight copies, the middle moved, rings of an eight-armed mandala."""
import math
TITLE = '2.11 - Symmetry and mandalas'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, PALE, PINK = 31, 0, 2, 22, 21, 11, 4, 28
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Mirror as you draw', 'Half a face is enough', 'Four and eight copies', 'Move the middle']
NEXT = ['Patterns, bands and tile fills', 'Lines, rectangles, ellipses']
COLORS = dict(R='#ff5555', Y='#ffff55', B='#5555ff', W='#ffffff')
ART = """
.......RR.......
...B..RRRR..B...
..BBB.RYYR.BBB..
.BBBBB.RR.BBBBB.
..BBYYB..BYYBB..
...BYYB..BYYB...
.R..BB.WW.BB..R.
RRYR..WYYW..RYRR
RRYR..WYYW..RYRR
.R..BB.WW.BB..R.
...BYYB..BYYB...
..BBYYB..BYYBB..
.BBBBB.RR.BBBBB.
..BBB.RYYR.BBB..
...B..RRRR..B...
.......RR.......""".split()


def before(d):
    d.new_image('128'); d.key('b'); d.key(']', 1)


def film(d):
    p = d.px; S = lambda pts, secs=1: d.stroke([p(*q) for q in pts], secs)
    arc = lambda x, y, rx, ry, a, b, n=16: [(x + rx * math.cos(math.radians(a + (b - a) * i / n)), y + ry * math.sin(math.radians(a + (b - a) * i / n))) for i in range(n + 1)]
    d.move(p(40, 40))
    d.say('Draw one half, get two. That is [SYMMETRY]{gold}.', box=TOP, tail=False); d.wait(1.4)
    d.say('`F7` turns it on: a line down the middle.', box=TOP, tail=False); d.key('F7'); d.wait(1.4)
    d.say('Half a mask, with the Brush. The other half draws itself.', box=SIDE, tail=False); d.click(d.chip(GOLD))
    S([(64, 14), (44, 16), (26, 28), (18, 50), (22, 78), (38, 100), (64, 114)], 2.4); d.click(d.chip(WHITE)); S(arc(44, 54, 11, 7, 0, 360, 24), 1.4); d.click(d.chip(RED)); S([(30, 38), (40, 34), (54, 40)], .7); S([(48, 90), (56, 95), (64, 96)], .7); S([(64, 58), (58, 74), (64, 76)], .7); d.wait(1.2)
    with d.cut(): d.hush(); d.new_image('128'); d.key('b'); d.key('F7'); d.move(p(64, 40))
    d.say('`F7` again: *four* copies. Once more: **eight**.', box=TOP, tail=False); d.key('F7'); d.wait(1); d.click(d.chip(BLUE)); d.key('F7'); d.wait(1.2)
    d.say('One curve from the middle outward ...', box=SIDE, tail=False); S([(64, 64), (70, 50), (69, 36), (64, 22)], 1.6); d.wait(1)
    d.say('... and there is a flower. Every line from now on counts eight times.', box=SIDE, tail=False); d.click(d.chip(PALE)); S([(76, 40), (86, 32), (96, 18)], 1); d.click(d.chip(RED)); S(arc(84, 22, 5, 5, 0, 360, 16), 1); d.wait(.8)
    d.say('Lines and circles follow, too. A new color for each ring.', box=SIDE, tail=False); d.key('l'); d.click(d.chip(GOLD)); S([(64, 10), (78, 16)], .8); d.key('Shift_L+c'); d.click(d.chip(GREEN)); S([(62, 30), (66, 34)], .7); d.click(d.chip(PINK)); S([(102, 32), (108, 38)], .7); d.wait(1)
    d.say('The *bucket* is an exception: it fills one place at a time.', box=SIDE, tail=False); d.key('f'); d.click(d.chip(WHITE))
    for i in range(8): d.click(p(64 + 26 * math.cos(math.radians(i * 45 - 90 + 3)), 64 + 26 * math.sin(math.radians(i * 45 - 90 + 3)))); d.wait(.1)
    d.wait(1)
    d.say('`Ctrl`+click puts the middle where you want it, for a small star in the corner.', box=SIDE, tail=False); d.key('b'); d.click(d.chip(GOLD)); d.move(p(16, 16)); d.hold('Control_L'); d.click(p(16, 16)); d.let_go('Control_L'); d.wait(.8); S([(16, 16), (18, 11), (16, 5)], .8); d.wait(1)
    d.say('`F8` turns it off. Do not forget it, or your next picture is a mandala, too.', box=SIDE, tail=False); d.key('F8'); d.wait(1.6)
    d.say('`F7`: half the work, or an eighth of it.', box=SIDE, tail=False); d.move(p(100, 110)); d.wait(3)
