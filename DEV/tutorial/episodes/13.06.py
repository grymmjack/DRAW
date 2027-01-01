"""EP13.06: the bucket in full, the other icons quicker: one palette, one outline, one light, shapes that are known at once."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.06 - Eight icons, one style'
LEARN = ['One palette for all', 'The same outline', 'A shape you know at once', 'Light from one side', 'The rest can wait']
NEXT = ['Pointers and the first picture', 'Windows, too', 'Save, and go back in time']
SECOND = True
GRAB = True
PALETTE = camp.palette
AT = (252, 140, 2304, 1296)  # (the smallest it goes at this scale; the toolbox stays in view)
BOX = (900, 250)


def first(home): camp.theme(colors=True, icons=['brush'])


def before(d): camp.scene(d); camp.on(d); d.click(camp.node(d, 'BUTTON PAINT')); d.wait(1); d.move(OFF)


def blank(d, s):
    """An empty button of wood, as the first icon began."""
    d.key('ctrl+a'); d.wait(.3); d.key('Delete'); d.wait(.3); d.key('ctrl+d'); d.wait(.3); d.click(s.chip('d')); d.key('f'); d.click(s.px(5, 5)); d.wait(.3); d.key('b'); s.draw(campart.wood(), 'bn')


def film(d):
    a = campart.ICONS['fill']
    d.say('The burning stick looks alone. Seven more tools, in the same style. The next one is the Fill tool, here called PAINT: a bucket.', at=camp.node(d, 'BUTTON PAINT'), box=(420, 420)); d.wait(2.5)
    d.click(camp.val(d, 'fill.png', 'edit')); d.wait(.6); d.hush()
    with d.cut(): s = camp.Second(d, *AT); s.fit(); blank(d, s)
    d.say('The same piece of wood again. And the same *twelve colors*: that alone makes a family of them.', at=s.chip('m'), box=(900, 1000)); d.wait(3)
    d.say('The outline is the same dark brown, one pixel wide, all around the shape.', at=s.px(1, 3), box=BOX)
    with d.fast(1.6): s.draw(a, 'k')
    d.wait(.8)
    d.say('The *light* comes from one side in every icon. Here: bright metal in the middle and at the rim, dark at the sides.', at=s.px(4, 5), box=BOX)
    with d.fast(1.6): s.draw(a, 'ms')
    d.wait(1)
    d.say('Draw the thing, not the tool: a bucket that runs over. With 11 pixels there is room for *one* idea.', at=s.px(10, 6), box=BOX); d.wait(2.5); d.key('ctrl+s'); d.wait(3)
    d.hush()
    with d.cut(): s.close(); d.click(camp.btn(d, 'INSPECT')); d.wait(.4); d.click(camp.node(d, 'BUTTON MOVE')); d.wait(.8); d.click(camp.val(d, 'move.png', 'edit')); d.wait(.6); s = camp.Second(d, *AT); s.fit(); blank(d, s)
    d.say('MOVE is a compass, in quick motion.', at=s.px(5, 2), box=BOX)
    with d.fast(5): s.draw(campart.ICONS['move'])
    d.wait(1); d.key('ctrl+s'); d.wait(3); d.hush()
    with d.cut():
        s.close()
        for n in campart.ICONS: campart.icon(n).save(camp.TOOLS + n + '.png')
        t = open(camp.CFG, encoding='latin-1').read(); open(camp.CFG, 'w', encoding='latin-1').write(t + '\n'); d.wait(4)
    d.say('And the others, made the same way. The eraser is a marshmallow.', at=camp.node(d, 'BUTTON ERASER'), box=(420, 420)); d.move(camp.node(d, 'BUTTON ERASER')); d.wait(2)
    for n, t in (('TEXT', 'Two logs are a T.'), ('ZOOM', 'A lantern, to look closer.'), ('SPRAY', 'Sparks.'), ('PICKER', 'And a firefly takes the color.')): d.say(t, at=camp.node(d, 'BUTTON ' + n), box=(420, 420)); d.move(camp.node(d, 'BUTTON ' + n)); d.wait(1.6)
    d.say('The rest can wait. An icon you don\'t draw stays the one of DEFAULT, and ICONS=1 has given it the colors of wood.', at=camp.node(d, 'BUTTON LINE B'), box=(420, 620)); d.move(OFF); d.wait(3)
    d.say('What is left? IMAGES lists every picture of this part. Point at a file, and DRAW shows you the button.', at=camp.row(d, 'eraser.png'), box=(760, 560)); d.move(camp.row(d, 'eraser.png')); d.wait(3)
    d.hush()
    with d.cut(): camp.on(d, False)
