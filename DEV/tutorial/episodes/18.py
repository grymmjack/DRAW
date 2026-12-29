"""EP18: the palette list, a random one, Lospec, a palette from a picture, REMAP TO PALETTE with a match by hand and a dither."""
TITLE = '18 - Choose a palette'
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['67 palettes inside', 'Palettes from Lospec', 'A palette from a picture', 'Recolor a whole picture', 'Your own match']
NEXT = ['Grid and snap', 'Your first game character']
COLORS = dict(K='#000000', R='#ff5555', O='#ffa800', Y='#ffff55', G='#00a800', B='#5555ff', P='#a800a8', W='#ffffff', T='#a85400')
ART = """
................
.....KKKKKK.....
...KKTTTTTTKK...
..KTTRRTTOOTTK..
.KTTTRRTTOOTTTK.
.KTTTTTTTTTTTTK.
KTTPPTTTTTTYYTTK
KTTPPTTTTTTYYTTK
KTTTTTTTTTTTTTTK
KTTBBTTTTKKKTTTK
.KTBBTTTKKKKKTK.
.KTTTTGGKK..KK..
..KTTTGGTK......
...KKTTTTTK.....
.....KKKKK......
................""".split()


def before(d):
    d.open_one('SAMPLES/Ship.png'); d.fit()


def pick(d, letter, times=1):
    d.click(d.palette_name()); d.wait(.9)
    for _ in range(times): d.key(letter); d.wait(.4)
    d.key('Return'); d.wait(.8)


def remap(d):
    d.menu('palette', 'REMAP TO'); d.wait(1.8); d.click(d.win('OK')); d.wait(1.8)


def film(d):
    p = d.px
    d.move(p(50, 45))
    d.say('A palette is the box of colors you paint with. DRAW brings 67 of them.', box=TOP, tail=False); d.wait(1.6)
    d.say('Click its name, and here they all are.', at=d.palette_name(), box=(1180, 1000)); d.click(d.palette_name()); d.wait(1.2)
    d.say('A letter jumps: `G`, and we are at GAMEBOY. `Enter` takes it.', box=SIDE, tail=False); d.key('g'); d.wait(1.2); d.key('Return'); d.wait(1.2)
    d.say('Four greens in the strip. The *picture* keeps its colors: only what you paint next is new.', at=d.chip(1), box=(420, 1000)); d.wait(2)
    d.say('No idea which one? `Ctrl+Alt+R` surprises you.', at=d.chip(4), box=(420, 1000)); d.key('ctrl+alt+r', 4, 1.1); d.wait(.6)

    d.say('Thousands more are on **Lospec**, and DRAW can fetch them: PALETTE > LOAD FROM LOSPEC.', box=TOP, tail=False); d.menu('palette', 'LOAD FROM LOSPEC'); d.wait(1)
    d.say('Type a word, and `Enter`. A click on a name shows its colors.', box=TOP, tail=False); d.type('sunset'); d.key('Return'); d.wait(3); d.click(d.win('R_1')); d.wait(1.6); d.click(d.win('R_2')); d.wait(1.6)
    d.say('DOWNLOAD, and it is your palette *right away*.', at=d.win('OK'), box=TOP); d.click(d.win('OK')); d.wait(2.4); d.click(d.win('CANCEL')); d.wait(1)

    d.say('You like the colors of a picture? PALETTE > CREATE FROM IMAGE.', box=TOP, tail=False); d.menu('palette', 'CREATE'); d.wait(1.6)
    d.say('MAX COLORS says how many you want: 16. The window shows what you get.', at=d.win('N_MAX'), box=TOP); d.click(d.win('N_MAX', fx=.2)); d.key('ctrl+a'); d.type('16'); d.key('Tab'); d.wait(1.6); d.key('Return'); d.wait(1)
    d.say('Now the ship\'s own colors are in the strip.', at=d.chip(6), box=(420, 1000)); d.wait(1.2)

    d.say('And the other way: a new palette for the *picture*. Take GAMEBOY again ...', box=SIDE, tail=False); d.wait(.6); pick(d, 'g')
    d.say('... and PALETTE > REMAP TO PALETTE. Every color goes to the nearest of the four.', box=TOP, tail=False); d.menu('palette', 'REMAP TO'); d.wait(2.6)
    d.say('The list says which color goes where. Point at one, and its pixels light up.', at=d.win('ROW0'), box=TOP)
    for i in (0, 2, 4): d.move(d.win(f'ROW{i}')); d.wait(1)
    d.say('Not what you want? Drag another color on it.', box=TOP, tail=False); d.stroke([d.win('CHIP0'), d.win('ROW0')], 1.2); d.wait(1.6)
    d.say('`Ctrl+Z` takes the match back.', box=TOP, tail=False); d.key('ctrl+z'); d.wait(1)
    d.say('OK, and the ship flies on a Game Boy.', at=d.win('OK'), box=TOP); d.click(d.win('OK')); d.wait(2)

    d.say('One `Ctrl+Z`, and it is as it was. So try the next: C=64 ...', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(1); pick(d, 'c', 2); remap(d)
    d.say('... or PICO-8.', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(.6); pick(d, 'p', 2); remap(d)
    d.say('One picture, many faces. The palette makes the mood.', box=SIDE, tail=False); d.move(p(90, 50)); d.wait(3)
