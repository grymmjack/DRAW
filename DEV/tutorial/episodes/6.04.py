"""EP6.04: a BBS welcome screen: ANSI 80 x 25, typing, colors by keys, shades, F-key sets, half blocks, moon and skyline, SAUCE, an .ans file."""
import os
from PIL import Image
TITLE = '6.04 - ANSI art, your first screen'
RIGHT = (1000, 180)
LOW = (1310, 1205)
LEARN = ['Start an ANSI screen', 'Type anywhere', 'Colors by the keys', 'Shades on F-keys', 'Paint half blocks', 'Save an .ans file']
NEXT = ['Blocks, stamps, windows', 'Shade like an ANSI artist', 'A picture becomes text']
COLORS = dict(N='#000000', Y='#ffff55', G='#0000aa', R='#ff5555', B='#0000aa', W='#aaaaaa')
ART = """
NNNNNNNNNNNNNNNN
NRRRRRNNNNYYYYNN
NNNNNNNNNYYYYYYN
NBBWWNNNNYYYYYYN
NNNNNNNNNYYYYYYN
NNNNNNNNNNYYYYNN
NNNNNNNNNNNNNNNN
NNNNNGGNNNNNNNNN
GGGNNGGNNNNNGGGG
GGGNNGGNGGGNGGGG
GGGNNGGNGGGNGGGG
GGGGNGGNGGGGGYGG
GYGGGGGGGYGGGGGG
GGGGYGGGGGGGGGGG
NNNNNNNNNNNNNNNN
NNNNNNNNNNNWWWWN""".split()


def before(d): d.picture(Image.new('RGBA', (320, 200), '#101028'), 'PAGE')


def film(d):
    c = d.cell; t = d.txp; w = d.win
    d.say('Before the web, computers met over the phone, and their pictures were made of *letters*. `Ctrl+N`, SYSTEMS, ==ANSI TEXT==.', box=(420, 130), tail=False); d.key('ctrl+n'); d.wait(1.2)
    with d.cut(): d._dont_save()
    d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('ANSI 80X25')); d.wait(2.4)
    d.say('A page of 80 x 25 cells, and the panels for it. `Ctrl+M` closes the Character Map, a click the Preview: more room.', box=RIGHT, tail=False); d.key('ctrl+m'); d.wait(.9); d.click((2130, 45)); d.wait(.8); d.double_click(d.tool('hand')); d.wait(.9)
    d.say('`T` and a click: the cursor is in *any* cell you like. Type, and it replaces what was there.', at=c(6, 2), box=LOW); d.key('t'); d.wait(.4); d.click(c(5, 2)); d.wait(.5); d.type('MIDNIGHT ', 120); d.wait(.6)
    d.say('`Ctrl` and a number is the color: `Ctrl+4` red, and once more ==bright== red. `Alt` and a number is what is behind it: `Alt+1`, blue.', at=t('PAL12'), box=RIGHT); d.key('ctrl+4'); d.wait(1); d.key('ctrl+4'); d.wait(1); d.key('alt+1'); d.wait(.8); d.type(' BBS ', 160); d.wait(1)
    d.say('In the panel it is a click, and a right-click for behind. Gray on black.', at=t('PAL0'), box=RIGHT); d.click(t('PAL7')); d.wait(.5); d.right_click(t('PAL0')); d.wait(1)
    d.say('`F1` to `F4` type the *shades*. The panel shows what each key has.', at=t('FKEY4'), box=RIGHT); d.click(c(5, 4)); d.wait(.4)
    for k in 'F1 F1 F1 F2 F2 F2 F3 F3 F3 F4 F4 F4 F4 F4 F3 F3 F3 F2 F2 F2 F1 F1 F1'.split(): d.key(k, gap=.12)
    d.wait(.8)
    d.say('`Alt+F2` puts frames on them, twelve sets there are. `Alt+F6` is the blocks again.', at=t('FSET'), box=RIGHT); d.key('alt+F2'); d.wait(1.6); d.key('alt+F6'); d.wait(1.2)
    d.say('`Esc`, then `B`: the brush paints **half blocks**, two pixels in every cell.', at=c(24, 9), box=LOW); d.key('Escape', 2); d.key('b'); d.wait(.5); d.click(t('PAL15')); d.wait(.3)
    for a, b in ((12, 9), (22, 7), (31, 10), (44, 6), (38, 3), (50, 11), (75, 3), (8, 12)): d.click(c(a, b, 0))
    d.wait(.6)
    d.say('Every tool works like that. Yellow, `Shift+C`, the filled *Ellipse*: a moon.', at=c(63, 6), box=LOW); d.click(t('PAL14')); d.key('shift+c'); d.wait(.4); d.stroke([c(56, 2, 1), c(70, 8, 1)], 1.2); d.wait(1)
    d.say('Blue, `Shift+R`, the filled *Rectangle*: a town.', box=LOW, tail=False); d.click(t('PAL1')); d.key('shift+r'); d.wait(.4)
    for a, b, y in ((0, 8, 17), (9, 14, 14), (16, 24, 18), (26, 31, 13), (33, 42, 16), (44, 50, 18), (52, 60, 15), (62, 69, 17), (71, 79, 14)): d.stroke([c(a, y), c(b, 23)], .45)
    d.wait(.5)
    d.say('Some people are still up. Yellow, the Dot, and a few *windows*.', at=c(28, 15), box=LOW); d.click(t('PAL14')); d.click(d.tool('dot')); d.wait(.4)
    for a, b in ((28, 15), (30, 18), (3, 19), (11, 16), (36, 18), (40, 20), (47, 20), (55, 17), (57, 21), (66, 19), (74, 16), (77, 20), (19, 21)): d.click(c(a, b, 1))
    d.wait(.6)
    d.say('`T`, a click, and your name at the bottom.', at=c(68, 24), box=(1000, 180)); d.key('t'); d.wait(.4); d.click(c(68, 24)); d.wait(.4); d.click(t('PAL7')); d.right_click(t('PAL0')); d.type('ART BY ANNA', 120); d.wait(.8)
    d.say('EDIT SAUCE on the PAGE tab: the label on the back of an ANSI. A title, who made it, the group.', at=t('TAB:PAGE'), box=RIGHT); d.click(t('SAUCE', tab='PAGE')); d.wait(1.2)
    for n, v in (('TITLE', 'Midnight BBS'), ('AUTHOR', 'Anna'), ('GROUP', 'Night Owls')): d.click(w(n)); d.type(v, 90); d.wait(.3)
    d.wait(1); d.click(w('OK')); d.wait(.9)
    d.say('File > SAVE AS, a name that ends in ==.ans==, and any BBS in the world can show it.', box=(1000, 180), tail=False); at = os.path.join(d.home, 'welcome'); os.makedirs(at, exist_ok=True); d.key('ctrl+shift+s'); d.save_as(os.path.join(at, 'welcome.ans'), 14); d.wait(1.4)
    d.say('Letters, colors, and not a single pixel in the file. *Welcome to the scene.*', box=LOW, tail=False); d.move((2300, 1000)); d.wait(3)
