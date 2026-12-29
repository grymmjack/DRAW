"""EP08: the wheel, moving the picture, Z with a digit, a box, back to the whole; a face gets its eyes."""
from PIL import Image, ImageDraw
TITLE = '08 - Zoom and move around'
WHITE, BLACK, BLUE = 31, 0, 2
TOP = (380, 84)
SIDE = (1880, 520)
LEARN = ['Zoom with the wheel', 'Move the picture', 'Jump to a size', 'Zoom to a spot', 'Back to the whole']
NEXT = ['Preview and full screen', 'True pixels and an old screen', 'Undo and the history']
COLORS = dict(K='#000000', H='#783c00', S='#ffc896', W='#ffffff', B='#0050ff', M='#c83c3c')
ART = """
................
....HHHHHHHH....
...HHHHHHHHHH...
..HHHHHHHHHHHH..
..HHSSSSSSSSHH..
..HSSSSSSSSSSH..
..HSWWSSSSWWSH..
..HSWBSSSSWBSH..
..SSSSSSSSSSSS..
..SSSSSSSSSSSS..
...SSSSSSSSSS...
...SSMMMMMMSS...
....SSSSSSSS....
.....SSSSSS.....
......SSSS......
................""".split()
EYES = ((50, 60), (78, 60))


def face():
    im = Image.new('RGBA', (128, 128), (60, 90, 120, 255)); d = ImageDraw.Draw(im)
    skin, dark, hair, line = '#ffc896', '#e0a070', '#783c00', '#4a2400'
    d.rectangle((54, 96, 74, 127), fill=dark); d.rectangle((24, 114, 104, 127), fill='#2f8f4f'); d.polygon((54, 114, 74, 114, 64, 124), fill=dark)
    d.ellipse((26, 14, 102, 90), fill=hair); d.ellipse((32, 26, 96, 104), fill=skin); d.pieslice((28, 14, 100, 66), 180, 360, fill=hair)
    for x in range(34, 96, 10): d.polygon((x, 40, x + 10, 40, x + 5, 47), fill=hair)
    d.ellipse((26, 58, 36, 74), fill=skin); d.ellipse((92, 58, 102, 74), fill=skin)
    for x, _ in EYES: d.line((x - 7, 51, x + 7, 51), fill=line, width=2)
    d.line((64, 62, 61, 74), fill=dark, width=2); d.line((61, 74, 66, 75), fill=dark, width=2)
    d.arc((50, 74, 78, 92), 20, 160, fill='#c83c3c', width=3)
    d.ellipse((38, 72, 48, 80), fill='#ffb08a'); d.ellipse((80, 72, 90, 80), fill='#ffb08a')
    return im


def before(d):
    d.picture(face(), 'face')


def film(d):
    p = d.px
    zoom = lambda: int(d.state('VIEW')[0])
    d.move(p(50, 60))
    d.say('A face, but nobody looks out of it. For the eyes we have to get closer.', box=TOP, tail=False); d.wait(2)
    d.say('Turn the **wheel**: DRAW goes in where the pointer is, and out again.', box=TOP, tail=False)
    d.wheel(True, 4, .4); d.wait(.5); d.wheel(False, 4, .4); d.wait(.4); d.wheel(True, 5, .3); d.wait(.4)
    d.say('Hold `Space` and drag: you move the picture, with any tool in hand. The middle button does it too.', box=TOP, tail=False)
    d.hold('space'); c = (1100, 700); d.stroke([c, (c[0] - 300, c[1] + 160)], .9); d.stroke([(c[0] - 300, c[1] + 160), c], .9); d.let_go('space'); d.wait(.4)
    d.say('`Shift` and the wheel: up and down.', box=TOP, tail=False); d.hold('Shift_L'); d.wheel(True, 4, .2); d.wheel(False, 4, .2); d.let_go('Shift_L'); d.wait(.4)

    d.say('Know the size you want? Hold `Z` and press a digit: `4` is 400 percent, `1` is 100.', box=TOP, tail=False)
    for n in '4', '1', '6': d.hold('z'); d.key(n); d.let_go('z'); d.wait(.8)
    d.key('ctrl+0'); d.wait(.4)
    d.say('`Ctrl+0`: 100 percent, in the middle.', box=TOP, tail=False); d.wait(1)
    d.key('b')
    d.say('Or tap `Z`, the Zoom tool, and drag a box round the place. It fills the window.', at=d.tool('zoom'), box=TOP)
    d.key('z'); d.stroke([p(40, 52), p(88, 70)], 1.1); d.wait(.8)

    d.say('Now there is room for an eye: white, blue, black, one pixel at a time.', box=(1880, 180), tail=False)
    d.key('b'); d.check(TOOL='BRUSH')
    with d.fast(2):
        for x, y in EYES:
            d.click(d.chip(WHITE))
            for dy, w in (-3, 3), (-2, 5), (-1, 6), (0, 6), (1, 6), (2, 5), (3, 3): d.stroke([p(x - w, y + dy), p(x + w, y + dy)], .3)
            d.click(d.chip(BLUE))
            for dy, w in (-3, 1), (-2, 2), (-1, 3), (0, 3), (1, 3), (2, 2), (3, 1): d.stroke([p(x - w, y + dy), p(x + w, y + dy)], .25)
            d.click(d.chip(BLACK))
            for dy in (-1, 0, 1): d.stroke([p(x - 1, y + dy), p(x + 1, y + dy)], .2)
            d.click(d.chip(WHITE)); d.click(p(x + 1, y - 1)); d.wait(.3)
    d.say('`Ctrl+-` and `Ctrl+=` go a step at a time, from the keyboard.', box=(1880, 180), tail=False)
    for _ in range(4): d.key('ctrl+minus'); d.wait(.35)
    for _ in range(2): d.key('ctrl+equal'); d.wait(.35)
    d.say('And `Ctrl+0` for the whole picture. Hello!', box=TOP, tail=False); d.key('ctrl+0'); d.wait(1.6); d.hold('z'); d.key('3'); d.let_go('z')
    d.say('Go in close to draw, go back to see it. All the time.', box=SIDE, tail=False); d.move(p(120, 110)); d.wait(3.4)
