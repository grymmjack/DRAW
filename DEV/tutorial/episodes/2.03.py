"""EP2.03: Smart shapes: ten in one tool; arrow keys while dragging; a small game screen of a panel, a star, a pill, a donut and Pac-Man."""
TITLE = '2.03 - Smart shapes'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, NAVY = 31, 0, 2, 22, 21, 11, 1
TOP = (700, 420)
SIDE = (1880, 760)
LEARN = ['Ten shapes in one tool', 'Stars', 'Rounded boxes and pills', 'Pies and donuts', 'Change while you drag']
NEXT = ['Dice, arrows and solid letters', 'Spray and see-through paint']
COLORS = dict(K='#000000', Y='#ffff55', W='#ffffff', B='#5555ff', R='#ff5555')
ART = """
.......KK.......
.......KK.......
......KYYK......
......KYYK......
.....KYYYYK.....
KKKKKKYYYYKKKKKK
.KYYYYYYYYYYYYK.
..KYYYYYYYYYYK..
...KYYYYYYYYK...
....KYYYYYYK....
...KYYYYYYYYK...
...KYYYKKYYYK...
..KYYKK..KKYYK..
..KKK......KKK..
................
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px; b = d.bar
    def shape(a, c, s=1, button=1, keys=(), carry=None):  # (keys = (key, how often) ..., while the button is down)
        d.move(p(*a)); d.wait(.15); d._button(button, True); d.wait(.1); d.glide([p(*a), p(*c)], s); d.wait(.3)
        for k, n in keys: d.key(k, n, .12 if n > 4 else .3); d.wait(.3)
        if carry: d.hold('space'); d.glide([p(*c), p(*carry)], 1); d.let_go('space')
        d._button(button, False); d.wait(.3)
    d.move(p(64, 40))
    d.say('Stars, pills, pie charts: [SMART SHAPES]{gold} are ten shapes in one tool, and each one can change *while you draw it*.', box=(380, 84), tail=False); d.wait(2)
    d.say('`S` takes the tool. KIND, in Tool Options, has all ten.', at=d.tool('smart-shapes'), box=(380, 420)); d.key('s'); d.wait(1); d.move(b(66)); d.move(b(75), 1.6); d.wait(.6)
    d.say('First the *polygon*. Drag, do not let go, and press `Up`: more sides. `Down`: fewer.', at=b(66), box=TOP); d.click(b(66)); d.click(b(77)); d.click(d.chip(GOLD)); shape((30, 40), (48, 52), keys=(('Up', 3), ('Down', 2))); d.wait(.8)
    d.say('`Left`, and the sides fold in: a **star**!', box=SIDE, tail=False); shape((94, 40), (112, 52), keys=(('Left', 11),)); d.wait(1)
    d.say('FILLED or OUTLINE. The *right* button always draws the other one.', at=b(77), box=TOP); shape((62, 92), (80, 104), button=3); d.wait(1); d.key('ctrl+z', 3, .3); d.wait(.5)

    d.say('Now a menu for a game. A box with round corners: `Up` makes them rounder.', at=b(68), box=TOP); d.click(b(68)); d.click(d.chip(NAVY)); shape((8, 14), (119, 121), keys=(('Up', 4),)); d.wait(.8)
    d.say('The *pill*: `Right` divides it, one part for each button.', at=b(70), box=TOP); d.click(b(70)); d.click(b(76)); d.click(d.chip(WHITE)); shape((18, 94), (109, 112), keys=(('Right', 2),)); d.wait(.8)
    d.say('The *pie*: `Up` cuts slices, `Right` opens a hole. A donut.', at=b(67), box=TOP); d.click(b(67)); d.click(d.chip(GREEN)); shape((36, 66), (48, 78), keys=(('Up', 5), ('Right', 8))); d.wait(.8)
    d.say('And this one ... `Up` opens the mouth.', at=b(71), box=TOP); d.click(b(71)); d.click(b(77)); d.click(d.chip(GOLD)); shape((74, 66), (83, 75), keys=(('Up', 2),)); d.wait(.6)
    d.key('b'); d.click(d.chip(WHITE)); d.key(']', 2, .1)
    for x in (94, 102, 110): d.click(p(x, 66))
    d.say('A star on top, and `Space` to push it to its place before you let go.', box=SIDE, tail=False); d.key('s'); d.click(b(66)); d.click(d.chip(RED)); shape((40, 34), (50, 40), keys=(('Left', 11),), carry=(74, 40)); d.wait(1)
    d.say('Drag, keys, let go. If you forget which key: every option is in Tool Options as well.', box=SIDE, tail=False); d.move(p(112, 86)); d.wait(3)
