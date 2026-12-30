"""EP7.08: Move Brush: a line, EASE BOTH, a drawn path, SIZE and OPACITY from - to, TURN Y on a coin; AnimPaint in real time."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from castle import castle, flag, W, H
TITLE = '7.08 - Send it along a path'
SIDE = (1560, 860)
LOW = (420, 1080)
LEARN = ['Move Brush', 'Start and end slowly', 'A path you draw', 'Turn, grow and fade', 'Paint in real time']
NEXT = ['Clips that keep playing', 'One drawing that moves', 'Save it as a GIF']
COLORS = dict(N='#141432', G='#66667f', M='#ffffcc', K='#000000', p='#7878c8', Y='#ffff55', E='#1e321e', V='#5a4678', R='#ff5555')
ART = """
NNNNNNNNNNNMMNNN
NNNNNNNNNNNMMNNN
NNNNNNpppNNNNNNN
NNNNpNNNNpNNNNNN
NNNpNNNNNNpNVNVN
NNpNNNNNNNNVVVVV
NpNNNNNNNNNNVKVK
pNNNNNNNNNNNVVVV
NNNNNNNNNNNNNVNN
GNGNGNNNNNGNGNGN
GGGGGNNNNNGGGGGN
GGGGGGNGNGGGGGGG
GGKGGGGGGGGGKGGG
GGKGGGGKKGGGKGGG
GGGGGGGKKGGGGGGG
EEEEEEEEEEEEEEEE""".split()


def before(d):
    d.sheet((W, H), 24, 12, ('CASTLE', castle()), ('FLAG', [flag(f % 4) for f in range(24)]), name='castle', cols=5)
    d.right_click(d.bin(1)); d.wait(1); d.click(d.bin_menu('ANIMBRUSH-PACK')); d.wait(1.4); d.key('Escape'); d.wait(.4)
    d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.key('KP_End'); d.key('ctrl+shift+n'); d.wait(.6); d.rename('', 'BAT'); d.wait(.4); d.move((2000, 1150))


def film(d):
    q, b, m = d.pane, d.bin, d.mrow
    def play(s=3.4): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    def path(pts, s=1.4): d.stroke([q(*p) for p in pts], s); d.wait(1)
    arc = [(6, 22), (18, 10), (32, 6), (46, 12), (58, 20), (72, 16), (88, 6)]
    d.say('The castle once more. A bat should fly *across* it, so: bin 7 of the brushes that move.', at=b(7), box=LOW); d.click(b(7)); d.wait(.6)
    d.say('ANIM > MOVE BRUSH > ==START==. The Animation panel shows the move.', box=SIDE, tail=False); d.menu('anim', 'MOVE BRUSH', 'START'); d.wait(1)
    d.say('Drag from left to right. A ghost of every step, and one dot for each frame. Again, for another way.', at=q(48, 20), box=SIDE); path([(6, 30), (90, 30)], 1); path([(6, 22), (90, 8)], 1)
    d.say('EASE, ==BOTH==: slow at the start and at the end. The dots are closer there.', at=m('EASE', chip=3, of=4), box=SIDE); d.click(m('EASE', chip=3, of=4)); d.wait(1.4)
    d.say('`Enter` puts it into the frames, the wings beat as it goes.', box=SIDE, tail=False); d.move(q(48, 60)); d.key('Return'); d.wait(.8); play()
    d.say('Not good? `Ctrl+Z`, *one* step for the whole flight.', box=SIDE, tail=False); d.key('ctrl+z'); d.wait(1)
    d.say('START again, PATH: ==DRAWN==. Now it follows your hand.', at=m('PATH', chip=1), box=SIDE); d.menu('anim', 'MOVE BRUSH', 'START'); d.wait(.8); d.click(m('PATH', chip=1)); d.wait(.4); path(arc, 2)
    d.say('SIZE, 20 to 100, and OPACITY, 0 to 100: it comes from far away.', at=m('SIZE'), box=SIDE); d.mput('SIZE', 2, 20); d.mput('OPACITY', 2, 0); d.wait(1); d.move(q(48, 60)); d.key('Return'); d.wait(.8); play()
    d.say('A star, bin 4. ==RESET== first, or it keeps the settings of the bat.', at=b(4), box=LOW); d.click(b(4)); d.wait(.5); d.menu('anim', 'MOVE BRUSH', 'START'); d.wait(.8); d.click(m('MOVEBTN', chip=1, of=4)); d.wait(.6)
    d.say('PATH: ==LINE==, and ==TURN==, the third box: 360. It spins as it falls.', at=m('TURN', 3), box=SIDE); d.click(m('PATH', chip=0)); path([(54, 4), (92, 21)], 1); d.mput('TURN', 3, 360); d.wait(1); d.move(q(48, 60)); d.key('Return'); d.wait(.8); play()
    d.say('Bin 5, a firefly.', at=b(5), box=LOW); d.click(b(5)); d.wait(.5)
    d.say('ANIM > ==ANIMPAINT==. Press, and the frames *run while you draw*: it is where your hand was, at each moment.', at=q(30, 50), box=SIDE); d.menu('anim', 'ANIMPAINT'); d.wait(.8); path([(28, 54), (34, 46), (40, 54), (47, 44), (54, 53), (60, 45), (66, 54), (70, 48)], 2.2); d.wait(.6); d.key('Escape'); d.wait(.6); play()
    d.say('And the whole window, `.` on the number pad.', box=SIDE, tail=False); d.wait(.6); d.hush(); d.key('KP_Delete'); d.wait(7); d.key('Escape'); d.wait(.6)
