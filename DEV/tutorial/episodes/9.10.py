"""EP9.10: BALLDROP.draw.bas, a New Year's show in one code layer: CLOCK, presets, SEED, a message, wind, a script line, only its fireworks behind a castle, the demo with its sound."""
import os, runpy, time
from PIL import Image
TITLE = "9.10 - A New Year's show in one layer"
TOP = (400, 84)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['One number: the clock', 'Presets and seeds', 'Your own words', 'A show in one line', 'Behind your drawing']
NEXT = ['Direct the ball drop', 'Write your own code layer', 'Sound for your animation']
COLORS = dict(N='#101038', P='#5a3ca0', R='#ff5555', G='#ffd23c', W='#ffffff', C='#55ffff', M='#ff55ff', K='#1c1c30', Y='#ffff88', B='#3c50c8')
ART = """
NNNNRNNNNNNNNGNN
NRNNRNNRNNGNNGNN
NNRNRNRNNNNGNNNN
NNNNWNNNNGGNWNGG
RRRWNWRRRNNGNNNN
NNNNWNNNNNGNNGNN
NNRNRNRNNNNNWNNN
NRNNRNNRNNNNWNNN
NNNNRNNNNNNCCCNN
NNNNNNNNNNCWCMCN
NNKKNNNNNNCCMMCN
NNKYKNKKKNNCCCNN
KKKKKNKYKNKKKKKK
KYKYKKKKKKKYYYYK
KKKKKKYKYKKKKKKK
BBPBBBBPBBBBBPBB""".split()
WISH = 'AT 0 TO 3 EVERY 0.15 STAR X 5 TO 95 Y 60 TO 15 SIZE 18 COLOR CYAN'
WHEN = {}


def before(d): d.new_image('128'); d.wait(.6); d.move((2000, 1150))


def scene():
    c = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'castle.py')); im = c['castle']()
    sky = Image.new('RGBA', (320, 200))
    for y in range(200): sky.paste((12 + y // 12, 12 + y // 14, 40 + y // 5, 255), (0, y, 320, y + 1))
    wall = Image.new('RGBA', (320, 200)); px = im.load()
    for y in range(64):
        for x in range(96):
            top = 31 if 22 <= x < 74 else 21
            if y < top or (y < top + 3 and (px[x, y][2] > px[x, y][0] + 25)): px[x, y] = (0, 0, 0, 0)
    big = im.resize((288, 192), Image.NEAREST); wall.paste(big, (16, 8), big)
    ground = Image.new('RGBA', (320, 12), '#1e321e'); wall.paste(ground, (0, 188)); return sky, wall


def play(d):
    with d.cut():  # (DRAW runs the program again for its 240 frames, about a minute: the sheet is empty until then)
        d.key('Escape', 2, .4); d.wait(.3); d.open(d.copy('SAMPLES/CODE-LAYERS/BALLDROP-DEMO.draw')); d.wait(1.5)
        if d._up('.box', 'BOX 1'): d.key('Return')
        d.drawn(300); d.wait(1); d.key('KP_Decimal'); d.wait(.6); d.key('h'); d.key('Home'); d.wait(.5); d.key('space', gap=.1); d.tell('alone')
    d.state('ANIMFS'); t = time.time(); d.wait(30); return t


def sound(d, at, path):
    from film import mix
    return mix([(at(WHEN['demo']) - .2, os.path.join(os.path.dirname(__file__), '../../../SAMPLES/CODE-LAYERS/BALLDROP-DEMO.ogg'), 0, 30, 1, .01, 1)], path)


def high(d):  # LAYER PROPERTIES' upper edge up to 361 (or the places below are wrong); again when the drag did not take
    for _ in range(5):
        y = int(d._lines('LPP')[0][3])
        if 118 < y < 122: return
        d.stroke([(2395, y * d.k - 1), (2395, 361)], .6); d.wait(.9)
    raise SystemExit(f'film: LAYER PROPERTIES starts at {y}')


def film(d):
    o = d.props
    TAB = dict(SHOW=(2168, 620), SCENE=(2295, 620), FIRE=(2415, 620), DRONES=(2190, 662), MORE=(2318, 662))
    JUMP = {'COUNT': (2188, 770), '0:00': (2318, 770), 'FINALE': (2447, 770), 'DRONES': (2253, 832), 'BOOM': (2401, 832)}
    NEW, RESET, FOLD_CITY, FOLD_COUNT = (2478, 940), (2468, 1202), (2140, 720), (2140, 830)
    FOLD_FLY, BOTH = (2140, 830), (2199, 852)
    def preset(n):
        d.click(d.head('PRESET')); d.wait(.9); x, y, w, h = map(int, next(l[2:6] for l in d._lines('LPPX') if l[1] == 'LIST')); d.click(((x + w * .4) * d.k, (y + h * ((n + .5) / 18)) * d.k)); d.wait(2.4)
    def ready():
        with d.cut(): d.drawn()
    def tall(): high(d)
    d.say('`Ctrl+O`, the folder SAMPLES/CODE-LAYERS, ==BALLDROP==`.draw.bas`.', box=TOP, tail=False); d.code('BALLDROP.draw.bas'); d.hush()
    with d.cut(): d.drawn(); tall(); d.click((2320, 1300)); d.move((1950, 1180)); d.wait(1)
    d.say('New Year, in *one* code layer: a city, a ball, a countdown, fireworks. There is no picture in it. A program works out every spark.', at=d.px(230, 60), box=TOP); d.wait(1.6)
    d.say('It has 138 settings, but one idea: the ==CLOCK==. Seconds from midnight. Pull it back, to *before*.', at=o('CLOCK'), box=TOP); d.stroke([o('CLOCK', .03 + .94 * 63 / 180), o('CLOCK', .03 + .94 * 52 / 180)], 1.6); d.wait(2.4)
    d.say('The buttons jump through the evening. `0:00`: the ball is down, a white *flash*.', at=JUMP['0:00'], box=TOP); d.click(JUMP['0:00']); d.wait(2.6)
    d.say('==DRONES== fly after the finale. ==BOOM==, and they are gone.', at=JUMP['DRONES'], box=TOP); d.click(JUMP['DRONES']); d.wait(3.4); d.click(JUMP['BOOM']); d.wait(3.4)
    d.say('Same clock, *same picture*, always. That is why this can be an animation: give the clock a key at the start and one at the end. The film ==Direct the ball drop== does it.', box=TOP, tail=False); d.wait(.8)
    d.say('It has ==presets==, too. DISCO, DRONE PARTY, GOLD GALA, OUTER SPACE.', at=d.head('PRESET'), box=TOP)
    for n in (2, 3, 8, 13): preset(n)
    d.say('==NEW== beside SEED deals the show again: the same evening, other shells.', at=NEW, box=TOP)
    for _ in range(3): d.click(NEW); d.wait(2)
    with d.cut(): d.click(RESET); d.drawn(); d.click(TAB['SCENE']); d.wait(.6); d.click(FOLD_CITY); d.wait(.5)
    d.wait(.3)
    d.say('The tab SCENE. ==MESSAGE== is what stands there at midnight, and `|` starts a new line. Write your own.', at=TAB['SCENE'], box=TOP); d.click(FOLD_COUNT); d.wait(.8); d.click(o('MESSAGE')); d.wait(.3); d.key('ctrl+a'); d.type('HELLO|WORLD', 130); d.key('Return'); d.wait(2.8)
    with d.cut(): d.click(TAB['SHOW']); d.wait(.5); d.click(JUMP['BOOM']); d.drawn(); d.click(TAB['FIRE']); d.wait(.6); d.click(FOLD_CITY); d.wait(.6); d.click(FOLD_FLY); d.wait(.6)
    d.say('FIRE, HOW THEY FLY: ==WIND==. The sparks in the air lean over.', at=o('WIND'), box=TOP); d.pull('WIND', 70, -100, 100, secs=1.6, step=5); d.wait(2)
    d.say('And ==GRAVITY==, less than nothing. They *rise*.', at=o('GRAVITY'), box=TOP); d.pull('GRAVITY', -80, -100, 300, secs=1.6, step=5); d.wait(2.4)
    with d.cut(): d.click(TAB['SHOW']); d.wait(.5); d.click(RESET); d.drawn(); d.click(TAB['MORE']); d.wait(.6)
    d.say('Or write the show *yourself*, a line a shell: when, what, where, which color. This one is a whole volley.', at=o('SCRIPT', fy=.2), box=TOP); d.click(BOTH); d.wait(.6); d.click(o('SCRIPT', fy=.3)); d.wait(.4); d.type(WISH, 45); d.wait(1.2); d.click(TAB['SHOW']); d.wait(3)
    d.hush()
    with d.cut():
        sky, wall = scene(); d.layers(('SKY', sky), ('CASTLE', wall)); d.click(d.layer('SKY')); d.wait(.4); d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.pick_name('SAMPLES/CODE-LAYERS', 'BALLDROP.draw.bas'); d.drawn(); tall(); d.click(JUMP['FINALE']); d.drawn(); d.move((1950, 1180)); d.wait(1)
    d.say('Now a picture of *yours*, a castle at night. BALLDROP is a layer between the sky and the walls, and hides the sky.', at=d.layer('BALLDROP'), box=TOP); d.wait(1.5)
    d.say('==PART==: FIREWORKS. Only they are left, the rest is see-through.', at=o('PART'), box=TOP); d.spin('PART', 'FIREWORKS'); d.wait(3)
    d.say('They go up *behind* the towers. It is New Year at your castle.', at=d.px(160, 60), box=TOP); d.click(JUMP['BOOM']); d.wait(3.4)
    d.say('It can run *without* DRAW, too: open it in QB64-PE, set `$LET STANDALONE = 1`, press `F5`. It counts down to the real midnight, with sound.', box=TOP, tail=False); d.wait(1.6)
    d.say('And here is a whole evening in 30 seconds: `BALLDROP-DEMO.draw`, in the same folder. Turn your sound *on*.', box=TOP, tail=False); d.wait(1.2)
    d.hush(); WHEN['demo'] = play(d)
