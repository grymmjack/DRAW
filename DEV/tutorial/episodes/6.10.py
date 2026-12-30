"""EP6.10: a page of 40 x 14 cells becomes five frames (Num +), EXPORT ANSIMATION, the .ans opened again (FRAMES), RECORD TAKE, a window that explodes."""
import math, os
TITLE = '6.10 - ANSI that moves'
TOP = (1000, 180)
LOW = (1000, 1180)
WIN = (300, 1235)
LEARN = ['Text art in frames', 'At modem speed', 'A moving .ans file', 'Record how you draw', 'A window explodes']
NEXT = ['Your first animation', 'Blocks, stamps and windows', 'The X-sheet']
COLORS = dict(K='#000000', B='#0000aa', Y='#ffff55', R='#aa0000', C='#00aaaa', G='#555555', W='#ffffff', O='#aa5500', V='#00aa00')
ART = """
KKKKKKKKKKKYYKKK
KWKKKKKKKKYYYYKK
KKKKKBBKKKYYYYKK
KKKKBBBBKKKYYKKK
BKBBBBBBBBKKKBBK
BBBBBBBBBBBBBBBB
KKKKKKKKKKKKKKKK
KKKKKKKKKKKWKWKK
RRRRKCCCCKKGGKKK
RYYRKCYYCKKGGKKK
RRRRKCCCCKYGGGGK
RRRRKCCCCKGGGGGR
KWKWKWKKWKWKWKWK
WWWWWWWWWWWWWWWW
OOOOOOOOOOOOOOOO
VVVVVVVVVVVVVVVV""".split()


def page():
    "A night train at the left: 26 x 6 cells from (0, 5)."
    p={(c,r):(32,7) for r in range(14) for c in range(40)}
    for c,r in ((3,1),(9,3),(15,0),(21,2),(37,0),(26,1),(12,1),(36,4),(6,4)): p[c,r]=(250,15)
    for r,a,b in ((0,30,33),(1,29,34),(2,30,33)):
        for c in range(a,b): p[c,r]=(219,14)
    for c in range(40):
        h=3.6+1.2*math.sin(c/5)+.6*math.sin(c/1.9)
        for r in range(int(h),5): p[c,r]=(219 if r>int(h) or h%1<.5 else 220,1)
        p[c,11]=(196,7); p[c,12]=(177,6); p[c,13]=(178,2)
    T=["                     s S  "," RRRRRR  BBBBBB     sLL   "," RYYRYR  BYYBYB  LLL LL   "," RRRRRR  BBBBBB  LYLLLLLL "," RRRRRR--BBBBBB--LLLLLLLLw","  o  o    o  o    O  o O  "]
    M=dict(R=(219,4),B=(219,3),Y=(219,14),L=(219,8),s=(176,7),S=(177,7),o=(79,7),O=(233,15),w=(223,4)); M['-']=(196,8)
    for r,l in enumerate(T):
        for c,ch in enumerate(l):
            if ch!=' ': p[2+c,5+r]=M[ch]
    return p


def before(d): d.ansi(page(), 'TRAIN', 40, 14); d.right_click(d.txp('PAL0')); d.wait(.4); d.move((1700, 1300)); d.wait(1)


def film(d):
    c, t, w = d.cell, d.txp, d.win
    d.say('The night train, in ANSI. It is time that it *leaves*.', box=TOP, tail=False); d.wait(1)
    d.say('First, mark it and copy it: `Ctrl+C`. With some empty cells behind it, they wipe the old one away.', at=c(6, 7), box=LOW); d.click(c(0, 5)); d.wait(.4); d.stroke([c(0, 5), c(27, 10)], 1.4); d.wait(.5); d.key('ctrl+c'); d.wait(.6); d.key('Escape', 3); d.wait(.4)
    def step(i):
        d.key('KP_Add'); d.wait(.8)
        with d.cut(): d.fit(); d.key('t'); d.wait(.3)
        a = d.state('TMHG'); cols = int(a[1]) // 40; x, y = i % cols * 40 + 3 * i, i // cols * 14 + 5
        d.click(c(x, y)); d.wait(.5); d.key('ctrl+v'); d.wait(.7); d.key('Return'); d.wait(.3); d.key('Escape', 2); d.wait(.3)
    d.say('`+` on the number pad: a new frame, with a copy of every character. Click three cells further, `Ctrl+V`, `Enter`.', box=TOP, tail=False); step(1); d.wait(.6)
    d.say('Three more times.', box=(1000, 1200), tail=False)
    with d.fast(2):
        for i in (2, 3, 4): step(i)
    d.wait(.5); d.hush()
    with d.cut():
        d.menu('view', 'PANELS', 'ANIMATION'); d.wait(1)
        for _ in range(11): d.click(d.animation('fps-')); d.wait(.1)
        d.menu('view', 'PANELS', 'ANIMATION'); d.wait(.6); d.key('KP_Decimal'); d.wait(.8); d.key('h'); d.wait(.4)
    d.say('`.` on the number pad plays it. Four frames in a second are enough for an old train.', box=(100, 100), tail=False); d.wait(4.5); d.hush(); d.key('Escape'); d.wait(.6)
    d.say('ANIM > EXPORT > ==ANSIMATION==. The file writes only the characters that *change*.', box=WIN, tail=False); d.menu('anim', 'EXPORT', 'ANSIMATION'); d.wait(3)
    d.say('An .ANS has no clock. The *modem* was the clock: BAUD says for which speed DRAW fills it up.', at=w('BAUD_57600'), box=WIN); d.click(w('BAUD_2400')); d.wait(1.8); d.click(w('BAUD_57600')); d.wait(1.4)
    d.say('BETWEEN puts a change between two frames: here a WIPE. A train needs none.', at=w('FX_WIPE'), box=WIN); d.click(w('FX_WIPE')); d.wait(2.4); d.click(w('FX_NONE')); d.wait(.8)
    d.say('EXPORT, and a name.', at=w('OK'), box=WIN); at = os.path.join(d.home, 'ansim'); os.makedirs(at, exist_ok=True); f = os.path.join(at, 'train.ans'); d.click(w('OK')); d.save_as(f, 14); d.wait(1); d.hush()
    d.say('There is a second way. Not frames, but *how you draw*: ANIM > TAKE > ==RECORD TAKE==.', box=TOP, tail=False)
    with d.cut(): before(d)
    d.menu('anim', 'TAKE', 'RECORD TAKE'); d.wait(1)
    d.say('It counts every change, at the bottom right. So write, slowly, as if somebody were watching.', box=TOP, tail=False); d.click(c(2, 2)); d.wait(.4); d.click(t('PAL11')); d.type('NIGHT TRAIN', 210); d.wait(.6); d.key('Escape', 2); d.wait(.4)
    d.say('RECORD TAKE again stops it. EXPORT TAKE plays it back, *letter by letter*. Long pauses become short.', box=WIN, tail=False); d.menu('anim', 'TAKE', 'RECORD TAKE'); d.wait(.6); d.menu('anim', 'TAKE', 'EXPORT TAKE'); d.wait(5); d.click(w('CANCEL')); d.wait(.6)
    d.say('And the third: a window that opens like in a DOS program. The page below, the window on a *layer of its own*.', at=t('TAB:PAGE'), box=LOW); d.click(t('NEWLAYER', tab='PAGE')); d.wait(.8); d.pick(t('BSET', tab='BLOCK'), 1); d.wait(.6); d.click(t('BIN2', tab='BLOCK')); d.wait(.4); d.click(c(20, 6)); d.wait(.6); d.key('Return'); d.key('Escape', 2); d.wait(.8)
    d.say('ANIM > ==TRANSITION TO FRAMES==, STYLE EXPLODE. It comes out of the middle, waits, and goes.', box=WIN, tail=False); d.menu('anim', 'TRANSITION'); d.wait(5)
    d.say('MAKE FRAMES: 13 frames in a new picture, ready for EXPORT.', at=w('OK'), box=WIN); d.click(w('OK')); d.wait(1); d.hush()
    with d.cut(): d._dont_save(); d.wait(1); d.fit(); d.wait(.5)
    d.move((1500, 1330)); d.wait(2)
    d.say('What about the train file? Open it, or one from an old BBS. DRAW sees that it moves, and asks: ==FRAMES==.', box=TOP, tail=False)
    with d.cut(): d.open(f)
    d.wait(2); d.click(d.answer(0)); d.wait(2.5)
    d.say('The same train, as frames again. IMPORT, and it is yours to change.', at=w('OK'), box=WIN); d.wait(1.5); d.click(w('OK')); d.wait(1.5); d.hush()
    with d.cut(): d._dont_save(); d.fit(); d.wait(.5)
    d.move((1500, 1330)); d.wait(2.5)
