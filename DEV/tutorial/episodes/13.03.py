"""EP13.03: a value changed while DRAW shows it: the wheel, typing, what a part uses, the filter over all of them, the way back."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.03 - Change it while you watch'
LEARN = ['Turn a number with the wheel', 'Type it', 'Only what this part uses', 'Find one of 962', 'The way back']
NEXT = ['Warm colors', 'Draw your first icon', 'Save, and go back in time']
AIR = 'ICON_BAR_PADDING'


def first(home): camp.theme()


def before(d): camp.scene(d); camp.on(d); d.click(camp.node(d, 'EDIT BAR', .5, .985)); d.wait(1); d.move(OFF)


def film(d):
    v = lambda part='text', n=AIR: camp.val(d, n, part)
    d.say('The narrow bar beside the toolbox is picked: EDIT BAR. Its values are down here. We want more air between its buttons.', at=camp.row(d, AIR), box=(760, 300)); d.wait(3)
    d.say('A click on the number, and it has a frame. Now the *wheel* turns it, and DRAW follows at once.', at=v(), box=(760, 560)); d.click(v()); d.wait(1)
    for _ in range(3): d.wheel(True); d.wait(.7)
    d.wait(1.5)
    d.say('With `Shift` it goes in steps of ten.', at=v(), box=(760, 560)); d.hold('Shift_L'); d.wheel(True); d.wait(1.4); d.wheel(False); d.let_go('Shift_L'); d.wait(1.2)
    d.say('Or a double-click, and *type* it: 3, `Enter`.', at=v(), box=(760, 560)); camp.typed(d, AIR, '3', 'text'); d.wait(1.5)
    d.hush(); d.click(camp.btn(d, 'INSPECT')); d.wait(.5); d.click(camp.node(d, 'STATUS BAR', .62)); d.wait(1)
    d.say('Now the *status bar*, at the bottom. COMPUTED is the short list: only the values that draw this part. Start there.', at=camp.row(d, 'COMPUTED'), box=(760, 560)); d.wait(3.5)
    d.say('There are 962 values in a theme. ==ALL== shows them all, and FILTER finds one: write *tooltip*.', at=camp.btn(d, 'ALL'), box=(760, 200)); d.click(camp.btn(d, 'ALL')); d.wait(1.5); d.click(camp.btn(d, 'FILTER')); d.type('tooltip'); d.wait(3)
    d.say('Point at a row, and the last line tells you what it is for.', at=(1990, 1396), box=(760, 1060)); d.move(camp.row(d, 'TOOLTIP_PADDING')); d.wait(3)
    d.say('*Amber* is what you changed, and a star is what is not saved yet.', at=camp.btn(d, 'SAVE'), box=(760, 200)); d.click(camp.btn(d, 'FILTER')); d.key('ctrl+a'); d.type('icon_bar_pad'); d.wait(2.5)
    d.say('A *middle click* on a value, and it is back as it was. Nothing here can go wrong.', at=v(), box=(760, 560)); d.click(v(), 2); d.wait(2.5)
    d.hush()
    with d.cut(): d.click(camp.btn(d, 'FILTER')); d.key('ctrl+a'); d.key('Delete'); d.key('Return'); camp.on(d, False)
