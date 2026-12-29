"""EP2.10: rulers, a guide pulled out of one, moved and thrown away, equal parts, places by number, panels of a comic page on guides."""
TITLE = '2.10 - Guides and rulers'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, NAVY, PALE = 31, 0, 2, 22, 21, 11, 1, 4
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Show the rulers', 'Pull out a guide', 'Equal parts', 'Shapes that snap', 'Lock and hide them']
NEXT = ['Symmetry and mandalas', 'Snapping and clean angles']
COLORS = dict(K='#000000', W='#ffffff', C='#55ffff', R='#ff5555', Y='#ffff55')
ART = """
KKKKKKKKKKKKKKKK
KWWWWWWKKWWWWWWK
KWWYYWWKKWWWWWWK
KWWYYWWKKWRRRRWK
KWWWWWWKKWRWWRWK
KWWWWWWKKWRRRRWK
KCCCCCCKKWWWWWWK
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK
KWWWWWWWWWWWWWWK
KWWWWWWWYWWWWWWK
KWRWWWWYYYWWWWWK
KWWRWWYYYYYWWWWK
KWWWRYYYYYYYWWWK
KCCCCCCCCCCCCCCK
KKKKKKKKKKKKKKKK""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px; G = lambda row: d.menu('view', 'GUIDES + RULERS', row)
    def pull(side, to, secs=1.2):  # out of the ruler at the left / top
        x, y = map(int, d.state('RULER')[:2]); k = d.k; d.stroke([((x + 5) * k, (y + 70) * k) if side == 'left' else ((x + 70) * k, (y + 5) * k), p(*to)], secs)
    def ask(row, words): G(row); d.wait(.8); d.key('ctrl+a'); d.type(words, 110); d.wait(.6); d.key('Return'); d.wait(1)
    d.move(p(64, 50))
    d.say('A comic page: boxes, all in line, with the same gap between them. By eye that takes an hour.', box=TOP, tail=False); d.wait(1.8)
    d.say('VIEW > GUIDES + RULERS > RULERS: one at the top, one at the left. They count pixels.', box=TOP, tail=False); G('RULERS'); d.wait(1.6)
    d.say('Drag a [GUIDE]{gold} out of a ruler. It is a help line: nobody but you will ever see it.', box=SIDE, tail=False); pull('left', (40, 60)); d.wait(.6); pull('top', (60, 30)); d.wait(1)
    d.say('The *Move* tool takes a guide elsewhere ...', box=SIDE, tail=False); d.key('v'); d.stroke([p(39.5, 90), p(80, 90)], 1); d.wait(.8)
    d.say('... and back onto the ruler, when you do not need it any more.', box=SIDE, tail=False); x, y = map(int, d.state('RULER')[:2]); d.stroke([p(79.5, 90), ((x + 4) * d.k, p(0, 90)[1])], 1); d.wait(1)
    d.say('AT EQUAL PARTS divides the canvas for you: `4 x 4`.', box=TOP, tail=False); ask('AT EQUAL', '4 x 4'); d.wait(1.2)
    d.say('Or say the places. For our page: a margin, two boxes, a gap in the middle.', box=TOP, tail=False); G('DELETE ALL'); d.wait(.6); ask('NEW GUIDE', 'x 6, 61, 67, 122, y 6, y 61, y 67, y 122'); d.wait(1.2)

    d.say('`Shift+R`. Drag from *about* here to *about* there: the box jumps to the guides.', box=SIDE, tail=False); d.key('Shift_L+r'); d.click(d.chip(WHITE)); d.stroke([p(7, 7), p(59, 59)], 1.2); d.wait(.8)
    d.stroke([p(68, 7), p(120, 60)], .9); d.wait(.3); d.stroke([p(7, 68), p(120, 120)], .9); d.wait(1)
    d.say('Two small ones and a wide one. Not one pixel off.', box=SIDE, tail=False); d.wait(1.6)
    d.say('LOCK GUIDES, and none of them moves by accident.', box=TOP, tail=False); G('LOCK GUIDES'); d.wait(1)
    d.say('The *Brush* never snaps to guides. Your hand stays free.', box=SIDE, tail=False); d.key('b'); d.key(']', 1); d.click(d.chip(BLUE)); d.stroke([p(12 + i * 2, 50 + [0, -2, -3, -2, 0, 2, 3, 2][i % 8]) for i in range(23)], 1); d.key('Shift_L+c'); d.click(d.chip(GOLD)); d.stroke([p(26, 18), p(40, 32)], .7)
    d.click(d.chip(RED)); d.stroke([p(82, 22), p(106, 46)], .7); d.key('b'); d.click(d.chip(NAVY)); d.stroke([p(14, 110), p(40, 92), p(58, 104), p(84, 78), p(114, 110)], 1.2); d.wait(1)
    d.say('SHOW GUIDES hides them, and RULERS as well. Your `.draw` file remembers them all.', box=TOP, tail=False); G('SHOW GUIDES'); d.wait(.6); G('RULERS'); d.wait(1.6)
    d.say('Lines you do not draw make the ones you draw better.', box=SIDE, tail=False); d.move(p(110, 90)); d.wait(3)
