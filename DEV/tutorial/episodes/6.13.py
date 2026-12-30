"""EP6.13: the city of 6.12 gets three buttons and a door to click: RIP Button, RIP Region, RIP Select (align, gaps), EXPORT and COMPILED."""
import os
TITLE = '6.13 - Buttons on a RIP screen'
TOP = (620, 130)
LOW = (620, 1190)
LEARN = ['Add a button', 'What it sends', 'Click on a drawing', 'Move and align', 'Shorter files']
NEXT = ['Draw a RIP screen', 'A teletext page']
COLORS = dict(K='#000000', B='#0000aa', C='#55ffff', Y='#ffff55', G='#aaaaaa', D='#555555', H='#333333', R='#aa0000', T='#00aaaa')
ART = """
KBBBBBBBBBBBBBBK
KBCBCBCCBCBBYYBK
KBCCCBCBBCCBYYBK
KBBBBBBBBBBBBBBK
KBBGGBBBBDBBBBBK
KBGGGBBBBDBRRBBK
KBGYGBHHBDBTTBBK
KBGGGBHHBYBTTBBK
KBGYGBHHBDBTYDDK
KBGGGBHHBDKTTDDK
KBGGGBHHBYKKTDDK
KBGYGBHHBDYKTDDK
KBGGGBHHBDKKTDDK
KBGGGBHHBDKKTDDK
KBGGGBHHBDKKTDDK
KKKKKKKKKKKKKKKK""".split()
CITY = "!|*|1K|w0000000010|S0101|B0000HQ9O|S010E|c0E|oEQ1J0U0P|S0107|B14463M9O\n!|B3M315K9O|S0708|B5O4Z829O|S0108|B863L9Q9O|S0100|B9U5JCS9O|S0103|BCW4GEQ9O\n" \
       "!|S0108|BEU64HQ9O|S010E|B1O4Q2053|B2I4Q2U53|B1O5J205Y|B463L4I40|B4Q4G524T\n!|B8M468Y4J|B964Z9I5D|BAK64AW6H|BBE6XBQ7B|BDM4ZDY5D|c0C|L8Y3L8Y1Y|c0B\n" \
       "!|Y04000500|@140UNIGHT CITY|c04|LCY4GDS3K|LDS3KEO4G|LEO4GCY4G|S0104|FDS4604|S0106|BAZ82BT9O|#\n!|#|#\n"


def before(d):
    at = os.path.join(d.home, 'city'); os.makedirs(at, exist_ok=True); open(at + '/city.rip', 'w').write(CITY); d.open(at + '/city.rip'); d.wait(1)
    x, y = d.props('FONT'); d.click((x, y)); d.wait(.6); d.click((x, y + 44)); d.wait(.4); d.double_click(d.props('TEXT_SIZE')); d.key('ctrl+a'); d.type('2'); d.key('Return'); d.click(d.chip(31)); d.right_click(d.chip(1)); d.move((1300, 1250)); d.wait(.6)


def film(d):
    p, o = d.px, d.props; box = lambda x1, y1, x2, y2, s=.9: (d.stroke([p(x1, y1), p(x2, y2)], s), d.wait(.5))
    def put(n, v): d.double_click(o(n)); d.key('ctrl+a'); d.type(v, 110); d.key('Return'); d.wait(.3)
    d.say('The city of the last film. Every caller could *look* at it. Now they can click it, too.', box=TOP, tail=False); d.wait(1)
    d.say('LAYER > RIP > ==RIP BUTTON TOOL==. (The RIP workspace has it in the toolbox.) White letters on blue.', box=TOP, tail=False); d.menu('layer', 'RIP', 'RIP BUTTON'); d.wait(.8)
    d.say('Drag a box, and it is a button.', at=p(120, 238), box=TOP); box(50, 225, 190, 253, 1.2); d.wait(.8)
    d.say('LABEL is what it says. SENDS is what the board *gets*, as if the caller had typed it. KEY presses it, too.', at=o('LABEL'), box=TOP); put('LABEL', 'Files'); put('SENDS', 'F'); put('HOTKEY', 'F'); d.wait(.8)
    d.say('`Esc` lets go of it. Two more: Mail and Goodbye. Straight? *Not yet.*', box=TOP, tail=False); d.key('Escape'); put('LABEL', 'Mail'); put('SENDS', 'M'); put('HOTKEY', 'M'); box(58, 263, 198, 291); d.key('Escape'); put('LABEL', 'Goodbye'); put('SENDS', 'G'); put('HOTKEY', 'G'); box(44, 314, 184, 342); d.wait(.6)
    d.say('And the brown door? A ==region==: LAYER > RIP > RIP REGION TOOL, a box around it. It is not drawn, but it can be clicked.', at=p(410, 315), box=TOP); d.key('Escape'); d.menu('layer', 'RIP', 'RIP REGION'); d.wait(.5); put('SENDS', 'D^M'); box(390, 285, 430, 349); d.wait(.8)
    d.say('`^M` is Enter. The dashed frames show what can be clicked. Only *you* see them.', at=o('SENDS'), box=TOP); d.wait(2)
    d.say('==RIP SELECT TOOL==: click the first, `Shift` and the others.', box=TOP, tail=False); d.key('Escape'); d.menu('layer', 'RIP', 'RIP SELECT'); d.wait(.6); d.click(p(60, 239)); d.wait(.4)
    d.hold('shift')
    for q in ((190, 277), (55, 328)): d.click(p(*q)); d.wait(.4)
    d.let_go('shift'); d.wait(.6)
    d.say('LEFT puts their edges in one line, DOWN makes the gaps equal.', at=o('AL0'), box=TOP); d.click(o('AL0')); d.wait(1.2); d.click(o('AL7')); d.wait(1.6)
    d.say('A single one can be moved, or made bigger at its corners. All of it can be undone.', at=p(410, 315), box=TOP); d.key('Escape'); d.click(p(120, 239)); d.wait(.4); d.stroke([p(120, 239), p(420, 60)], 1); d.wait(1); d.key('ctrl+z'); d.wait(1)
    d.say('`.` on the number pad: the buttons come *last*, and the menu is ready.', box=TOP, tail=False); d.wait(.5); d.hush(); d.key('Escape'); d.key('KP_Decimal'); d.wait(4.5); d.key('Escape'); d.wait(.6)
    at = os.path.join(d.home, 'rip'); os.makedirs(at, exist_ok=True); d.move(o('LINE')); d.wheel(False, 8, .1); d.wait(.6)
    d.say('EXPORT writes what you did, step by step. ==COMPILED== writes new commands for the same picture: after a lot of painting over, *shorter*.', at=o('COMPILED'), box=TOP); d.click(o('EXPORT')); d.save_as(os.path.join(at, 'menu.rip'), 14); d.wait(1.5); d.move(o('COMPILED')); d.wait(2.5)
