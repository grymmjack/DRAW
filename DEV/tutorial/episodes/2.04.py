"""EP2.04: the solid Smart shapes: dice from D4 to D30, turn and tilt, the light, a fat arrow, a bevelled box, letters with depth."""
TITLE = '2.04 - Dice, arrows, solid letters'
WHITE, BLACK, BLUE, RED, GOLD, GREEN = 31, 0, 2, 22, 21, 11
TOP = (1880, 300)
SIDE = (1880, 760)
LEARN = ['Dice from D4 to D30', 'Turn and tilt', 'Move the light', 'Fat arrows', 'Letters with depth']
NEXT = ['Spray and see-through paint', 'Smart shapes']
COLORS = dict(K='#000000', R='#ff5555', D='#a80000', L='#ffa8a8', W='#ffffff')
ART = """
................
.......KK.......
.....KKLLKK.....
...KKLLWWLLKK...
.KKLLLLLLLLLLKK.
.KRKKLLLLLLKKDK.
.KRRRKKLLKKDDDK.
.KRWRRRKKDDDWDK.
.KRRRRRRKDDDDDK.
.KRRRWRRKDWDDDK.
.KRRRRRRKDDDDDK.
.KRWRRRRKDDDWDK.
..KKRRRRKDDDKK..
....KKRRKDKK....
......KKKK......
................""".split()


def before(d):
    d.new_image('128'); d.key('b')


def film(d):
    p = d.px; b = d.bar
    def shape(a, c, s=1.1, button=1, holding=(), tap=()): d.stroke([p(*a), p(*c)], s, button=button, holding=holding, tap=tap)
    d.move(p(64, 40))
    d.say('Four of the smart shapes have *depth*. We make a title picture for a dice game.', box=(380, 84), tail=False); d.key('s'); d.wait(1.8)
    d.say('KIND: the die. A drag makes one of wire.', at=b(72), box=TOP); d.click(b(72)); d.wait(.4); d.click(d.chip(WHITE)); shape((10, 60), (50, 100)); d.wait(.8)
    d.say('The *right* button makes it **solid**, in the background color. So a right-click on a red first.', at=d.chip(RED), box=(380, 1000)); d.click(d.chip(RED), 3); d.wait(.4); shape((66, 60), (106, 100), button=3); d.wait(1); d.key('ctrl+z', 2, .4)
    d.say('Do not let go yet. The keys `4` `6` `8` `0` `1` `2` `3` are D4, D6, D8, D10, D12, D20 and D30.', box=SIDE, tail=False); shape((34, 34), (94, 94), button=3, tap=('4', '8', '0', '1', '2', '3', '6')); d.wait(.8); d.key('ctrl+z'); d.wait(.4)
    d.say('`Left` and `Right` turn it, the *wheel* tilts it.', box=SIDE, tail=False); d.move(p(34, 34)); d._button(3, True); d.glide([p(34, 34), p(94, 94)], 1); d.key('Right', 6, .12); d.key('Left', 3, .12); d.wheel(True, 4, .2); d.wheel(False, 4, .2); d.wait(.4); d._button(3, False); d.wait(.8); d.key('ctrl+z'); d.wait(.4)
    d.say('LIGHT: where it comes from. The faces get other shades.', at=b(106, .5), box=TOP); d.stroke([b(106, .5), b(106, .2)], .8); d.wait(.4); shape((34, 34), (94, 94), button=3); d.wait(1.2); d.key('ctrl+z'); d.wait(.4)

    d.say('So, the picture. A D6, a D20 and a D12, each in its color.', box=SIDE, tail=False)
    for c, a, e, k in ((RED, (6, 62), (42, 98), '6'), (BLUE, (46, 62), (82, 98), '2'), (GREEN, (86, 62), (122, 98), '1')): d.click(d.chip(c), 3); shape(a, e, .9, button=3, tap=(k,)); d.wait(.2)
    d.wait(.8)
    d.say('Letters can be solid, too. Press, type the word, and drag it large.', at=b(75), box=TOP); d.click(b(75)); d.click(d.chip(GOLD), 3); d.move(p(18, 14)); d.click(p(18, 14), 3); d.wait(1); d.key('ctrl+a'); d.type('DICE', 160); d.wait(.4); d.key('Return'); d.wait(.8); shape((18, 14), (110, 50), 1.4, button=3, tap=('Up', 'Up')); d.wait(1)
    d.say('The arrow: `Up` makes the stem fat, `Right` the head long.', at=b(74), box=TOP); d.click(b(74)); d.click(d.chip(WHITE)); shape((14, 112), (54, 112), tap=('Up', 'Up', 'Right', 'Right')); d.wait(.8)
    d.say('And a box with cut corners, for a button.', at=b(73), box=TOP); d.click(b(73)); shape((66, 104), (116, 120), tap=('Up', 'Up', 'Right')); d.wait(.8)
    d.say('Right button: solid. Keys: change it. Then let go.', box=SIDE, tail=False); d.move(p(120, 56)); d.wait(3)
