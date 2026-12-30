"""EP11.05: CUSTOMIZE TOOLBARS on a workspace of one's own: FIND + Enter, the order, UNDO, a button dragged from the toolbox, one thrown away, dividers, two columns; the new button outlines the tractor."""
TITLE = '11.05 - Customize the toolbars'
TOP = (380, 100)
LEARN = ['A workspace first', 'Add a command', 'Put them in order', 'Drag the real buttons', 'Lines and columns', 'Use it']
NEXT = ['Workspaces', 'Find any command', 'Make the keys your own']
COLORS = dict(k='#1e1e28', g='#6e6e78', w='#dcdce6', b='#5a8ce6', y='#ffd250', r='#e6503c', G='#50b45a')
ART = """
................
kkkkkkk..kkkkkkk
kbbbbbk..kyyyyyk
kbwwwbk..kywwwyk
kbwwwbk..kywwwyk
kbbbbbk..kyyyyyk
kkkkkkk..kkkkkkk
................
................
kkkkkkk.....w...
kGGGGGk.....w...
kGwwwGk..wwwwwww
kGwwwGk.....w...
kGGGGGk.....w...
kkkkkkk.........
................""".split()


def before(d): d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    k = d.k; b = d.bars; low = (1720, 1190); off = (1000, 1326)
    def drag(p, q): d.move(p); d._button(1, True); d.wait(.4); d.glide([p, ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2 - 30), q], 1.5); d.wait(.6); d._button(1, False); d.wait(1.2)
    d.say('The bars of DRAW are *yours*, too. But first a workspace of your own, so that DEFAULT stays as it is: VIEW > WORKSPACE > ==SAVE CURRENT LAYOUT AS==.', box=TOP, tail=False); d.menu('view', 'WORKSPACE', 'SAVE CURRENT LAYOUT AS'); d.wait(1); d.type('MY BARS', 90); d.wait(.5); d.key('Return'); d.wait(1.4)
    d.say('VIEW > ==CUSTOMIZE TOOLBARS==. The five bars are tabs. At the left all that is not on it, at the right what is.', box=low, tail=False); d.menu('view', 'CUSTOMIZE TOOLBARS'); d.wait(1.4); d.click(b('tab2')); d.wait(1.4)
    d.say('The ==EDIT BAR==, second row: behind it goes what comes next. Now a few letters in FIND ...', at=b('search'), box=low); d.click(b('ls0', .5, .5, 1)); d.wait(.8); d.click(b('search')); d.type('outline /', 110); d.wait(1.4)
    d.say('... and *Enter*. ==OUTLINE / STROKE== is on the bar at once.', at=(106 * k, 58 * k), box=low); d.key('Return'); d.wait(2)
    d.say('Drag a row to where you want it. All the way up, say.', at=b('ls0', .5, .5, 2), box=low); drag(b('ls0', .5, .5, 2), b('ls0', .5, .2, 0)); d.wait(1)
    d.say('==UNDO== takes the last change back.', at=b('undo'), box=low); d.click(b('undo')); d.wait(1.8)
    d.say('While this window is open, the *real* buttons do nothing: you can drag them. The *Picker* goes from the toolbox to the edit bar.', at=d.tool('picker'), box=low); drag(d.tool('picker'), d.tool('cut', 'editbar')); d.wait(1)
    d.say('And off with one: drop it on the picture. COPY MERGED, for example.', at=d.tool('copy-merged', 'editbar'), box=low); drag(d.tool('copy-merged', 'editbar'), off); d.wait(1)
    d.say('Groups? ==SHOW DIVIDERS== draws a line between them. And ==COLUMNS== 2 gives all of them room.', at=b('showdiv'), box=low); d.click(b('showdiv')); d.wait(1.2); d.click(b('colsup')); d.wait(1.8)
    d.say('==DONE==. All of it is kept in MY BARS. And RESET would bring back what DRAW came with.', at=b('done'), box=(1000, 1000)); d.move(b('reset')); d.wait(1.4); d.click(b('done')); d.wait(1.4)
    n = d.tool('cmd:2110', 'editbar')
    d.say('And the new button? A click opens OUTLINE / STROKE for the tractor. OK, and it has its *outline*.', at=n, box=(1000, 1130)); d.click(n); d.wait(2)
    d.key('Return'); d.wait(1); d.move((1700, 1350)); d.wait(1)
    with d.near(d.px(46, 98), 2): d.wait(2.4)
