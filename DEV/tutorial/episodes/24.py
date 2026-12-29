"""EP24: the command palette, its keys, first letters, a command without a key, the cheat sheet, menus by keyboard, menus that stay."""
TITLE = '24 - Find any command'
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Type instead of search', 'See the key for it', 'Menus by keyboard', 'Several switches at once']
NEXT = ['Ten tips that save time', 'The next playlist: Drawing in detail']
COLORS = dict(K='#000000', W='#ffffff', G='#a8a8a8', Y='#ffff55')
ART = """
................
.KKKKKKKKKKKKKK.
.KGGGGGGGGGGGGK.
.KWWWWWWWWWWWWK.
.KWWWWKKKKWWWWK.
.KWWWKKWWKKWWWK.
.KWWWKKWWKKWWWK.
.KWWWWWWWKKWWWK.
.KWWWWWKKKWWWWK.
.KWWWWWKKWWWWWK.
.KWWWWWWWWWWWWK.
.KWWWWWKKWWWWWK.
.KGWWWWWWWWWWGK.
.KGGGGGGGGGGGGK.
.KKKKKKKKKKKKKK.
................""".split()


def before(d):
    d.open_one('SAMPLES/Ship.png'); d.fit()


def ask(d, words, gap=170):
    d.key('question'); d.wait(.8); d.type(words, gap); d.wait(1.6)


def film(d):
    p = d.px
    d.move(p(50, 45))
    d.say('DRAW can do more than a thousand things. Nobody knows where they all are. You do not have to.', box=TOP, tail=False); d.wait(2.2)
    d.say('`?` opens the [COMMAND PALETTE]{gold}. Type what you want: *flip*.', box=TOP, tail=False); ask(d, 'flip')
    d.say('Everything with that word. At the right is its key, for the next time.', box=TOP, tail=False); d.wait(2)
    d.say('The marked one runs with `Enter`. `Up` and `Down` mark another.', box=TOP, tail=False); d.key('Down', 2, .5); d.key('Up', 2, .5); d.wait(.6); d.key('Return'); d.wait(1.6)
    d.say('The first letters are enough: `fcv` is *Flip Canvas Vertical*.', box=TOP, tail=False); ask(d, 'fcv', 300); d.key('Return'); d.wait(1.6)
    d.say('It finds what has no key and no button, too: *posterize*.', box=TOP, tail=False); ask(d, 'posterize'); d.key('Return'); d.wait(2.4)
    d.key('Return'); d.wait(1.4)
    d.say('Three commands, not one button. And `Ctrl+Z` works as always.', box=SIDE, tail=False); d.key('ctrl+z', 3, .8); d.wait(.8)

    d.say('Do you like to read? HELP > CHEAT SHEET has all of them, with their keys.', box=TOP, tail=False); d.menu('help', 'CHEAT SHEET'); d.wait(1.4); d.wheel(False, 12, .22); d.wait(1.2); d.key('Escape'); d.wait(.8)
    d.say('Tap `Alt`, and the menus work with the keyboard: arrows, letters, `Enter`, `Esc`.', box=SIDE, tail=False); d.key('Alt_L'); d.wait(.8); d.key('Right', 3, .6); d.key('Down', 4, .4); d.wait(.8); d.key('Escape', 2, .4); d.wait(.6)
    d.say('A switch in a menu has a box. Click the box, and the menu stays open for the next one.', box=SIDE, tail=False); d.menu('view'); d.wait(1)
    for n in ('GRID', 'SMART GUIDES'): d.click(d.box(n)); d.wait(1)
    for n in ('GRID', 'SMART GUIDES'): d.click(d.box(n)); d.wait(.5)
    d.hush(); d.key('Escape', 2, .3); d.wait(.6)
    d.say('Forgot everything? One key is enough: `?`.', box=SIDE, tail=False); d.move(p(90, 50)); d.wait(3)
