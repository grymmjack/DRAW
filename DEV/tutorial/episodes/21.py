"""EP21: a 16 x 16 hero in PICO-8's colors: outline, fills on a layer below, shade and light under the layer's lock, the analyzer."""
TITLE = '21 - Your first game character'
TOP = (380, 84)
SIDE = (1880, 760)
LEARN = ['Work in a small palette', 'Outline and color layers', 'Shade without spilling', 'Check your pixels']
NEXT = ['Your first animation', 'EXPORT, one window for all']
COLORS = dict(K='#000000', R='#FF004D', F='#FFCCAA', B='#29ADFF', D='#1D2B53', P='#7E2553', O='#FFA300', V='#83769C', L='#FF77A8', W='#FFF1E8')
HERO = """
................
.....KKKKKK.....
....KRRRRRRK....
...KRRRRRRRRK...
...KKKKKKKKKKK..
....KFFKFFKFK...
....KFFKFFKFK...
....KFFFFFFFK...
....KKKKKKKKK...
...KBBBBBBBBK...
..KFKBBBBBBKFK..
..KKKBBBBBBKKK..
....KKKKKKKK....
....KDDKKDDK....
....KDDKKDDK....
....KKKKKKKK....""".split()
ART = """
................
.....KKKKKK.....
....KLLRRRPK....
...KLRRRRRPPK...
...KKKKKKKKKKK..
....KFFKFFKOK...
....KFFKFFKOK...
....KFFFFFOOK...
....KKKKKKKKK...
...KWBBBBBVVK...
..KFKWBBBBVKFK..
..KKKBBBBBVKKK..
....KKKKKKKK....
....KDDKKDDK....
....KDDKKDDK....
....KKKKKKKK....""".split()
CHIP = dict(K=0, R=8, F=15, B=12, D=1, P=2, O=9, V=13, L=14, W=7)


def runs(art, letter):
    for y, row in enumerate(art):
        x = 0
        while x < 16:
            e = x
            while row[x] == letter and e < 15 and row[e + 1] == letter: e += 1
            if row[x] == letter: yield x, e, y
            x = e + 1


def before(d):
    d.new_image('16'); d.click(d.palette_name()); d.wait(.6); d.key('p'); d.wait(.3); d.key('p'); d.wait(.3); d.key('Return'); d.wait(.6); d.key('b')


def film(d):
    p = d.px; line = lambda x, e, y, s=.35: d.stroke([p(x, y), p(e, y)], s) if e > x else d.click(p(x, y))
    d.move(p(8, 7))
    d.say('16 x 16 pixels, and the 16 colors of PICO-8. That is all a hero needs.', at=d.chip(8), box=(420, 1000)); d.wait(2)
    d.say('First only the **outline**, in black: round everything, without a gap.', box=TOP, tail=False); d.click(d.chip(CHIP['K'])); d.wait(.6)
    with d.fast(3):
        for r in runs(HERO, 'K'): line(*r)
    d.wait(.6)
    d.say('It gets a layer of its own name: OUTLINE.', at=d.layer(''), box=(1180, 420)); d.rename('', 'OUTLINE'); d.wait(.6)
    d.say('`Ctrl+Shift+N`: a new layer for the colors, and `Ctrl+PgDn` puts it below.', at=d.layer(''), box=(1180, 420)); d.key('ctrl+shift+n'); d.wait(.5); d.rename('', 'COLOR'); d.key('ctrl+Next'); d.wait(1)
    d.say('`F`, the Fill tool. With `Shift` it looks at *all* layers, so it stops at the outline.', box=SIDE, tail=False); d.key('f'); d.wait(.4)
    for c, spots in (('R', [(7, 3)]), ('F', [(6, 7), (3, 10), (12, 10)]), ('B', [(7, 10)]), ('D', [(5, 13), (9, 13)])):
        d.click(d.chip(CHIP[c]))
        for q in spots: d.move(p(*q)); d.hold('Shift_L'); d.click(p(*q)); d.let_go('Shift_L')
    d.wait(1)

    d.say('Now the trick: the **lock** of the layer. Paint only sticks where there is paint already.', at=d.layer('COLOR', 'lock'), box=(1180, 420)); d.click(d.layer('COLOR', 'lock')); d.wait(1.2)
    d.say('A dark color along the right side. Go over the edge: nothing spills.', box=SIDE, tail=False); d.key('b')
    for c in 'PVO':
        d.click(d.chip(CHIP[c]))
        for x, e, y in runs(ART, c): d.stroke([p(x, y), p(e + (0 if c == 'V' or y == 5 else 1), y)], .3)
    d.wait(.6)
    d.say('And a light one where the light comes from.', box=SIDE, tail=False)
    for c in 'LW':
        d.click(d.chip(CHIP[c]))
        for r in runs(ART, c): line(*r)
    d.wait(1)

    d.say('Is it clean? One wrong pixel is easy to miss.', at=p(8, 10), box=SIDE); d.click(d.chip(11)); d.click(p(8, 10)); d.move(p(15, 13)); d.wait(1.6)
    d.say('HELP > PIXEL ART ANALYZER looks at every one of them.', box=TOP, tail=False); d.menu('help', 'PIXEL ART'); d.wait(1.8)
    d.say('Each row is a place that *may* be wrong. `Down` goes from one to the next. The hands? They are meant to be small.', box=TOP, tail=False)
    for _ in range(12):
        d.key('Down'); d.wait(1.2); x = d._line('.artw', 'ARTWX')
        if x[4:8] == ['8', '10', '8', '10']: break
    else: raise SystemExit('film: the analyzer does not list the green pixel')
    d.say('But this green one is a slip. `Enter` takes you there.', box=TOP, tail=False); d.wait(1.6); d.key('Return'); d.wait(1.2)
    d.say('`Alt`+click beside it takes the blue, a click repairs it.', box=SIDE, tail=False); d.move(p(7, 10)); d.hold('Alt_L'); d.click(p(7, 10)); d.let_go('Alt_L'); d.wait(.4); d.click(p(8, 10)); d.wait(.6); d.fit(); d.wait(.8)
    d.say('A hero! `Ctrl+S` keeps both layers, for the next change.', box=SIDE, tail=False); d.move(p(15, 13)); d.wait(3)
