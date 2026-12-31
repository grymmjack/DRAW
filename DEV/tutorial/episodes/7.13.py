"""EP7.13: BALLDROP on the X-sheet: 80 frames, CLOCK keyed at both ends, the ball swells as it lands (eases), LIGHTS switch, GLOW, a freeze with two equal keys, its own soundtrack."""
import os, shutil, time
TITLE = '7.13 - Direct the ball drop'
TOP = (380, 84)
SIDE = (1640, 1000)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../..')
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['Time is a lane', 'A landing with a swing', 'Lights that switch', 'Stop the fireworks', 'Sound that fits']
NEXT = ["A New Year's show in one layer", 'Sound for your animation', 'Save it as a GIF']
COLORS = dict(N='#101038', P='#8c50dc', C='#55ffff', W='#ffffff', M='#ff55ff', K='#1c1c30', Y='#ffe678', G='#5a5a78', R='#ff5555', L='#50e6a0')
ART = """
NNNNNNNGNNNNNNNN
NNNNNNNGNNNNNNNN
NNYNNNNGNNNNYNNN
NNNNNNCCCNNNNNNN
NNNNNCWCMCNNNNNN
NNNNNCCMMCNNNRNN
NNNNNCMMCCNNRRRN
NNNNNNCCCNNNNRNN
NNNNNNNGNNNNNNNN
NKKKKNKKKNKKKKNN
NKYKKKKYKKKYKKKN
KKKKKKKKKKKKKKKK
GGGGGGGGGGGGGGGG
LNNNNNPNNNNNNNLN
NLLNPPNPPNNLLLNN
NNNLNNNNNPPNNNNN""".split()
N = 'BALLDROP'
WHEN = {}


def before(d):
    at = os.path.join(d.home, 'show'); os.makedirs(at, exist_ok=True)
    for f in ('BALLDROP.draw.bas', 'BALLDROP.html', 'BALLDROP.css', 'DRAW-LAYER.BM'): shutil.copy(os.path.join(ROOT, 'SAMPLES/CODE-LAYERS', f), at)
    d.new_image('128'); d.wait(.6); d.move((2000, 1150))


def high(d):  # LAYER PROPERTIES' upper edge up to 361 (or the places below are wrong); again when the drag did not take
    for _ in range(5):
        y = int(d._lines('LPP')[0][3])
        if 118 < y < 122: return
        d.stroke([(2395, y * d.k - 1), (2395, 361)], .6); d.wait(.9)
    raise SystemExit(f'film: LAYER PROPERTIES starts at {y}')


def film(d):
    o, x = d.props, d.xcell; L = {'CLOCK': 1000}  # (its first lane)
    rows = lambda: [p for p in d._lines('ANIMXSLN') if p[1] == d._slot(N)]
    TAB = dict(SHOW=(2168, 620), SCENE=(2295, 620), MORE=(2213, 697))
    def frame(f): d.click(x('#', f)); d.wait(.5)
    def to(n, v, lo, hi, step=1, secs=.9):  # (a slider to v, the wheel does the last steps)
        f = lambda k: o(n, .03 + .94 * (k - lo) / (hi - lo)); d.stroke([f(float(d.value(n))), f(v)], secs); d.wait(.5)
        for _ in range(6):
            c = round((v - float(d.value(n))) / step)
            if not c: break
            d.wheel(c > 0, abs(c), .04); d.wait(.8)
        if abs(float(d.value(n)) - v) > 1e-6: raise SystemExit(f'film: {n} is {d.value(n)}, not {v}')
    def lane(n):  # a click on its diamond, and which lane that made
        have = {p[2] for p in rows()}; d.click(d.diamond(n)); d.wait(.9); L[n] = int(next(p[2] for p in rows() if p[2] not in have))
    at = lambda n, f: d.xlane(N, L[n], f)
    def lights(up, want):
        d.move(o('LIGHTS')); d.wait(.4); d.wheel(up, 1); d.wait(1.4)
        if d.value('LIGHTS') != want: raise SystemExit(f"film: LIGHTS is {d.value('LIGHTS')}, not {want}")
    def redraw():
        d.hush()
        with d.cut(): d.drawn(120)
    def play(s): d.key('KP_End'); d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('A New Year of eight seconds. FILE > NEW ANIMATION, `320x200 80 @10`: 80 frames, ten a second.', box=TOP, tail=False); d.menu('file', 'NEW ANIMATION'); d.wait(1); d._dont_save(); d.wait(.4); d.key('ctrl+a'); d.type('320x200 80 @10', 60); d.wait(.6); d.key('Return'); d.wait(1.6)
    d.say('LAYER > NEW LAYER OF KIND > NEW CODE LAYER: ==BALLDROP==`.draw.bas`.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.pick_name(d.home + '/show', 'BALLDROP.draw.bas'); d.hush()
    with d.cut():
        d.drawn(); d.key('KP_Insert') if d.state('ANIMLB')[0] == '0' else None; d.wait(1); d.key('KP_Up') if d.state('ANIMXS')[1] == '0' else None; d.wait(.6)
        high(d); d.taller(5); d.stroke([(625, 111), (455, 111)], .4); d.wait(.5); d.key('KP_End'); d.move((2000, 1300)); d.wait(.6)
    d.say('Frame 1. The ==CLOCK== is seconds from midnight: 3 *before*. A click on its ==diamond== makes that a key.', at=d.diamond('CLOCK'), box=SIDE); to('CLOCK', -3, -60, 120, .05, 1.3); d.click(d.diamond('CLOCK')); d.wait(1)
    d.say('The last frame, `9` on the number pad. 79 tenths of a second later: 4.9. It makes its key by itself.', at=o('CLOCK'), box=SIDE); d.key('KP_Prior'); d.wait(.7); to('CLOCK', 4.9, -60, 120, .05, 1.3); redraw()
    d.say('DRAW ran the program once for *each* frame. Two keys, and it is New Year.', box=SIDE, tail=False); play(8.2)
    d.say('The arrow before the layer opens its ==lanes==. CLOCK is a straight line: time runs evenly. Leave it like that.', at=d.xname(N, 'arrow'), box=SIDE); d.click(d.xname(N, 'arrow')); d.wait(1.4)
    d.say('The big moment is frame 31, midnight. The tab SCENE, ==BALL==: SIZE, a key on frame 28, just before it.', at=TAB['SCENE'], box=SIDE); d.click(TAB['SCENE']); d.wait(.7); d.click((2190, 728)); d.wait(.5); d.click((2190, 786)); d.wait(.7); frame(28); lane('BALLSIZE')
    d.say('Frame 34: 28. Frame 47: 16 again. The ball swells as it lands.', at=o('BALLSIZE'), box=SIDE); frame(34); to('BALLSIZE', 28, 4, 60); frame(47); to('BALLSIZE', 16, 4, 60)
    d.say('A right-click on a key has its ==ease==. EASE OUT on 28: quick, then soft. EASE IN-OUT on 34. The line *bends*.', at=at('BALLSIZE', 28), box=SIDE); d.xkey(N, L['BALLSIZE'], 28, menu='EASE_OUT'); d.xkey(N, L['BALLSIZE'], 34, menu='EASE_BOTH'); d.wait(.8)
    d.say('==LIGHTS== is a list, so it cannot be half way. SPIRAL on frame 1; on 31 RAINBOW. Its lane has the *names*.', at=o('LIGHTS'), box=SIDE); frame(1); lights(False, 'SPIRAL'); lane('LIGHTS'); frame(31); lights(True, 'RAINBOW')
    frame(1); d.seek('GLOW'); d.wait(.4)
    d.say('==GLOW==: 20 on frame 1. The others you can type in the lane: double-click for a key, once more for its number. 180 on 31, 60 on 60.', at=o('GLOW'), box=SIDE); to('GLOW', 20, 0, 200, 5); lane('GLOW'); d.xkey(N, L['GLOW'], 31, 180); d.xkey(N, L['GLOW'], 60, 60); redraw()
    d.say('It builds up, it lands, it calms down.', box=SIDE, tail=False); play(8.2)
    d.say('Now a trick with time. CLOCK: 1 on frame 41, and 1 again on frame 61. Two equal keys, and time stands *still*.', at=at('CLOCK', 41), box=SIDE); d.xkey(N, L['CLOCK'], 41, 1); d.xkey(N, L['CLOCK'], 61, 1); redraw()
    d.say('Every spark hangs in the air. Then it goes on, faster.', at=at('CLOCK', 51), box=SIDE); frame(28); d.key('KP_Enter'); d.wait(4.6); d.key('KP_Enter'); d.wait(.4)
    d.say('But sound needs *real* time. `Ctrl+Z`, until the line is straight again.', at=at('CLOCK', 51), box=SIDE)
    for _ in range(6):
        if len(next(p for p in rows() if p[2] == str(L['CLOCK']))) <= 9: break
        d.key('ctrl+z'); d.wait(.9)
    d.hush()
    with d.cut(): d.drawn(120); d.key('KP_End'); d.move((2154, 1227)); d.wheel(True, 12, .08); d.wait(.6)
    d.say('The tab MORE, SOUND: ==SAVE THE SOUNDTRACK==. FROM -3, as the clock on frame 1. SECONDS: 8. The program *works out* every boom.', at=TAB['MORE'], box=SIDE); d.click(TAB['MORE']); d.wait(.8); d.click((2190, 767)); d.wait(.8); d.click(o('WAVON')); d.wait(1)
    for n, v in (('WAVFROM', '-3'), ('WAVLEN', '8')): d.click(o(n)); d.wait(.3); d.key('ctrl+a'); d.type(v, 140); d.key('Return'); d.wait(.6)
    redraw(); wav = d.home + '/show/BALLDROP.wav'
    d.say('`BALLDROP.wav` lies beside the program now. Untick it, or it is written again with every change.', at=o('WAVON'), box=SIDE); d.click(o('WAVON')); d.wait(1.4); redraw()
    import wave; secs = wave.open(wav).getnframes() / wave.open(wav).getframerate()
    if abs(secs - 8) > .1: raise SystemExit(f'film: BALLDROP.wav has {secs} seconds')
    shutil.copy(wav, d.home + '/sound.keep')
    d.say('ANIM > ==SOUNDTRACK==, and that file. Look at its wave: the big bang is on frame 31.', at=x('SOUND', 31), box=SIDE); d.menu('anim', 'SOUNDTRACK'); d.wait(.6); d.pick_name(d.home + '/show', 'BALLDROP.wav'); d.wait(1.6); d.move(x('SOUND', 31)); d.wait(2)
    d.say('Four lanes, ten keys and a sound. `.` on the number pad shows it on the whole screen. Turn yours *up*.', box=SIDE, tail=False); d.wait(1.2); d.hush()
    with d.cut(): d.key('KP_End'); d.key('KP_Decimal'); d.wait(.8); d.key('h'); d.key('Home'); d.wait(.5); d.key('space', gap=.1)
    WHEN['show'] = time.time(); d.wait(16.2); d.key('Escape'); d.wait(.4)


def sound(d, at, path):
    from film import mix
    t = at(WHEN["show"]) - .3; return mix([(t + i * 8, d.home + '/sound.keep', 0, 8, 1, .01, .3) for i in (0, 1)], path)
