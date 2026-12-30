"""EP7.07: AnimBrushes: the pack from the Drawer, EVERY FRAME AT ONCE, Alt+] out of step, PICK UP of four frames, a bin of one's own, one cel for each click."""
from PIL import Image, ImageDraw
import os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from castle import castle, flag, W, H
TITLE = '7.07 - A brush that moves'
SIDE = (1560, 760)
LOW = (420, 1080)
LEARN = ['Ready-made ones', 'Stamp all frames', 'Out of step', 'Pick up your own', 'Keep it in a bin']
NEXT = ['Send it along a path', 'Clips that keep playing', 'Your brush drawer']
COLORS = dict(N='#141432', G='#66667f', D='#44445a', O='#ff8c1e', Y='#ffff55', K='#1e1428', M='#ffffcc', R='#ff5555', W='#dddddd')
ART = """
NNNNNNNNNNNNNNNN
NNNNNNNNNNMMMNNN
NNRRNNNNNNMMMNNN
NNWRRNNNNNMMMNNN
NNWNNNNNNNNNNNNN
GNGNGNNNNNNGNGNG
GGGGGNNNNNNGGGGG
GDGGGNNYNNNGGDGG
GGGGGGYOYGGGGGGG
GGDGGGOYOGGGDGGG
GGGGDGGOGGDGGGGG
GGGGGGGDGGGGGGGG
GDGGKKGDGGKKGGDG
GGGGKKGGGGKKGGGG
GGDGKKGDGGKKGDGG
GGGGKKGGGGKKGGGG""".split()


def meadow():
    im = Image.new('RGBA', (160, 100), '#8cc8ff'); g = ImageDraw.Draw(im); r = random.Random(2)
    g.ellipse([-30, 54, 90, 130], fill='#55aa55'); g.ellipse([60, 60, 200, 140], fill='#3c963c')
    for _ in range(26):
        x, y = r.randrange(6, 154), r.randrange(76, 97); c = r.choice(('#ff5555', '#ffff55', '#ffffff', '#ff8cff')); g.line([x, y, x, y + 4], fill='#1e641e'); g.rectangle([x - 1, y - 1, x + 1, y + 1], fill=c)
    return im


def before(d):
    d.sheet((W, H), 24, 12, ('CASTLE', castle()), ('FLAG', [flag(f % 4) for f in range(24)]), name='castle', cols=5)
    d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.taller(2); d.click(d.layer('CASTLE')); d.key('KP_End'); d.key('b'); d.wait(.4); d.move((2000, 1150))


def film(d):
    q, x, b = d.pane, d.xcell, d.bin
    def new(n): d.key('ctrl+shift+n'); d.wait(.6); d.rename('', n)
    def play(s=3.4): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('A castle at night, 24 frames. It is dark in there, and only the flag moves.', box=SIDE, tail=False); play(2.6)
    d.say('The ==Drawer==. Right-click a bin, and take the set ANIMBRUSH-PACK: fifteen brushes that *move*.', at=b(1), box=LOW); d.right_click(b(1)); d.wait(1); d.click(d.bin_menu('ANIMBRUSH-PACK')); d.wait(1.8); d.key('Escape'); d.wait(.5)
    d.say('Rest the pointer on one, and it plays. A click takes it: the torch.', at=b(1), box=LOW); d.move(b(2)); d.wait(2); d.move(b(1)); d.wait(2); d.click(b(1)); d.wait(.5)
    d.say('ANIM > ANIMBRUSH > ==STEP: EVERY FRAME AT ONCE==. A new layer, one click on the wall.', at=q(32, 44), box=SIDE); d.menu('anim', 'ANIMBRUSH', 'STEP: EVERY'); d.wait(.5); new('TORCHES'); d.click(q(32, 44)); d.wait(1)
    d.say('It burns on all 24 frames.', box=SIDE, tail=False); play()
    d.say('The second one: `Alt+]` twice first. It starts two cels later, so they are ==out of step==, as real fire is.', at=q(64, 44), box=SIDE); d.key('alt+bracketright', 2, .4); d.click(q(64, 44)); d.wait(.8); play()
    d.say('Bin 4, stars, and bin 7, a bat. Each one starts somewhere else.', at=b(4), box=LOW); new('SKY'); d.click(b(4)); d.wait(.4)
    for i, p in enumerate(((32, 8), (66, 18), (8, 12), (90, 20))): d.click(q(*p)); d.wait(.4); d.key('alt+bracketright', 1 + i % 2, .3)
    d.click(b(7)); d.wait(.4); d.click(q(38, 22)); d.wait(.6); play()
    d.say('Now one of your own. The flag has four frames: click 1 in the top row, `Shift` and 4.', at=x('#', 2), box=SIDE); d.click(d.layer('FLAG')); d.wait(.4); d.click(x('#', 1)); d.hold('shift'); d.click(x('#', 4)); d.let_go('shift'); d.wait(.6)
    d.say('`M`, a box around it, and ANIM > ANIMBRUSH > ==PICK UP==: the same place, from each of them.', at=q(88, 12), box=SIDE); d.key('m'); d.wait(.4); d.stroke([q(81, 5), q(94, 21)], 1); d.wait(.5); d.menu('anim', 'ANIMBRUSH', 'PICK UP'); d.wait(.9)
    d.say('It hangs on your pointer. A new layer, a click: a flag for the *other* tower.', at=q(14, 14), box=SIDE); new('FLAG 2'); d.click(q(18, 13)); d.wait(.8); play()
    d.say('`Shift`-click an empty bin: it is *kept*. The film strip says that it moves.', at=b(16), box=LOW); d.hold('shift'); d.click(b(16)); d.let_go('shift'); d.wait(1); d.move(b(16)); d.wait(2)
    d.say('Quicker: `M`, and hold `B` while you drag the box. Let go, and it *is* a brush.', at=q(88, 12), box=SIDE); d.click(d.layer('FLAG')); d.wait(.3); d.key('m'); d.wait(.4); d.hold('b'); d.stroke([q(81, 5), q(94, 21)], 1); d.wait(.3); d.let_go('b'); d.wait(.5); d.move(q(48, 28)); d.wait(1.4)
    d.hush()
    with d.cut(): d.key('KP_Insert'); d.wait(.6); d.picture(meadow(), 'MEADOW'); d.move((2000, 1150)); d.wait(.6)
    p = d.px
    d.say('In a picture without frames, each click is the ==next cel==: bin 14, a butterfly.', at=b(14), box=LOW); d.click(b(14)); d.wait(.5)
    for v in ((24, 50), (44, 34), (66, 44), (88, 26), (110, 38), (134, 22)): d.click(p(*v)); d.wait(.5)
    d.move(p(150, 60)); d.wait(1.2)
