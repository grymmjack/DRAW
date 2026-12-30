"""EP6.05: a DOS program's screen: blocks, a stamp, a saved block, a frame with a shadow, the page dimmed, a window of the UI KIT, the help sheet."""
TITLE = '6.05 - Blocks, stamps and windows'
TOP = (1000, 180)
LOW = (1310, 1205)
LEARN = ['Mark a block', 'Copy, flip, stamp it', 'Keep your own blocks', 'Frames and shadows', 'Ready-made windows', 'The help sheet']
NEXT = ['Shade like an ANSI artist', 'ANSI that moves', 'Make the keys your own']
COLORS = dict(N='#000055', W='#aaaaaa', B='#0000aa', L='#ffffff', G='#00aa00', K='#000000', Y='#ffff55', D='#55ff55')
ART = """
WWWWWWWWWWWWWWWW
NNNNNNNNNNNNNNNN
NNLLLLLLLLLLLNNN
NNLBBBBBBBBBLKNN
NNLBYYYYYBBBLKNN
NNLBBBBBBBBBLKNN
NNLBLBLLLLBBLKNN
NNLBBBBBBBBBLKNN
NNLBDDDBWWWBLKNN
NNLBBBBBBBBBLKNN
NNLLLLLLLLLLLKNN
NNNKKKKKKKKKKKNN
NNGNNNNNNNNNNGNN
NGGGNNNNNNNNGGGN
GGGGGNNNNNNGGGGG
WWWWWWWWWWWWWWWW""".split()
TREE = ['   *   ', '   ##  ', '  #%#  ', ' ##%##%', '#%###%#', '   |   ']


def before(d):
    p = {(c, r): (176, 0x19) for r in range(1, 24) for c in range(80)}
    def put(c, r, t, a):
        for i, ch in enumerate(t): p[c + i, r] = (ord(ch), a)
    put(0, 0, '  File   Edit   Options   Help'.ljust(80), 0x70); put(0, 24, '  F1 Help   F10 Menu'.ljust(80), 0x70)
    for y, row in enumerate(TREE):
        for x, ch in enumerate(row):
            if ch != ' ': p[4 + x, 17 + y] = {'*': (15, 0x1e), '#': (219, 0x12), '%': (178, 0x1a), '|': (219, 0x16)}[ch]
    d.ansi(p, 'PROGRAM'); d.click(d.cell(2, 2)); d.wait(.4)


def film(d):
    c = d.cell; t = d.txp
    d.say('The screen of an old DOS program, and one small tree. *Letters* and colors, nothing else.', at=c(10, 18), box=TOP); d.wait(1)
    d.say('Drag over cells, and they are a ==marked block==. The panel shows what a block can do.', at=t('TAB:BLOCK'), box=TOP); d.stroke([c(4, 17), c(10, 22)], 1); d.wait(1.4)
    d.say('`Ctrl+C`, a click somewhere else, `Ctrl+V`: a copy that *floats*. The arrows move it, `Enter` puts it down.', at=c(18, 17), box=TOP); d.key('ctrl+c'); d.wait(.5); d.click(c(16, 16)); d.wait(.4); d.key('ctrl+v'); d.wait(1); d.key('Right', 3, gap=.25); d.key('Down', gap=.25); d.wait(.6); d.key('Return'); d.wait(.8)
    d.say('More of them? Mark it, `S`, and it hangs on the pointer: a **stamp**. Every click is a tree, `X` flips it, `Enter` ends it.', at=c(56, 19), box=TOP); d.stroke([c(4, 17), c(10, 22)], .8); d.wait(.4); d.key('s'); d.wait(.7)
    for a, b in ((31, 20), (56, 18)): d.click(c(a, b)); d.wait(.6)
    d.key('x'); d.wait(.6)
    for a, b in ((66, 20), (75, 18)): d.click(c(a, b)); d.wait(.6)
    d.key('Return'); d.wait(.8)
    d.say('A tree for the next screen too: mark it, CREATE: FROM BLOCK, and it is in a set of *your own*.', at=t('BADD', tab='BLOCK'), box=TOP); d.stroke([c(4, 17), c(10, 22)], .8); d.wait(.6); d.click(t('BADD', tab='BLOCK')); d.wait(2)
    d.say('Now an empty box. Mark it, white on red, the double frame, DRAW FRAME. `W` gives the block a *shadow*.', at=c(15, 5), box=TOP); d.stroke([c(4, 3), c(25, 8)], .9); d.wait(.6); d.click(t('PAL15')); d.right_click(t('PAL4')); d.click(t('FRAME2', tab='BLOCK')); d.wait(.5); d.click(t('FRAMEIT', tab='BLOCK')); d.wait(.8); d.key('w'); d.wait(1)
    d.key('Escape'); d.click(c(6, 5)); d.wait(.3); d.type('TREES PLANTED: 6', 110); d.wait(.9)
    d.say('`Ctrl+A`, then `D`: the whole page is __dim__. It waits behind the window that comes now.', at=c(40, 1), box=TOP); d.key('ctrl+a'); d.wait(.9); d.key('d'); d.wait(1.2); d.key('Escape'); d.wait(.4)
    d.say('DRAW brings windows. The set ==UI KIT==: click one, then the page. Its shadow comes with it.', at=t('BSET'), box=TOP); d.pick(t('BSET', tab='BLOCK'), 1); d.wait(1.2); d.click(t('BIN2', tab='BLOCK')); d.wait(.6); d.move(c(41, 11)); d.wait(.6); d.click(c(41, 11)); d.wait(.5); d.key('Return'); d.wait(.8)
    d.say('A check box and two buttons on it, the same way.', at=c(41, 11), box=TOP)
    for b, a, r in ((14, 37, 10), (10, 36, 12), (11, 48, 12)): d.click(t(f'BIN{b}', tab='BLOCK')); d.wait(.4); d.move(c(a, r)); d.wait(.4); d.click(c(a, r)); d.wait(.4); d.key('Return'); d.wait(.4)
    d.wait(.6)
    d.say('They are characters like the rest: click, and type over them.', at=c(33, 8), box=TOP); d.click(c(30, 8)); d.wait(.3); d.click(t('PAL15')); d.right_click(t('PAL1')); d.type('Plant one more tree?', 100); d.wait(1)
    d.say('Too many keys to remember? HELP on the DRAW tab has every one, and it stays open while you work.', at=t('TAB:DRAW'), box=TOP); d.click(t('HELP', tab='DRAW')); d.wait(.8); d.move((1240, 1180)); d.wait(3); d.click(t('HELP')); d.wait(.8)
    d.say('A menu, a window, a question. Only the *program* is missing.', box=TOP, tail=False); d.move((2300, 1000)); d.wait(2.5)
