"""EP9.01: VAPORWAVE.draw.bas opened: sliders, presets, RANDOM, words in chrome, a car painted on a layer over it, TURN IT INTO > PIXELS."""
import os
TITLE = '9.01 - Code layers, a first look'
TOP = (380, 84)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['A layer that draws', 'Move its sliders', 'Presets and RANDOM', 'Paint over it', 'Make it pixels']
NEXT = ['A code layer that moves', 'Write your own code layer', 'Shader layers, backgrounds that move']
CAR = (0, 1, 23, 0, 24, 31)  # roof, window, body, tires, lights, plate
PRESETS = (False, False, False, False, True)
COLORS = dict(N='#281450', P='#78288c', R='#ff5078', O='#ffa03c', Y='#ffe678', K='#140a28', M='#ff50c8', C='#2ae8ff', W='#ff3040')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNN
PPPPPPYYYYPPPPPP
PPPPYYYYYYYYPPPP
PPPYYYYYYYYYYPPP
PPPOOOOOOOOOOPPP
RCRRRRRRRRRRRCRR
CKCROOOOOOOOCKCR
KKKCRRRRRRRCKKKC
MMMMMMMMMMMMMMMM
KKKMKKKKKKKKMKKK
MMMMKCCCCCCKMMMM
KKMKWKKKKKKWKMKK
MMMKKKKKKKKKKMMM
KMKKKKKMMKKKKKMK
MMMMMMMMMMMMMMMM""".split()


def before(d): d.new_image('128'); d.wait(.6); d.move((2000, 1150))


def film(d):
    p, o = d.px, d.props
    d.say('`Ctrl+O`, the folder SAMPLES/CODE-LAYERS, `VAPORWAVE.draw.bas`.', box=TOP, tail=False); d.code('VAPORWAVE.draw.bas'); d.hush()
    with d.cut(): d.drawn(); d.wait(1)
    d.say('Nobody painted this. A small *program* draws it, and DRAW shows what it draws: a ==code layer==.', at=p(160, 60), box=TOP); d.wait(1.4)
    d.say('You need not read a line of it. LAYER PROPERTIES has its settings: a bigger sun.', at=o('SUNSIZE'), box=TOP); d.slide('SUNSIZE', 52, 10, 80); d.wait(1.5)
    d.say('LAND: more palms, and lower hills.', at=d.tab(1), box=TOP); d.click(d.tab(1)); d.wait(.7); d.slide('PALMS', 6, 0, 8); d.wait(1); d.slide('HILLH', 16, 5, 80); d.wait(1.5)
    d.say('Somebody has tried it before you: the ==presets==. The wheel goes through them.', at=d.head('PRESET'), box=TOP); d.move(d.head('PRESET')); d.wait(.4)
    for up in PRESETS: d.wheel(up, 1); d.wait(1.5)
    d.say('==RANDOM==: pull it down, for a little of it. GO, and GO again. It was better before? `Ctrl+Z`.', at=d.head('GO'), box=TOP); d.stroke([d.head('AMOUNT'), d.head('AMOUNT', .22)], .8); d.wait(.4)
    for _ in range(3): d.click(d.head('GO')); d.wait(1.6)
    d.key('ctrl+z', 3, .9); d.wait(1.2)
    d.say('FX has a line for a word. In *chrome*, as it should be.', at=d.tab(3), box=TOP); d.click(d.tab(3)); d.wait(.7); d.click(o('TEXT')); d.wait(.3); d.key('ctrl+a'); d.type('DRIVE', 110); d.key('Return'); d.wait(1.8); d.click(d.layer('VAPORWAVE')); d.wait(.4)
    d.say('Can you paint on it? `B`, a stroke: ==no==. The program would only draw over it. The status bar tells you.', at=d.layer('VAPORWAVE'), box=TOP); d.key('b'); d.wait(.4); d.click(d.chip(30)); d.stroke([p(90, 150), p(150, 160)], .5); d.wait(2)
    d.say('Paint *above* it: `Ctrl+Shift+N`, and `Shift+R` for filled boxes. A car.', box=TOP, tail=False); d.key('ctrl+shift+n'); d.wait(.6); d.key('shift+r'); d.wait(.4)
    for c, x0, y0, x1, y1 in ((CAR[0], 138, 148, 182, 160), (CAR[1], 142, 151, 178, 159), (CAR[2], 126, 160, 194, 178), (CAR[3], 130, 178, 142, 185), (CAR[3], 178, 178, 190, 185), (CAR[4], 129, 164, 145, 169), (CAR[4], 175, 164, 191, 169), (CAR[5], 152, 168, 168, 174)): d.click(d.chip(c)); d.stroke([p(x0, y0), p(x1, y1)], .35); d.wait(.15)
    d.wait(.8)
    d.say('The program and your car do not know of each other. Pull the sun up, and the car stays.', at=d.layer('VAPORWAVE'), box=TOP); d.click(d.layer('VAPORWAVE')); d.wait(.9); d.click(d.tab(0)); d.wait(.7); d.slide('RISE', 105, 0, 150, step=5); d.wait(1.8)
    d.say('Done? Right-click its row, TURN IT INTO > ==PIXELS==. Now it is a picture like any other, and you can paint on it.', at=d.layer('VAPORWAVE'), box=TOP); d.right_click(d.layer('VAPORWAVE')); d.wait(1); d.pop(0, 133); d.pop(1, 101); d.wait(1.4)
    d.key('b'); d.wait(.3); d.click(d.chip(31)); [(d.stroke([p(x - 9, y + 3), p(x, y - 3), p(x + 9, y + 3)], .35), d.wait(.2)) for x, y in ((60, 60), (84, 48), (246, 66))]; d.wait(1.6)
    d.say("A code layer in somebody *else*'s picture asks first: ==RUN== or NOT NOW. It is a program, after all.", box=TOP, tail=False); d.wait(1.2)
