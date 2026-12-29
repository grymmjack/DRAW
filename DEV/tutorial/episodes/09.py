"""EP09: undo and redo, the History panel, going back and forth, the one rule; the roof of a house in three colors."""
TITLE = '09 - Undo and the history'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, BROWN = 31, 0, 2, 22, 21, 11, 19
TOP = (380, 84)
SIDE = (1880, 760)  # (below the panels at the right)
LEARN = ['Undo and redo', 'The list of steps', 'Jump back anywhere', 'Steps of one layer', 'Try things out']
NEXT = ['Time-lapse of your picture', 'Start a new picture', 'Actions, record and replay']
COLORS = dict(G='#ffa800', K='#000000')
ART = """
................
....KK..........
...KGK..........
..KGGKKKKKK.....
.KGGGGGGGGGKK...
KGGGGGGGGGGGGK..
.KGGGGGGGGGGGGK.
..KGGKKKKKKGGGK.
...KGK.....KGGGK
....KK......KGGK
............KGGK
...........KGGGK
......KKKKKGGGK.
......KGGGGGGK..
......KKKKKKK...
................""".split()


def before(d):
    d.new_image('128')


def film(d):
    p = d.px
    drag = lambda a, b, **k: d.stroke([p(*a), p(*b)], .7, **k)
    d.move(p(64, 40))
    d.say('Nothing you do in DRAW is final. So try things!', box=TOP, tail=False); d.wait(1.6)
    d.say('First something to undo: a small house, in a few steps.', box=TOP, tail=False)
    with d.fast(1.6):
        d.key('Shift_L+r'); d.click(d.chip(GREEN)); drag((8, 100), (119, 118))
        d.click(d.chip(WHITE)); drag((34, 58), (92, 100))
        d.click(d.chip(BROWN)); drag((68, 76), (80, 100)); d.click(d.chip(BLUE)); drag((42, 68), (56, 82))
        d.key('l'); d.click(d.chip(BLACK)); d.stroke([p(26, 58), p(100, 58)], .6); d.stroke([p(26, 58), p(63, 28)], .6); d.stroke([p(63, 28), p(100, 58)], .6)
    d.wait(.4)
    d.say('`Ctrl+Z` takes back one step ...', box=SIDE, tail=False); d.key('ctrl+z', 5, .5); d.wait(.6)
    d.say('... and `Ctrl+Y` brings it back. Hold them down, and they run.', box=SIDE, tail=False); d.key('ctrl+y', 5, .5); d.wait(.6)

    d.say('All the steps in a list: VIEW > PANELS > [HISTORY]{gold}.', box=(900, 700), tail=False); d.menu('view', 'PANELS', 'HISTORY'); d.wait(1); d.hush()
    d.say('One row for each step, its name and its layer. The bright one is *now*.', at=d.step('LINE', True), box=(1300, 900)); d.wait(1.6)
    d.say('Click a row: the picture is as it was then. What came later is dim, but not lost.', box=(1300, 900), tail=False); d.click(d.step('RECT')); d.wait(1.6)
    d.say('Click the last one: everything is back.', box=(1300, 900), tail=False); d.click(d.step('LINE', True)); d.wait(1)

    d.say('That is good for trying things. A red roof?', box=(1300, 900), tail=False); d.key('f'); d.click(d.chip(RED)); d.click(p(63, 45)); d.wait(1.2)
    d.say('`Ctrl+Z`, and a blue one?', box=(1300, 900), tail=False); d.key('ctrl+z'); d.wait(.3); d.click(d.chip(BLUE)); d.click(p(63, 45)); d.wait(1.2)
    d.say('Or gold? Yes.', box=(1300, 900), tail=False); d.key('ctrl+z'); d.wait(.3); d.click(d.chip(GOLD)); d.click(p(63, 45)); d.wait(1.2)
    d.say('Now the one rule: go back **and draw something**, and the dim rows are gone.', box=(1300, 900), tail=False)
    d.click(d.step('LINE', True)); d.wait(1.2); d.click(d.chip(RED)); d.click(p(63, 45)); d.wait(1.6)

    d.say('[THIS LAYER]{gold} shows only the steps of the layer you are on.', at=d.history_button(4), box=(1300, 900)); d.click(d.history_button(4)); d.wait(1.2); d.click(d.history_button(4)); d.wait(.4)
    d.say('Flips, effects, merged and deleted layers: they are all in this one list, so all of them can be undone.', box=(1300, 900), tail=False); d.wait(2.4)
    d.say('`Ctrl+Z`, `Ctrl+Y`, and a list to jump in. Be brave!', box=(1300, 900), tail=False); d.move(p(112, 80)); d.wait(3)
