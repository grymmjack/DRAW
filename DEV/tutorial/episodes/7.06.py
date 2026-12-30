"""EP7.06: a scene on the X-sheet: VAPORWAVE with lanes for its settings: RISE, STARS, SKY, TEXTSIZE, HILLH; eases, names that switch, a box of keys copied to the beat."""
import os
TITLE = '7.06 - Direct a scene on the X-sheet'
TOP = (380, 84)
SIDE = (1640, 1000)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['A lane per setting', 'Drag the curve', 'Slow in, slow out', 'Skies that switch', 'Copy keys to a beat']
NEXT = ['Record with your tools', 'Keys on a code layer', 'Save it as a GIF']
COLORS = dict(N='#281450', P='#78288c', R='#ff5078', O='#ffa03c', Y='#ffe678', K='#140a28', M='#ff50c8', C='#50e6ff', W='#ffffff')
ART = """
NNNNNNNNNNNNNNNN
NWNNNNNNNNNNNWNN
NNNNNYYYYYYNNNNN
NNNNYYYYYYYYNNNN
NNNYYYYYYYYYYNNN
NNNOOOOOOOOOONNN
NNKKOOOOOOOOKKNN
NKKKKRRRRRRKKKKN
KKKKKKRRRRKKKKKK
MMMMMMMMMMMMMMMM
CNNNNNNNNNNNNNNN
CCCCWNNNNNNNNNNN
NNNNCCCCWNNNNNNN
NNNNNNNNCCCCWNNN
NNNNNNNNNNNNCCCC
NNNNNNNNNNNNNNNN""".split()


def names(d): return [l[5:].split('=')[0].strip() for l in open(d.dump, encoding='latin-1') if l.startswith('LPPV ') and '=#' not in l and l[5:9] != 'TEXT' or l.startswith(('LPPV TEXTSIZE', 'LPPV TEXTY'))]


CHOICE = 31400  # (XL_V_CHOICE)


class Lanes:
    """The lanes of the code layer: + LANE by the setting's name, keys, eases."""
    N = 'VAPORWAVE'
    def __init__(s, d): s.d, s.L = d, {}
    def rows(s): return [p for p in s.d._lines('ANIMXSLN') if p[1] == s.d._slot(s.N)]
    def add(s, name, f):
        d = s.d; d.click(d.xcell('#', f)); d.wait(.5); have = {p[2] for p in s.rows()}; i = names(d).index(name) + 1
        a = d._xs(); y = next(int(p[2]) for p in d._lines('ANIMXSLA') if p[1] == d._slot(s.N)); d.click((round(d._xf(f) * d.k), round((y + a[16] / 2) * d.k))); d.wait(.9); d.click(d.xitem(31800 + i)); d.wait(.8)
        s.L[name] = next(p[2] for p in s.rows() if p[2] not in have)
    def at(s, name, f): return s.d.xlane(s.N, int(s.L[name]), f)
    def key(s, name, f, v=None, menu=None): s.d.xkey(s.N, int(s.L[name]), f, v, menu)
    def pick(s, name, f, i): d = s.d; d.right_click(s.at(name, f)); d.wait(.7); d.click(d.xitem(CHOICE + i)); d.wait(.6)


def before(d):
    e = d.episode('7.12'); e['before'](d)
    d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.pick_name('SAMPLES/CODE-LAYERS', 'VAPORWAVE.draw.bas'); e['drawn'](d); d.key('KP_Insert'); d.wait(1)
    T = lambda i: (lambda a: (round(a[0] * d.k + (101, 208, 334, 95)[i]), round(a[1] * d.k + (198, 198, 198, 239)[i])))(list(map(int, d._lines('LPP')[0][2:4])))
    val = lambda n: next((l.split('=', 1)[1].strip() for l in open(d.dump, encoding='latin-1') if l.startswith(f'LPPV {n}=')), '')
    def put(n, v, lo, hi):
        d.stroke([d.props(n, .03 + .94 * (float(val(n)) - lo) / (hi - lo)), d.props(n, .03 + .94 * (v - lo) / (hi - lo))], .5); d.wait(.4)
        for _ in range(3):
            c = round(float(val(n)))
            if c != v: d.wheel(c < v, abs(v - c)); d.wait(.4)
    d.click(T(3)); d.wait(.7); d.click(d.props('TEXT')); d.wait(.3); d.key('ctrl+a'); d.type('OUTRUN'); d.key('Return'); d.wait(1)
    d.click(T(2)); d.wait(.7); put('CELL', 18, 6, 60); d.click(d.diamond('SCROLL')); d.wait(2); d.key('KP_Prior'); d.wait(.6); put('SCROLL', 35, 0, 60); d.key('KP_End'); e['drawn'](d); d.taller(5); d.stroke([(498, 111), (430, 111)], .5); d.wait(.4); d.click(T(0)); d.move((2000, 1300)); d.wait(.5)


def film(d):
    x, n, l = d.xcell, 'VAPORWAVE', Lanes(d); drawn = d.episode('7.12')['drawn']
    def play(s): d.key('KP_End'); d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    def redraw():
        d.hush()
        with d.cut(): drawn(d)
    d.say('The sunset of the last film: three seconds, a floor that rolls, and a word on it. Now a ==story==: night, the sun comes, the title, the sun goes.', box=SIDE, tail=False); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('The arrow before the layer: SCROLL has a ==lane==. Its keys, and the line between them.', at=d.xname(n, 'arrow'), box=SIDE); d.click(d.xname(n, 'arrow')); d.wait(1)
    d.say('+ LANE lists every setting of the program. ==RISE== is how high the sun stands: 0 on frame 1.', at=x('#', 1), box=SIDE); l.add('RISE', 1); l.key('RISE', 1, 0)
    d.say('Double-click frame 14 for a key, and once more to type: 100. Frame 24, still 100. Frame 36, 0.', at=l.at('RISE', 14), box=SIDE)
    for f, v in ((14, 100), (24, 100), (36, 0)): l.key('RISE', f, v)
    d.say('A right-click on a key has its ==ease==. Frame 1: EASE OUT, it comes up fast and settles. Frame 24: EASE IN, it leaves slowly. The line *bends*.', at=l.at('RISE', 24), box=SIDE); l.key('RISE', 1, menu='EASE_OUT'); l.key('RISE', 24, menu='EASE_IN'); d.wait(.6); redraw()
    play(3.2)
    d.say('==STARS==: 300 at night, 40 by day.', at=x('#', 1), box=SIDE); l.add('STARS', 1); l.key('STARS', 1, 300)
    for f, v in ((12, 40), (26, 40), (36, 300)): l.key('STARS', f, v)
    d.say('A key can be pulled up and down, too, and to another frame. The number beside the name shows where it is.', at=l.at('STARS', 12), box=SIDE); a = l.at('STARS', 12); d.stroke([a, (a[0], a[1] - 16), (a[0], a[1] - 4)], 1.4); d.wait(.6); d.key('ctrl+z'); d.wait(.5)
    d.say('==SKY== is a list, so its keys are *names*. NIGHT on frame 1, then DUSK, SUNSET, and back again. Right-click the row for them.', at=x('#', 1), box=SIDE); l.add('SKY', 1)
    for f, k in ((1, 2), (5, 1), (9, 0), (28, 1), (33, 2)): l.pick('SKY', f, k)
    d.wait(.5); redraw(); play(3.2)
    d.say('The word: ==TEXTSIZE== 1 on frame 9, 3 on 12 and 28, 1 on 33. It jumps at you.', at=x('#', 9), box=SIDE); l.add('TEXTSIZE', 9); l.key('TEXTSIZE', 9, 1)
    for f, v in ((12, 3), (28, 3), (33, 1)): l.key('TEXTSIZE', f, v)
    d.wait(.5)
    d.say('Now the beat. ==HILLH==, the mountains: 30 on frame 14, 45 on 15, 30 on 17.', at=x('#', 14), box=SIDE); l.add('HILLH', 14)
    for f, v in ((15, 45), (17, 30)): l.key('HILLH', f, v)
    a, b = l.at('HILLH', 18, ), l.at('HILLH', 14, )
    d.say('A box around these three, from an empty place. `Ctrl+C`, a click on frame 18, `Ctrl+V`. Frame 22, `Ctrl+V`. ==Three jumps==.', at=b, box=SIDE); h = 22
    d.stroke([(a[0] + 8, a[1] + h), (b[0] - 14, b[1] - h)], 1.1); d.wait(.6); d.key('ctrl+c'); d.wait(.5)
    for f in (18, 22): d.click(x('#', f)); d.wait(.4); d.key('ctrl+v'); d.wait(.8)
    d.say('Six lanes on one layer, and not one pixel painted.', box=SIDE, tail=False); play(6)
    d.say('Key only what should *change*. The rest stays one value.', box=SIDE, tail=False); d.wait(1.2); d.hush(); d.key('KP_Delete'); d.wait(9); d.key('Escape'); d.wait(.6)
