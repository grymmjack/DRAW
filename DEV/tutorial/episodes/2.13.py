"""EP2.13: VIEW > PATTERN TILE MODE on a 32 x 32 grass tile, paint across the edge, the tile as a brush, a meadow of it."""
TITLE = '2.13 - A tile without seams'
WHITE, BLACK, GREEN, DARK, LGREY, GREY, GOLD, BROWN, PINK = 31, 0, 11, 10, 13, 16, 21, 19, 28
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['See a tile repeat', 'Paint across the edge', 'Fix a seam', 'Make it a brush', 'Fill with it']
NEXT = ['Isometric blocks', 'Patterns and banded fills']
COLORS = dict(G='#00aa00', L='#55ff55', S='#a8a8a8', K='#545454', B='#aa5500')
ART = """
GGLGGGGGGGLGGGGG
GGLLGGGGGGLLGGGG
SSGGGGGSSSGGGGGS
SSKGGGGSSSKGGGGS
KKGGGGGKKKGGGGGK
GGGGGGGGGGGGGGGG
BBBBBBBBBBBBBBBB
BBBBBBBBBBBBBBBB
GGLGGGGGGGLGGGGG
GGLLGGGGGGLLGGGG
SSGGGGGSSSGGGGGS
SSKGGGGSSSKGGGGS
KKGGGGGKKKGGGGGK
GGGGGGGGGGGGGGGG
BBBBBBBBBBBBBBBB
BBBBBBBBBBBBBBBB""".split()


def before(d):
    d.new_image('32'); d.key('f'); d.click(d.chip(DARK)); d.click(d.px(16, 16)); d.key('b')


def film(d):
    p = d.px; S = lambda pts, secs=1: d.stroke([p(*q) for q in pts], secs)
    size = lambda n: (d.key('[', 9, .04), n > 1 and d.key(']', n // 2, .08))   # (1, 3, 5 ...)
    d.move(p(16, 12))
    d.say('Grass, walls, water: a game lays one small [tile]{gold} beside the other. Then every edge shows.', box=TOP, tail=False); d.wait(2)
    d.say('VIEW > PATTERN TILE MODE: your 32 x 32 pixels, and eight copies round them.', box=TOP, tail=False); d.menu('view', 'PATTERN TILE'); d.wait(1); d.move(p(16, 16)); d.wheel(False, 7, .15); d.wait(1.4)
    d.say('One blade of grass ... **nine** blades of grass.', box=SIDE, tail=False); d.click(d.chip(GREEN)); S([(9, 14), (9, 9)], .6); S([(10, 14), (12, 11)], .5); d.wait(1.2)
    d.say('Now the trick: a stone *over the edge*. What leaves on the right comes in on the left.', box=SIDE, tail=False); d.click(d.chip(LGREY)); size(5); S([(30, 21), (34, 21)], .9); size(1); d.click(d.chip(GREY)); S([(29, 24), (36, 24)], .8); S([(36, 22), (36, 24)], .5); d.wait(1.6)
    d.say('A path, from the left edge to the right one ...', box=SIDE, tail=False); d.click(d.chip(BROWN)); size(3); S([(0, 3), (12, 2), (22, 5), (31, 6)], 1.4); size(1); d.move(p(16, 26)); d.wait(1)
    d.say('... and there is the *seam*: a step, in every row.', box=SIDE, tail=False)
    with d.near(p(31, 5), 2.6): d.wait(2.4)
    d.say('Undo. The path has to leave where it came in.', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(.4); size(3); S([(0, 3), (12, 2), (22, 4), (31, 3)], 1.4); size(1); d.wait(1.4)
    d.say('A few flowers, not too many: the eye finds what repeats.', box=SIDE, tail=False); d.click(d.chip(PINK)); d.click(p(18, 13)); d.click(p(15, 28)); d.click(d.chip(GREEN)); S([(22, 17), (22, 14)], .4); S([(4, 31), (5, 28)], .4); d.wait(1.2)
    d.say('Tile mode off again. `Ctrl+A` and `Ctrl+B` make the whole tile a *brush*.', box=TOP, tail=False); d.menu('view', 'PATTERN TILE'); d.wait(.6); d.double_click(d.tool('hand')); d.key('b'); d.wait(.4); d.key('ctrl+a'); d.wait(.4); d.key('ctrl+b'); d.wait(1)
    d.say('IMAGE > RESIZE CANVAS: 128 x 128. The brush stays in your hand.', box=SIDE, tail=False); d.menu('image', 'RESIZE CANVAS'); d.wait(1); d.key('ctrl+a'); d.type('128 x 128', 110); d.wait(.6); d.key('Return'); d.wait(1); d.double_click(d.tool('hand')); d.wait(1)
    d.say('A new layer, `F`, and one click: STYLE is BRUSH, so the bucket lays *tiles*.', at=d.tool('fill'), box=SIDE); d.key('ctrl+shift+n'); d.wait(.6); d.key('f'); d.wait(.4); d.click(p(70, 70)); d.wait(2)
    d.say('A whole meadow, and no seam in it.', box=SIDE, tail=False); d.key('b'); d.key('ctrl+b'); d.move(p(124, 124)); d.wait(3)
