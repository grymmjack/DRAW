"""EP22: NEW ANIMATION, frames on one sheet, the frame keys, the lightbox, a bouncing ball, play, the Animation panel."""
TITLE = '22 - Your first animation'
RED, WHITE, DARK = 22, 31, 10
TOP = (380, 84)
SIDE = (1880, 520)
LEARN = ['What a frame is', 'Start an animation', 'Step and play', 'Faster and slower', 'Add a frame']
NEXT = ['See the frame before', 'Save it as a GIF']
COLORS = dict(K='#000000', R='#ff5555', D='#a80000', W='#ffffff', G='#55555f')
ART = """
................
.....KKKKKK.....
...KKRRRRRRKK...
..KRRWWRRRRRRK..
..KRWWRRRRRRRK..
.KRRWRRRRRRRRRK.
.KRRRRRRRRRRRRK.
.KRRRRRRRRRRRRK.
.KRRRRRRRRRRRDK.
.KRRRRRRRRRRRDK.
..KRRRRRRRRRDK..
..KRRRRRRRRDDK..
...KKRRRRDDKK...
.....KKKKKK.....
................
...GGGGGGGGGG...""".split()
TOPS = [2, 4, 9, 16, 21, 16, 9, 4]


def ball(d, i):
    """The ball of frame i (0 ...) on the sheet, three frames in a row."""
    x, y = i % 3 * 32, i // 3 * 32 + TOPS[i]; flat = i == 4
    d.stroke([d.px(x + 10 - 2 * flat, y + 2 * flat), d.px(x + 20 + 2 * flat, y + 9)], .5)


def film(d):
    d.move((1100, 700))
    d.say('A film is only pictures, one after the other. Each is a **frame**.', box=TOP, tail=False); d.wait(1.8)
    d.say('FILE > NEW ANIMATION. Its size, how many, how fast: `32x32 8 @10`.', box=TOP, tail=False); d.menu('file', 'NEW ANIMATION'); d.wait(1); d.key('ctrl+a'); d.type('32x32 8 @10', 130); d.wait(1); d.key('Return'); d.wait(1.6)
    p = d.px
    d.say('Eight empty frames, on *one* picture. The blue box is the frame you are in.', at=p(16, 1), box=(1880, 300)); d.wait(2)
    d.say('Frame 1: a ball, up in the air.', box=SIDE, tail=False); d.key('Shift_L+c'); d.click(d.chip(RED)); ball(d, 0); d.wait(.8)
    d.say('`5` on the number pad is the next frame, `4` the one before. (Or `Alt+.` and `Alt+,`)', box=SIDE, tail=False); d.key('alt+period'); d.wait(.8); d.key('alt+comma'); d.wait(.8); d.key('alt+period'); d.wait(.8)
    d.say('The ball again, a little lower. And again, down to the floor: there it is flat for a moment.', box=SIDE, tail=False); ball(d, 1)
    for i in (2, 3, 4): d.key('alt+period'); d.wait(.4); ball(d, i)
    d.wait(.6)
    d.say('Then the same way up.', box=SIDE, tail=False)
    for i in (5, 6, 7): d.key('alt+period'); d.wait(.3); ball(d, i)
    d.wait(.8)

    d.say('`0` on the number pad: the [LIGHTBOX]{gold}, with the frame before and after beside each other.', box=TOP, tail=False); d.key('KP_Insert'); d.wait(1.2); d.key('KP_Begin', 3, .6); d.wait(.6)
    d.say('`Enter` on the number pad plays it. It bounces!', box=TOP, tail=False); d.key('KP_Enter'); d.wait(4); d.key('KP_Enter'); d.wait(.5); d.key('KP_Insert'); d.wait(.8)

    d.say('VIEW > PANELS > ANIMATION PANEL has the same as buttons.', box=TOP, tail=False); d.menu('view', 'PANELS', 'ANIMATION'); d.wait(1.4)
    d.say('FPS: frames in a second. Fewer is slow ...', at=d.animation('fps-'), box=TOP); d.click(d.animation('nav', 2)); d.wait(.6)
    for _ in range(5): d.click(d.animation('fps-')); d.wait(.1)
    d.wait(2.4)
    d.say('... more is fast.', at=d.animation('fps+'), box=TOP)
    for _ in range(11): d.click(d.animation('fps+')); d.wait(.1)
    d.wait(2.4)
    d.say('PING plays there and back.', at=d.animation('loop', 2), box=TOP); d.click(d.animation('loop', 2)); d.wait(2.4); d.click(d.animation('loop', 0)); d.click(d.animation('nav', 2)); d.wait(.4)
    d.say('`+` on the number pad adds a frame, a copy of the last one. `Ctrl+Z` takes it back.', box=TOP, tail=False); d.key('KP_Add'); d.wait(1.6); d.key('ctrl+z'); d.wait(1.2)

    d.say('And `.` on the number pad: the whole window for your film.', box=TOP, tail=False); d.wait(1.6); d.hush(); d.key('KP_Delete'); d.wait(5); d.key('Escape'); d.wait(.6)
    d.say('`Ctrl+S`: the frames are kept in the file. Your first animation!', box=TOP, tail=False); d.move((2000, 1100)); d.wait(3)
