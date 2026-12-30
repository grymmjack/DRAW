"""EP7.12: a code layer (VAPORWAVE) with keys: SCROLL 0 -> 35 over 36 frames of CELL 18 rolls for ever; the diamond, a key by itself, SKY switches on a frame."""
import os
TITLE = '7.12 - Keys on a code layer'
TOP = (380, 84)
SIDE = (400, 1090)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['Code layers can move', 'The diamond', 'One value, two keys', 'A loop with no jump', 'A sky per frame']
NEXT = ['Direct a scene on the X-sheet', 'One drawing that moves', 'Code layers, a first look']
COLORS = dict(N='#281450', P='#78288c', R='#ff5078', O='#ffa03c', Y='#ffe678', K='#140a28', M='#ff50c8', L='#a03cdc')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNN
PPPPPYYYYYYPPPPP
PPPPYYYYYYYYPPPP
PPPYYYYYYYYYYPPP
PPPOOOOOOOOOOPPP
RRRRRRRRRRRRRRRR
RRROOOOOOOOOORRR
RRRRRRRRRRRRRRRR
MMMMMMMMMMMMMMMM
KKKMKKKMMKKKMKKK
MMMMMMMMMMMMMMMM
KKMKKKKMMKKKKMKK
MMMMMMMMMMMMMMMM
KMKKKKKMMKKKKKMK
MMMMMMMMMMMMMMMM""".split()


def drawn(d, most=90):
    """Until the program has drawn every frame (its picture stands still)."""
    d.wait(2)
    for _ in range(most * 2):
        if any(w in open(d.dump, encoding='latin-1').read() for w in ()): break
        d.wait(.5); l = d._lines('CLAYJ')
        if not l or l[0][1] == '0': break


def before(d):
    d.menu('file', 'NEW ANIMATION'); d.wait(1); d._dont_save(); d.wait(.4); d.key('ctrl+a'); d.type('160x100 36 @12', 40); d.wait(.5); d.key('Return'); d.wait(1.5)


def film(d):
    o, x = d.props, d.xcell
    d.say('FILE > NEW ANIMATION: `160x100 36 @12`. Three seconds, and nothing in them.', box=TOP, tail=False); d.wait(1.6)
    d.say('LAYER > NEW LAYER OF KIND > ==NEW CODE LAYER==. A code layer is drawn by a small *program*. This one comes with DRAW.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.pick_name('SAMPLES/CODE-LAYERS', 'VAPORWAVE.draw.bas')
    d.hush()
    with d.cut(): drawn(d); d.key('KP_Insert'); d.wait(1)
    def val(n): return next((l.split('=', 1)[1].strip() for l in open(d.dump, encoding='latin-1') if l.startswith(f'LPPV {n}=')), '')
    def put(n, v, lo, hi):
        """A slider of the form, pulled to v; the wheel does the last steps."""
        at = lambda k: d.props(n, .03 + .94 * (k - lo) / (hi - lo)); d.stroke([at(float(val(n))), at(v)], .9); d.wait(.5)
        for _ in range(3):
            c = round(float(val(n)))
            if c != v: d.wheel(c < v, abs(v - c)); d.wait(.5)
    def T(i): a = list(map(int, d._lines('LPP')[0][2:4])); return round(a[0] * d.k + (101, 208, 334, 95)[i]), round(a[1] * d.k + (198, 198, 198, 239)[i])
    def tab(i): d.click(T(i)); d.wait(.7)
    d.say('There is a sunset, but it is *one* picture, cut over all the frames: each has a piece of it. LAYER PROPERTIES can change that.', at=T(0), box=TOP); d.wait(1)
    d.say('Beside each setting is a small ==diamond==, because there are frames. It is dim: one value for the whole film.', at=d.diamond('RISE'), box=TOP); d.move(d.diamond('RISE')); d.wait(2.4)
    d.say('The tab FLOOR. CELL is how far the lines are apart: 18.', at=T(2), box=TOP); tab(2); put('CELL', 18, 6, 60); d.wait(.6)
    d.say('SCROLL is 0, and frame 1 should keep it. A click on its diamond: *filled*. That is a ==key==, and DRAW now runs the program *once for each frame*.', at=d.diamond('SCROLL'), box=TOP); d.click(d.diamond('SCROLL')); d.wait(3)
    d.hush()
    with d.cut(): drawn(d)
    d.say('Num `9`, the last frame. SCROLL to 35. It has a key already, so this one is made *by itself*.', at=d.props('SCROLL'), box=TOP); d.key('KP_Prior'); d.wait(.8); put('SCROLL', 35, 0, 60); d.wait(.6)
    d.hush()
    with d.cut(): drawn(d)
    d.say('Back with Num `4`: an outline, no key here. 34, 33, 32: the numbers *between* are made for you.', at=d.diamond('SCROLL'), box=TOP); d.key('KP_Left', 4, .7); d.wait(1)
    d.say('`Enter` on the number pad. It rolls and rolls.', box=TOP, tail=False); d.key('KP_Enter'); d.wait(7); d.key('KP_Enter'); d.wait(.3)
    d.say('36 steps are two cells of 18. With 36 on the last frame, it would be the first one *again*, and you would see it stop.', box=TOP, tail=False); d.wait(1)
    d.say('LAND, and more ==PALMS==. No key: the same palms on all the frames.', at=T(1), box=TOP); d.key('KP_End'); d.wait(.4); tab(1); put('PALMS', 6, 0, 8); d.wait(1); d.hush()
    with d.cut(): drawn(d)
    d.say('A list has a diamond, too. SKY, on frame 1: a key for SUNSET.', at=T(0), box=TOP); tab(0); d.click(d.diamond('SKY')); d.wait(1)
    d.say('Frame 19: NIGHT. Nothing between these two: it ==switches==.', at=d.props('SKY'), box=TOP); d.click(d.xcell('#', 19)); d.wait(.6); d.click(d.props('SKY')); d.wait(.6); x0, y0 = d.props('SKY'); d.click((x0, y0 + 121)); d.wait(1.5); d.hush()
    with d.cut(): drawn(d); d.key('KP_End'); d.wait(.4)
    d.say('Day and night, for ever. A click on a filled diamond takes the key away again, and `Ctrl+Z` brings it back.', box=TOP, tail=False); d.key('KP_Enter'); d.wait(8); d.key('KP_Enter'); d.wait(.4)
    d.say('Numbers glide. Lists and check boxes switch. Colors and words have *no* diamond.', box=TOP, tail=False); d.wait(1.6); d.hush(); d.key('KP_Delete'); d.wait(6); d.key('Escape'); d.wait(.6)
