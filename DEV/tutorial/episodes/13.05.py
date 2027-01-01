"""EP13.05: the first icon: brush.png opened with EDIT in a second DRAW, a burning stick, saved, and it is on the button."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.05 - Draw your first icon'
LEARN = ['11 by 11 pixels', 'Open it with EDIT', 'Draw a burning stick', 'Save, and there it is', 'Look at it small']
NEXT = ['Eight icons, one style', 'Pointers and the first picture', 'Save, and go back in time']
SECOND = True
GRAB = True
PALETTE = camp.palette
AT = (252, 140, 2304, 1296)  # (the smallest it goes at this scale; the toolbox stays in view)


def first(home): camp.theme(colors=True)


def before(d): camp.scene(d); camp.on(d); d.click(camp.node(d, 'BUTTON BRUSH')); d.wait(1); d.move(OFF)


def film(d):
    a = campart.ICONS['brush']
    d.say('BUTTON BRUSH is picked. Its picture is called brush.png, and it is tiny: *11 by 11* pixels. DRAW shows it twice as large, or more.', at=camp.node(d, 'BUTTON BRUSH'), box=(420, 420)); d.wait(3)
    d.say('==EDIT==: the picture opens in a second DRAW.', at=camp.val(d, 'brush.png', 'edit'), box=(760, 300)); d.click(camp.val(d, 'brush.png', 'edit')); d.wait(.6); d.hush()
    with d.cut(): s = camp.Second(d, *AT); s.fit()
    d.say('Here it is, in large. I have loaded a palette of twelve colors for the camp.', at=s.chip('e'), box=(900, 1000)); d.wait(3)
    d.say('`Ctrl+A` and `Delete`: an empty picture. First the wood, with the Fill tool: `F`, and one click.', at=s.px(5, 5), box=(900, 250)); d.key('ctrl+a'); d.wait(.5); d.key('Delete'); d.wait(.5); d.key('ctrl+d'); d.wait(.4); d.click(s.chip('d')); d.key('f'); d.click(s.px(5, 5)); d.wait(.8)
    d.say('Its edges, with the Brush, `B`: light above and at the right, dark at the left and below. That makes a button of it.', at=s.px(10, 3), box=(900, 250)); d.key('b'); s.draw(campart.wood(), 'bn'); d.wait(1)
    d.say('Now the stick: a dark outline, two browns. It goes from corner to corner, so you see at once what it is.', at=s.px(3, 8), box=(900, 250))
    with d.fast(1.6): s.draw(a, 'kbt')
    d.wait(.6)
    d.say('And the flame: gold outside, then orange, then red. Nine pixels of fire are enough.', at=s.px(8, 2), box=(900, 250))
    with d.fast(1.6): s.draw(a, 'yer')
    d.wait(1.5)
    d.say('`Ctrl+S`. Look to the left, at the toolbox of the first DRAW!', at=camp.node(d, 'BUTTON BRUSH'), box=(420, 420)); d.key('ctrl+s'); d.wait(4)
    d.hush()
    with d.cut(): s.close()
    d.say('Never judge an icon only when it is large. Here it is small, between the others: you still see a burning stick.', at=camp.node(d, 'BUTTON BRUSH'), box=(420, 420)); d.click(d.tool('hand')); d.move((700, 1300))
    with d.near(camp.node(d, 'BUTTON BRUSH'), 3): d.wait(3.5)
    d.say('Not good yet? EDIT again, and change a pixel. The file is always the one on the button.', at=camp.val(d, 'brush.png', 'edit'), box=(760, 300)); d.move(camp.val(d, 'brush.png', 'edit')); d.wait(3)
    d.hush()
    with d.cut(): camp.on(d, False)
