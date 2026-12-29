"""EP06: Fill and its leak, the Color Picker, the Eraser in its three ways, TOLERANCE; the house gets its colors."""
from PIL import Image, ImageDraw
TITLE = '06 - Fill, picker and eraser'
WHITE, BLACK, BLUE, RED, GOLD, GREEN, BROWN = 31, 0, 2, 22, 21, 11, 19
TOP = (380, 84)  # a bubble over the canvas, beside the toolbox
SIDE = (1880, 520)  # one beside the canvas
TOLERANCE = 122  # (its number in Tool Options)
LEARN = ['Fill an area', 'Find the leak', 'Take a color', 'Erase to nothing', 'Erase for a moment']
NEXT = ['Colors and the palette strip', 'Zoom and move around', 'Until then: color a page of SAMPLES/COLORING PAGES']
COLORS = dict(G='#55ff55', R='#ff5555', K='#000000', B='#5555ff', W='#ffffff', Y='#ffa800', N='#783c00')
ART = """
.............YY.
.............YY.
......KK........
.....KRRK.......
....KRRRRK......
...KRRRRRRK.....
..KRRRRRRRRK....
.KKKKKKKKKKKK...
..KWWWWWWWWK....
..KWBBWWNNWK....
..KWBBWWNNWK....
..KWWWWWNNWK....
..KWWWWWNNWK....
GGGGGGGGGGGGGGGG
GGGGGGGGGGGGGGGG
................""".split()


def house():  # last episode's, its colors still missing, one pixel of the roof too
    im = Image.new('RGBA', (128, 128)); d = ImageDraw.Draw(im); k = (0, 0, 0, 255)
    d.rectangle((4, 104, 123, 120), outline=k); d.rectangle((24, 60, 83, 104), outline=k)
    d.line((18, 60, 54, 32), fill=k); d.line((54, 32, 90, 60), fill=k); d.line((18, 60, 90, 60), fill=k)
    d.rectangle((32, 70, 50, 88), outline=k); d.line((41, 70, 41, 88), fill=k); d.line((32, 79, 50, 79), fill=k)
    d.rectangle((62, 78, 74, 104), outline=k); d.ellipse((102, 14, 118, 30), outline=k)
    for x in range(71, 74):
        for y in range(40, 52): im.putpixel((x, y), (0, 0, 0, 0))
    d.line((71, 45, 71, 45), fill=k); d.line((73, 47, 73, 47), fill=k)
    return im


def sky():
    im = Image.new('RGBA', (128, 128), (85, 85, 255, 255)); d = ImageDraw.Draw(im)
    for y in range(128):
        for x in range(128):
            if (x + y) % 2 == 0 and y > 40 or y > 80: im.putpixel((x, y), (92, 90, 255, 255))
    for x, y in ((24, 26), (78, 48), (40, 88)):
        for a, b, r in ((0, 0, 8), (10, -4, 10), (22, 0, 8)): d.ellipse((x + a - r, y + b - r, x + a + r, y + b + r), fill='#ffffff')
    return im


def before(d):
    d.new_image('128'); d.picture(house(), 'house')


def film(d):
    p = d.px
    d.move(p(64, 48))
    d.say('The house of the last episode wants its colors. The bucket does that: the [FILL]{gold}.', box=TOP, tail=False); d.wait(1.6)
    d.say('`F` is Fill. *Click* into an area, and it takes your color up to its edges.', at=d.tool('fill'), box=TOP)
    d.click(d.chip(BROWN)); d.key('f'); d.check(TOOL='FILL'); d.click(p(68, 92)); d.wait(.3); d.click(d.chip(GREEN)); d.click(p(110, 112)); d.wait(.5)
    d.say('The *right* button fills with the background color.', box=SIDE, tail=False)
    d.right_click(d.chip(BLUE))
    for q in ((36, 74), (46, 74), (36, 84), (46, 84)): d.right_click(p(*q))
    d.wait(.5)

    d.say('Now the roof ...', box=SIDE, tail=False); d.click(d.chip(RED)); d.click(p(54, 50)); d.wait(1.2)
    d.say('It ran out! Somewhere the line has a **gap**. `Ctrl+Z` takes it back.', box=SIDE, tail=False); d.wait(.8); d.key('ctrl+z'); d.wait(.6); d.hush()
    with d.near(p(72, 46), 3):
        d.say('There it is. One pixel with the Dot, `D`, closes it.', at=p(72, 46), box=(p(72, 46)[0] + 240, p(72, 46)[1] - 160))
        d.click(d.chip(BLACK)); d.key('d'); d.click(p(72, 46)); d.wait(1); d.hush()
    d.say('And once more.', box=SIDE, tail=False); d.key('f'); d.click(d.chip(RED)); d.click(p(54, 50))
    d.click(d.chip(WHITE)); d.click(p(30, 98)); d.click(d.chip(GOLD)); d.click(p(110, 22)); d.wait(.8)

    d.say('`I` is the Color Picker. The *loupe* shows the pixel under it, with its color.', at=d.tool('picker'), box=TOP)
    d.key('i'); d.check(TOOL='PICKER'); d.move(p(60, 54)); d.wait(.7); d.move(p(70, 88), 1); d.wait(.9)
    d.say('A click takes that color to paint with. The right button takes it for the background.', box=SIDE, tail=False); d.click(p(70, 88)); d.wait(.8)
    d.say('Quicker: hold `Alt` with any drawing tool, click a color, let go. The tool stays in your hand.', box=SIDE, tail=False)
    d.key('b'); d.move(p(108, 112)); d.hold('Alt_L'); d.click(p(108, 112)); d.let_go('Alt_L'); d.check(TOOL='BRUSH')
    for x in (10, 16, 94, 101, 116): d.stroke([p(x, 103), p(x + 1, 98)], .3)
    d.wait(.6)

    d.say('`E` is the Eraser. The checkerboard means: *nothing* is there. Not white paint.', at=d.tool('eraser'), box=TOP)
    d.key('e'); d.key(']', 3); d.stroke([p(10, 112), p(60, 112)], 1); d.wait(.9); d.key('ctrl+z'); d.wait(.4)
    d.say('Only for a moment? With the Brush in hand, __hold__ `E` and drag. Let go, and it is the Brush again.', box=SIDE, tail=False)
    d.key('b'); d.move(p(90, 112)); d.hold('e'); d.stroke([p(90, 112), p(118, 112)], .9); d.let_go('e'); d.check(TOOL='BRUSH'); d.wait(.6); d.key('ctrl+z')
    d.key('[', 3); d.wait(.4)
    d.say('Every tool can erase, too: with the *transparent* color in the status bar. More of that in the next episode.', at=d.clear_chip(), box=(380, 1100)); d.move(d.clear_chip()); d.wait(1.6)
    d.hush()

    with d.cut(): d.picture(sky(), 'sky'); d.key('f'); d.click(d.chip(GOLD)); d.move(p(64, 14))
    d.say('One more thing. This sky has two blues that are *nearly* the same. The fill takes only one of them.', box=TOP, tail=False)
    d.click(p(64, 6)); d.wait(1.2); d.key('ctrl+z'); d.wait(.4)
    d.say('[TOLERANCE]{gold} in Tool Options: how different a color may be and still count. Just a little of it ...', at=d.bar(TOLERANCE), box=(d.bar(TOLERANCE)[0] - 200, 260))
    d.click(d.bar(TOLERANCE, 20 / 255)); d.wait(.8); d.click(p(64, 6)); d.wait(1.2)
    d.say('... one click fills all of it. A middle-click on the slider sets it back to 0.', at=d.bar(TOLERANCE), box=(d.bar(TOLERANCE)[0] - 200, 260))
    d.click(d.bar(TOLERANCE, 20 / 255), 2); d.wait(2.4)
    d.say('`F` fills, `I` and `Alt` take a color, `E` erases. Now you can color anything.', box=SIDE, tail=False); d.move(p(120, 120)); d.wait(3)
