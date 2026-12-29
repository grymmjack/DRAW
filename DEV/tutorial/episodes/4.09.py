"""EP4.09: the Warp tool on a pixel face: PUSH, BLOAT, TWIRL, RESTORE, MESH, a selection."""
from PIL import Image, ImageDraw
TITLE = '4.09 - Push pixels about with Warp'
BLACK = 0
TOP = (380, 84)
SIDE = (1880, 760)
ROW = (1180, 700)
LEARN = ['Push a smile', 'Swell and shrink', 'Twirl the hair', 'Bring it back', 'Bend with a mesh']
NEXT = ['Fade things out', 'Transform, five ways to bend']
COLORS = dict(H='#703820', S='#f0b890', K='#282028', W='#ffffff', R='#d04050', B='#4060c0')
ART = """
....HHHHHHHH....
...HHHHHHHHHH...
..HHHHHHHHHHHH..
..HHSSSSSSSSHH..
..HSSSSSSSSSSH..
..HSWWSSSSWWSH..
..SSWKSSSSKWSS..
..SSWWSSSSWWSS..
..SSSSSSSSSSSS..
..SSSSSSSSSSSS..
..SSRSSSSSSRSS..
...SSRRRRRRSS...
...SSSSSSSSSS...
....SSSSSSSS....
...BBBBBBBBBB...
..BBBBBBBBBBBB..""".split()


def face():
    im = Image.new('RGBA', (128, 128), '#88b0c0'); g = ImageDraw.Draw(im)
    g.rectangle((34, 108, 94, 127), fill='#4060c0'); g.rectangle((54, 96, 74, 112), fill='#d89870')
    g.ellipse((30, 18, 98, 106), fill='#f0b890', outline='#703820'); g.pieslice((28, 10, 100, 86), 180, 360, fill='#703820'); g.polygon(((36, 48), (50, 34), (92, 48), (92, 52), (50, 42), (36, 54)), fill='#703820')
    for x in (44, 72): g.ellipse((x, 54, x + 12, 64), fill='#ffffff', outline='#282028'); g.rectangle((x + 5, 57, x + 8, 61), fill='#282028')
    g.line((63, 62, 60, 74, 66, 75), fill='#c08060', width=2); g.line((50, 86, 78, 86), fill='#b03040', width=3); return im


def before(d):
    d.picture(face(), 'face'); d.wait(.4)


def film(d):
    p = d.px; b = d.bar; S = lambda pts, secs, **k: d.stroke([p(*q) for q in pts], secs, **k)
    d.move(p(112, 116))
    d.say('A serious person. [Warp]{gold} moves the pixels that are there; nothing is painted.', box=TOP, tail=False); d.wait(2)
    d.key('alt+w'); d.wait(.6)
    d.say('`Alt+W`. PUSH: take a corner of the mouth, and pull it up.', at=b(239), box=SIDE); d.wait(.5); d.click(b(239)); d.click(b(245, .06)); S([(51, 87), (47, 78)], .9); S([(77, 87), (81, 78)], .9); d.wait(1.4)
    d.say('BLOAT makes the eyes large. __Hold__ the button: the longer, the more.', at=b(242), box=SIDE); d.click(b(242)); S([(49, 59), (51, 60), (49, 59)], 1); S([(78, 59), (79, 60), (78, 59)], 1); d.wait(1.2)
    d.say('With `Shift` it does the opposite: a small nose.', box=SIDE, tail=False); S([(63, 71), (64, 72), (63, 71)], .9, holding=('Shift_L',)); d.wait(1.2)
    d.say('TWIRL for two curls.', at=b(240), box=SIDE); d.click(b(240)); d.click(b(245, .1)); S([(40, 24), (41, 25), (40, 24)], 1.5); S([(88, 24), (87, 25), (88, 24)], 1.5, holding=('Shift_L',)); d.wait(1.2)
    d.say('Too much? RESTORE rubs the picture from before back in, only there.', at=b(243), box=SIDE); d.click(b(243)); S([(80, 18), (96, 20), (80, 26), (98, 32), (88, 14)], 1.8); d.wait(1.4)
    d.say('MESH: a net over the whole picture. Drag its points.', at=b(244), box=SIDE); d.click(b(244)); d.wait(1); S([(43, 85), (34, 94)], .9); S([(85, 85), (94, 94)], .9); d.wait(1)
    d.say('Not one new color in all of this: HARD PIXELS is on. For photos, turn it off.', at=b(248), box=SIDE); d.wait(2.4)
    d.say('`Ctrl+Z`, step by step, and the serious person is back.', box=TOP, tail=False); d.key('ctrl+z', 10, .4); d.wait(2.6)
