"""EP10: the NEW IMAGE window: tiles, sizes with sums, palette, old computers, FIND, a preset of one's own; a Game Boy picture."""
TITLE = '10 - Start a new picture'
TOP = (620, 84)  # over the window
LEARN = ['The NEW IMAGE window', 'Sizes with one click', 'Old computers', 'Find a setting', 'Save your own setup']
NEXT = ['Save, open, never lose it', 'Paint by the rules of a machine', 'Your first animation']
COLORS = dict(K='#081820', D='#346856', L='#88c070', W='#e0f8d0', G='#a8a8a8')
ART = """
...KKKKKKKKKK...
..KGGGGGGGGGGK..
..KGKKKKKKKKGK..
..KGKWWWWWWKGK..
..KGKWLWWLWKGK..
..KGKWDWWDWKGK..
..KGKWWWWWWKGK..
..KGKWLDDLWKGK..
..KGKKKKKKKKGK..
..KGGGGGGGGGGK..
..KGGKGGGGGGGK..
..KGKKKGGGGKGK..
..KGGKGGGKGGGK..
..KGGGGGGGGGGK..
..KGGGKKGKKGGK..
...KKKKKKKKKK...""".split()


def before(d):
    d.new_image('64')


def film(d):
    f = d.field
    d.move((1100, 700)); d.wait(.3)
    d.say('Every picture begins in one window: `Ctrl+N`.', box=(380, 84), tail=False); d.wait(1); d.key('ctrl+n'); d.wait(1.4)
    d.say('Sizes at the *left*, everything about the picture at the *right*.', box=TOP, tail=False); d.wait(1.6)
    d.say('Click a tile, and WIDTH and HEIGHT follow. A **double-click** makes the picture at once.', at=f('TILE2'), box=TOP)
    d.click(f('TILE4')); d.wait(.6); d.click(f('TILE2')); d.wait(.8); d.double_click(f('TILE2')); d.wait(1.6)
    d.say('A size of your own? Type it. Sums work too: `16*6`.', box=TOP, tail=False); d.key('ctrl+n'); d.wait(1.2)
    d.click(f('WIDTH')); d.key('ctrl+a'); d.type('160', 160); d.click(f('HEIGHT')); d.key('ctrl+a'); d.type('16*6', 200); d.wait(.4); d.key('Tab'); d.wait(1)
    d.say('The arrows swap the two. The chain above keeps their shape.', at=f('FLIP'), box=TOP); d.click(f('FLIP')); d.wait(1); d.click(f('FLIP')); d.wait(.6)
    d.say('PALETTE: the colors to start with. The **wheel** goes through them, a click opens the list.', at=f('PALETTE'), box=TOP); d.move(f('PALETTE', .2)); d.wheel(False, 8, .35); d.wait(.6)
    d.say('More than one of # FRAMES makes an animation, and # LAYERS gives you several layers.', at=f('FRAMES'), box=TOP); d.move(f('FRAMES')); d.wait(1.8)

    d.say('And now the best part: [SYSTEMS]{gold}. Old computers and consoles, with their size, their pixels and their colors.', at=f('TAB1'), box=TOP); d.click(f('TAB1')); d.wait(1.6)
    d.say('A Nintendo ...', box=TOP, tail=False); d.click(d.system('NES')); d.wait(1.6)
    d.say('... or a Game Boy: 160 x 144, four greens, a grid of 8 x 8.', box=TOP, tail=False); d.click(d.system('GAME BOY')); d.wait(2)
    d.say('So many settings! Type into [FIND]{gold}, and only those rows stay.', at=f('FIND'), box=TOP); d.click(f('FIND')); d.type('grid', 200); d.wait(2); d.key('ctrl+a'); d.key('BackSpace'); d.wait(.6)
    d.say('You want this again? Give it a name, SAVE, and it is a tile of the USER tab.', at=f('NAME'), box=(560, 900)); d.click(f('NAME')); d.key('ctrl+a'); d.type('MY GAME BOY', 110); d.click(f('SAVE')); d.wait(1); d.click(f('TAB3')); d.wait(1.6)
    d.say('One named `DEFAULT` is what the window opens with.', at=f('NAME'), box=(560, 900)); d.wait(1.8)
    d.say('OK, and there it is, large enough to see.', at=f('OK'), box=TOP); d.click(f('OK')); d.wait(1.6)
    p = d.px
    d.say('Four greens, and off you go.', box=(380, 84), tail=False); d.key('Shift_L+c')
    d.click(d.chip(1)); d.stroke([p(48, 40), p(112, 104)], .8); d.click(d.chip(3)); d.stroke([p(62, 56), p(74, 72)], .5); d.stroke([p(86, 56), p(98, 72)], .5)
    d.key('Shift_L+r'); d.stroke([p(68, 84), p(92, 90)], .5); d.move(p(140, 120)); d.wait(2.4)
