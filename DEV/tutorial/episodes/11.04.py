"""EP11.04: workspaces: the buttons over the toolbox, Ctrl+Shift+W, the shipped ones, one of your own that keeps itself, a button for it, Shift+F11."""
TITLE = '11.04 - Workspaces'
TOP = (380, 100)
LEARN = ['What a workspace is', 'Switch in a second', 'The ready-made ones', 'See what is hidden', 'Save your own', 'A button for it']
NEXT = ['Move and dock the panels', 'Customize the toolbars', 'Capture and mark up the screen']
COLORS = dict(k='#1e1e28', g='#8c8c96', w='#e6e6f0', b='#5a8ce6', y='#ffd250', r='#e6503c', G='#50b45a', n='#6e4628', N='#96643c')
ART = """
................
kkkkkkkk........
kbbbbbbk..kkk...
kbbyybbk..kyyk..
kbyyyybk.kyykk..
kbGGGGbk..kgk...
kkkkkkkk..kgk...
..kggk.....kgk..
.kkkkkk.kk.kgk..
.kwrwbk.kwk.kgk.
NNNNNNNNNNNNNNNN
nnnnnnnnnnnnnnnn
.nn..........nn.
.nn..........nn.
.nn..........nn.
.nn..........nn.""".split()


def before(d): d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    k = d.k; wf = d.workflow; away = lambda: d.move((1300, 1370)); low = (1000, 1130)
    def mid(n, fy=.5): a = d._panel(n); return ((a[0] + a[2] * .5) * k, (a[1] + a[3] * fy) * k)
    def go(name): d.key('ctrl+shift+w'); d.wait(1); d.type(name, 110); d.wait(.7); d.key('Return'); d.wait(2)
    d.say('A ==workspace== is a whole desk: which panels are open, where they stand, which tools you see. These six buttons switch it.', at=wf('ANIMATE'), box=(500, 160)); d.wait(1.4)
    d.say('PHOTOSHOP: the Layers and the Preview at the right. The *picture* is the same.', at=wf('PHOTOSHOP'), box=low); d.click(wf('PHOTOSHOP')); away(); d.wait(2.8)
    d.say('==DEFAULT==, the first one, brings you home.', at=wf('DEFAULT'), box=low); d.click(wf('DEFAULT')); away(); d.wait(2)
    d.say('DPAINT, for those who miss their Amiga: the tools at the right.', at=wf('DPAINT'), box=low); d.click(wf('DPAINT')); away(); d.wait(3)
    d.say('There are more than six. `Ctrl+Shift+W`, a few letters: `SIM`, Enter. ==SIMPLE==, for a quiet start.', box=low, tail=False); go('SIM'); d.wait(1.6)
    d.say('It *hides* most of the menus and bars. `Shift+F11` lets you see them, and once more hides them again.', box=low, tail=False); d.key('shift+F11'); d.wait(3); d.key('shift+F11'); d.wait(1.4)
    d.say('VIEW > ==WORKSPACE== has the list. ==TABLET==: large colors, a color wheel, and the pen at hand.', box=low, tail=False); d.menu('view', 'WORKSPACE', 'TABLET'); away(); d.wait(3)
    d.say('Now one of *your own*. Home first, then VIEW > WORKSPACE > ==SAVE CURRENT LAYOUT AS==: `MY DESK`.', box=low, tail=False); go('DEFAULT'); d.menu('view', 'WORKSPACE', 'SAVE CURRENT LAYOUT AS'); d.wait(1); d.type('MY DESK', 90); d.wait(.5); d.key('Return'); d.wait(1.6)
    d.say('Set it up as you like it: the SWATCHES below the Layers, and the Preview, `F4`.', box=low, tail=False); d.menu('view', 'PANELS', 'SWATCHES'); d.wait(1); d.stroke([d.title('swatches'), mid('layers', .88)], 1.4); d.wait(1); d.key('F4'); d.wait(1.8)
    d.say('Nothing to save: it keeps itself. Home ... and *DEFAULT* is as it was.', box=low, tail=False); go('DEFAULT'); d.wait(1)
    d.say('... and back to MY DESK. All is where you left it.', box=low, tail=False); go('MY DESK'); d.wait(1)
    d.say('Give it a button. Home again, a ==right-click== on one you never use, and MY DESK in the list.', at=wf('VH'), box=(700, 1130)); d.click(wf('DEFAULT')); d.wait(1.6); d.right_click(wf('VH')); d.wait(1.4)
    d.click(d.panel_menu(4013)); d.wait(1.6)
    d.say('And your desk is *one click* away.', at=wf('MY DESK'), box=low); d.click(wf('MY DESK')); away(); d.wait(2.6)
