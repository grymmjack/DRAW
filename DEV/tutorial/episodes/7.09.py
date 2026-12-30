"""EP7.09: clip layers: the reef's fish placed as a clip, its modes, EVERY, moved with V, its bar on the X-sheet, a second fish from the same source, an X lane, EDIT CLIP CELS, BAKE."""
from PIL import Image, ImageDraw
import os, random, shutil
TITLE = '7.09 - Clips that keep playing'
SIDE = (1560, 860)
LOW = (420, 1080)
W, H = 96, 64
LEARN = ['Place a clip', 'Loop, bounce, once', 'When it starts', 'Many from one', 'Change all of them']
NEXT = ['One drawing that moves', 'Sound for your animation', 'A brush that moves']
COLORS = dict(B='#1e5a96', b='#2878b4', O='#ff8c1e', W='#ffffff', K='#101030', G='#3c9646', S='#c8aa6e', Y='#ffff55')
ART = """
bbbbbbbbbbbbbbbb
BBBBBBBBBBBBBBBB
BBBOOOOOBBBOBBBB
BBOOOYOOOBOOBBBB
BOKOOYOOOOOOBBBB
BOOOOYOOOOOOBBBB
BBOOOYOOOBOOBBBB
BBBOOOOOBBBOBBBB
BBBBBBBBBBBBBBBB
BBBBOBBBOOOOOBBG
BGBBOOBOOOYOOOBG
BGBBOOOOOOYOOKOG
GGBBOOBOOOYOOOBG
GBBBOBBBOOOOOBGG
GGBBBBBBBBBBBBGB
SSSSSSSSSSSSSSSS""".split()


def pond():
    im = Image.new('RGBA', (W, H)); g = ImageDraw.Draw(im); r = random.Random(4)
    for y in range(H): g.line([0, y, W, y], fill=(20 + (H - y) // 4, 60 + (H - y) // 2, 130 + (H - y) // 2))
    for x in range(0, W, 7): g.line([x + r.randrange(4), 2 + x % 3, x + 5, 2 + x % 3], fill='#a0dcff')
    g.polygon([(0, 64), (0, 56), (20, 53), (50, 57), (80, 52), (96, 55), (96, 64)], fill='#c8aa6e')
    for x in (5, 9, 14, 78, 84, 90):
        h = r.randrange(12, 26)
        for y in range(h): g.point((x + (y // 3) % 3 - 1, 57 - y), fill='#3c9646'); g.point((x + 1 + (y // 3) % 3 - 1, 57 - y), fill='#28783c')
    for x, y in ((30, 58), (56, 60), (66, 57)): g.ellipse([x, y - 3, x + 6, y + 2], fill='#78788c'); g.line([x + 1, y - 2, x + 3, y - 3], fill='#a0a0b4')
    return im


def before(d):
    to = os.path.join(d.home, '.local/share/DRAW/DRAWER-SETS'); os.makedirs(to, exist_ok=True); shutil.copy('SAMPLES/ANIMPROJECTS/reef/reef-pack.dset', os.path.join(to, 'REEF.dset'))
    d.sheet((W, H), 16, 8, ('POND', pond()), name='pond', cols=5)
    d.right_click(d.bin(1)); d.wait(1); d.click(d.bin_menu('REEF')); d.wait(1.4); d.key('Escape'); d.wait(.4)
    d.key('KP_Insert'); d.wait(.6)
    if d.state('ANIMXS')[1] == '0': d.key('KP_Up'); d.wait(.6)
    d.taller(3); d.key('KP_End'); d.wait(.4); d.move((2000, 1150))


def film(d):
    q, x, b, m, L = d.pane, d.xcell, d.bin, d.mrow, d.xlane
    def play(s=3): d.key('KP_Enter'); d.wait(s); d.key('KP_Enter'); d.key('KP_End'); d.wait(.4)
    d.say('A pond, 16 frames, and nobody lives in it. Bin 4: a fish of four cels.', at=b(4), box=LOW); d.click(b(4)); d.wait(.8)
    d.say('ANIM > CLIP LAYER > ==PLACE ANIMBRUSH AS CLIP==, and a click in the water.', at=q(26, 22), box=SIDE); d.menu('anim', 'CLIP LAYER', 'PLACE'); d.wait(.6); d.click(q(26, 22)); d.wait(1)
    d.say('Not a stamp: a layer that *plays*, to the end, by itself.', box=SIDE, tail=False); play(4)
    n = 'FISH'; d.rename('', n)
    d.say('Its settings are in the Animation panel. ==PING==: there and back. ==ONCE==: four cels, and it is gone.', at=m('MODE', chip=1, of=5), box=SIDE); d.click(m('MODE', chip=1, of=5)); d.wait(.4); play(2.6); d.click(m('MODE', chip=2, of=5)); d.wait(.4); play(2.6); d.click(m('MODE', chip=0, of=5)); d.wait(.6)
    d.say('LOOP again, and ==EVERY== 2: each cel stays for two frames. A calmer fish.', at=m('CEL', 3), box=SIDE); d.mput('CEL', 3, 2); play()
    d.say('The *Move tool*, `V`: pull it to another place, and all the frames follow.', at=q(26, 22), box=SIDE); d.key('v'); d.wait(.4); d.stroke([q(26, 22), q(18, 16)], .9); d.wait(.8)
    d.say('On the X-sheet it is a ==bar==. Its left end, to frame 5: that is when it comes.', at=x(n, 8), box=SIDE); d.stroke([x(n, 1, .35), x(n, 5, .35)], 1.1); d.wait(1); d.key('ctrl+z'); d.wait(.6)
    d.say('It should swim. The arrow, + LANE, ==X==: 0 on frame 1, 60 on frame 16.', at=d.xname(n, 'arrow'), box=SIDE); d.click(d.xname(n, 'arrow')); d.wait(.6); d.lane(n, 'X', 1); d.xkey(n, 'X', 16, 60); play(4)
    d.say('Another fish: `Ctrl+Shift+D`. It plays the *same* cels, but its settings are its own.', at=d.layer(n), box=SIDE); d.click(d.layer(n)); d.wait(.3); d.key('ctrl+shift+d'); d.wait(1)
    n2 = next(l.split(' ', 3)[3].strip() for l in open(d.dump, encoding='latin-1') if l.startswith('LAYERN ') and 'POND' not in l and l.split(' ', 3)[3].strip() != n)
    d.say('==FLIP X==, start with cel 3, and its lane the other way: from 60 to 0.', at=m('FLIP', chip=0, of=3), box=SIDE); d.click(m('FLIP', chip=0, of=3)); d.wait(.5); d.mput('CEL', 2, 3)
    d.click(d.xname(n2, 'arrow')) if not any(p[1] == d._slot(n2) for p in d._lines('ANIMXSLN')) else None; d.wait(.5); d.xkey(n2, 'X', 1, 60); d.xkey(n2, 'X', 16, 0); d.key('KP_End'); d.wait(.3)
    d.key('v'); d.wait(.3); d.stroke([q(78, 16), q(78, 36)], .8); d.wait(.6); play(4)
    d.say('Two fish, ==one source==. ANIM > CLIP LAYER > ==EDIT CLIP CELS==: its four cels, on frames 1 to 4, to paint on.', box=SIDE, tail=False); d.menu('anim', 'CLIP LAYER', 'EDIT CLIP CELS'); d.wait(1.2)
    e = d._lines('CLIPE'); px, py = int(e[0][3]), int(e[0][4])
    d.say('`Ctrl+B` puts the fish out of the hand. The brush, blue, and a stripe on each of the four: `5` on the number pad is the next frame.', at=q(px + 7, py + 3), box=SIDE); d.key('b'); d.wait(.3); d.key('ctrl+b'); d.wait(.6); d.click(d.chip(1)); d.wait(.4)
    for f in range(4):
        d.stroke([q(px + 7, py + 2), q(px + 7, py + 5)], .4); d.wait(.5)
        if f < 3: d.key('KP_Begin'); d.wait(.5)
    d.say('CLIP LAYER > ==APPLY CEL EDITS==. *Both* have it.', box=SIDE, tail=False); d.menu('anim', 'CLIP LAYER', 'APPLY CEL'); d.wait(1); d.key('KP_End'); play(4)
    d.say('A clip is not painted on: DRAW says so. ==BAKE== makes it a layer of pixels, when you are through with it.', at=m('FLIP', chip=2, of=3), box=SIDE); d.click(d.layer(n2)); d.wait(.4); d.key('b'); d.wait(.3); d.click(q(50, 30)); d.wait(1.4); d.click(m('FLIP', chip=2, of=3)); d.wait(1.4)
    d.say('Two seconds of a pond, and you drew *four small stripes*.', box=SIDE, tail=False); play(3)
