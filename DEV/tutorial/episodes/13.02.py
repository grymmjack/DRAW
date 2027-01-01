"""EP13.02: the inspector: point at a part and it tells its name, the tree of parts, the outlines, where the panel stands."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.02 - Look inside DRAW'
LEARN = ['Turn the inspector on', 'Every part has a name', 'Point and it tells you', 'The tree of parts', 'Dock it where you like']
NEXT = ['Change it while you watch', 'Warm colors', 'Draw your first icon']


def first(home): camp.theme()


def before(d): camp.scene(d)


def film(d):
    b = lambda n: camp.btn(d, n)
    d.say('`Ctrl+Alt` and the key left of the 1 turn the *inspector* on. The same keys turn it off.', box=MID, tail=False); d.key('ctrl+alt+grave'); d.wait(2.5)
    d.say('==INSPECT== is lit: now every part of DRAW answers when you point at it.', at=b('INSPECT'), box=(760, 260)); d.wait(2)
    for n, w in (('MENU FILE', 1.2), ('BUTTON FILL', 1.2), ('FOREGROUND SWATCH', 1.2)): d.move(camp.node(d, n)); d.wait(w)
    d.move(camp.node(d, 'BUTTON BRUSH')); d.say('A frame around it, and its name here, in the line PICK. This one is BUTTON BRUSH.', at=camp.node(d, 'BUTTON BRUSH'), box=(420, 360)); d.wait(2.5)
    d.click(camp.node(d, 'BUTTON BRUSH')); d.wait(1)
    d.say('A click takes it. Below: its picture, brush.png, and the values this button is drawn with.', at=camp.row(d, 'brush.png'), box=(760, 560)); d.wait(4)
    d.say('Above is the tree, ELEMENTS: windows, panels, buttons, each inside of another. Point at a row, and DRAW shows you where it is.', at=camp.tree(d, 'BUTTON BRUSH'), box=(760, 200)); d.wait(1)
    for n in ('STATUS BAR', 'MENU BAR'): d.move(camp.tree(d, n)); d.wait(1.6)
    d.say('The little arrow opens a branch.', at=camp.tree(d, 'MENU BAR', .03), box=(760, 200)); d.click(camp.tree(d, 'MENU BAR', .03)); d.wait(2)
    d.say('The frames are in your way? `Ctrl+H` hides them, and shows them again.', box=MID, tail=False); d.click(camp.tree(d, 'MENU BAR')); d.wait(.8); d.key('ctrl+h'); d.wait(1.6); d.key('ctrl+h'); d.wait(1)
    d.say('These letters move the panel: ==L== left, ==B== bottom, ==T== top, ==F== floating, ==R== right again.', at=b('L'), box=(760, 260)); d.wait(2)
    d.hush()
    for n in 'LBFR': d.click(b(n)); d.move((1280, 760)); d.wait(1.8)
    d.say('And the number is its size. Small text? Take a larger one.', at=b('SCALE'), box=(760, 260)); d.click(b('SCALE')); d.wait(1); d.click(camp.item(d, 'SCALE: 4X')); d.wait(3)
    d.click(b('SCALE')); d.wait(.8); d.click(camp.item(d, 'SCALE: AUTO')); d.wait(1.5)
    d.hush()
    with d.cut(): camp.on(d, False)
