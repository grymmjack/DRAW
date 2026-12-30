"""EP11.06: ten keys while a small tree is drawn, a key borrowed while held, then CUSTOMIZE CONTROLS: FLIP HORIZONTAL gets U, a taken key asks, the mouse's rows, presets, the list as a file."""
import math
from PIL import Image
TITLE = '11.06 - Make the keys your own'
TOP = (380, 100)
LEARN = ['Ten keys for each day', 'One key, two uses', 'Change any key', 'The mouse, too', "Other programs' keys", 'Print the list']
NEXT = ['Find any command', 'Brush, Dot and Freehand', 'Preview and full screen']
COLORS = dict(k='#1e1e28', w='#dcdce6', g='#96969f', y='#ffd250', o='#c89b28', b='#5a8ce6', d='#3c5fa5')
ART = """
................
.kkkkkkk........
kwwwwwwwk.......
kwwkkwwwk.......
kwwkwkwwk.......
kwwkkwwwk.......
kwwkwkwwk.......
kgwkkwwgk.......
kgggggggk.......
.kkkkkkk.kkkkkk.
........kyyyyyyk
........kykkkkyk
........kyykkyyk
........kyykkyyk
........koyyyyok
.........kkkkkk.""".split()


def before(d):
    d.layers('64', ('SKY', Image.new('RGBA', (64, 64), '#cfe8f5')), ('TREE', Image.new('RGBA', (64, 64)))); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = d.px; w = d.win; side = (1800, 330); low = (1500, 1000)
    def dots(*at):
        for a in at: d.click(p(*a)); d.wait(.12)
    ring = [p(30 + (17 + 2 * math.sin(i * .9)) * math.cos(i / 28 * 2 * math.pi), 22 + (13 + 1.5 * math.sin(i * 1.3)) * math.sin(i / 28 * 2 * math.pi)) for i in range(28)]
    d.say('Ten keys, one tree. `B` is the *Brush*.', box=TOP, tail=False); d.click(d.chip(10)); d.key('b'); d.key(']', 1); d.stroke(ring + ring[:1], 2.4); d.wait(.4)
    d.say('`F` *fills* it.', at=p(30, 22), box=side); d.key('f'); d.click(p(30, 22)); d.wait(.8)
    d.say('`]` makes the Brush *bigger*, `[` smaller. Good for a trunk.', at=p(32, 44), box=side); d.click(d.chip(19)); d.key('b'); d.key(']', 2); d.stroke([p(31, 32), p(32, 44), p(34, 57)], 1); d.wait(.6)
    d.say('Two colors: left click and right click in the strip. `X` *swaps* them.', at=d.chip(11), box=TOP); d.key('[', 2); d.click(d.chip(22)); d.right_click(d.chip(11)); dots((22, 26), (39, 24), (30, 14)); d.wait(.4); d.key('x'); d.wait(.6); dots((24, 15), (34, 21), (19, 20), (42, 17)); d.key('x'); d.wait(.6)
    d.say('Oh, an apple in the sky. `Ctrl+Z` takes the last thing *back*.', at=p(56, 12), box=(1000, 1000)); d.click(p(56, 12)); d.wait(1); d.key('ctrl+z'); d.wait(.9)
    d.say('`E` is the *Eraser*. But ==hold== it down, and you only borrow it: let go, and the Brush is back in your hand.', at=p(15, 14), box=side); d.move(p(15, 12)); d.hold('e'); d.wait(.6); d.stroke([p(11, 19), p(12, 15), p(16, 11), p(21, 8), p(16, 9), p(12, 12)], 1.3); d.wait(.5); d.let_go('e'); d.wait(1.4)
    d.say('`Space` held: drag the *whole picture* out of the way.', box=TOP, tail=False); a, b = p(32, 32), p(46, 26); d.move(a); d.hold('space'); d.stroke([a, b], .9); d.wait(.5); d.stroke([b, a], .9); d.let_go('space'); d.wait(.4)
    d.say('`Tab` hides the toolbox. `Tab` again, and it is back.', box=TOP, tail=False); d.key('Tab'); d.wait(1.6); d.key('Tab'); d.wait(1)
    d.say('`M` *marks* a part. What you paint stays in it: a strip of grass with `F`, then `Ctrl+D`.', box=TOP, tail=False); d.key('m'); d.stroke([p(0, 56), p(63, 63)], 1.2); d.wait(.4); d.click(d.chip(11)); d.key('f'); d.click(p(6, 60)); d.wait(.8); d.key('ctrl+d'); d.wait(.8)
    d.say('And `Ctrl+S` *saves*. That is ten, and enough for every day.', box=TOP, tail=False); d.key('ctrl+s'); d.wait(1.4); d.key('ctrl+a'); d.type('tree.draw', 110); d.wait(1); d.key('Return', 2, .8); d.wait(1); d.key('Return'); d.wait(1.2)
    d.say('Another key would suit you better? `?` finds it: ==customize controls==. It is in the EDIT menu, too.', box=side, tail=False); d.key('question'); d.wait(.6); d.type('customize controls', 80); d.wait(.7); d.key('Return'); d.wait(1.4)
    d.say('Type what it does. `flip horizontal` has the `H`.', at=w('FIND'), box=low); d.type('flip horizontal', 90); d.wait(1.4)
    row = 'FLIP HORIZONTAL'
    d.say('==SET==, and the row waits for your key. `B`, say?', at=d.keyrow(row, 'SET'), box=low); d.click(d.keyrow(row, 'SET')); d.wait(1.2); d.key('b'); d.wait(1.4)
    d.say('The Brush has that one. ==SWAP== lets the two change places, ==TAKE IT== leaves the Brush without. We take ==ANOTHER KEY== ...', at=w('SWAP'), box=low); d.move(w('SWAP')); d.wait(1); d.move(w('TAKE')); d.wait(1); d.click(w('OTHERKEY')); d.wait(1)
    d.say('... `U`, that one is free. A yellow row is one that you changed.', at=d.keyrow(row), box=low); d.key('u'); d.wait(1.6)
    d.say('==OK==, and `U` turns the tree round.', at=w('OK'), box=(1500, 900)); d.click(w('OK')); d.wait(1); d.move((2000, 1200)); d.key('u'); d.wait(1.2); d.key('u'); d.wait(1.2)
    d.say('The menu knows it as well.', box=(1500, 1000), tail=False); d.menu('edit'); d.wait(.6); d.move(d.menu_row('FLIP HORIZONTAL')); d.wait(2.4); d.key('Escape', 2)
    d.say('The *mouse* has rows, too. There SET waits for a button, or for a turn of the ==wheel==.', box=low, tail=False); d.key('question'); d.wait(.6); d.type('customize controls', 40); d.wait(.7); d.key('Return'); d.wait(1.2); d.type('wheel', 90); d.wait(2)
    d.say('Your hands know another program? ==LOAD PRESET== has the keys of ten of them.', at=w('PRESET'), box=low); d.click(w('PRESET')); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('And ==EXPORT AS== writes the whole list for your wall: a PDF, or a web page.', at=w('EXPORT'), box=low); d.click(w('EXPORT')); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('Nothing counts until OK. ==CANCEL== leaves all as it was.', at=w('CANCEL'), box=low); d.click(w('CANCEL')); d.wait(1.6)
