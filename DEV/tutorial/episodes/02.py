"""EP02: which file to download, unpacking it, the size of the window, a first picture saved and opened again."""
import math
from PIL import Image
TITLE = '02 - Get DRAW and start it'
RED, BLUE, GOLD = 22, 2, 21
TOP = (380, 84)
SIDE = (1880, 520)
LEARN = ['Which file to download', 'Unpack and start', 'Make it fit', 'Save your work', 'Open it again']
NEXT = ['A tour of the window', 'Brush, Dot and Freehand']
COLORS = dict(K='#000000', B='#5555ff', W='#ffffff', G='#a8a8a8', Y='#ffa800')
ART = """
.......YY.......
.......YY.......
.......YY.......
.......YY.......
....YYYYYYYY....
.....YYYYYY.....
......YYYY......
.......YY.......
................
.KKKKKKKKKKKKKK.
.KBBBBBBBBBBBBK.
.KBWWWWWWWWWWBK.
.KBWWWWWWWWWWBK.
.KBBBBBBBGGBBBK.
.KKKKKKKKKKKKKK.
................""".split()


def before(d):
    pass


def film(d):
    d.card('github.com/grymmjack/DRAW/releases', ['Windows: DRAW-win-x64', 'macOS: DRAW-osx-x64', 'Linux: DRAW-lnx-x64'])
    d.card('Then', ['Unpack all of it', 'Keep the ASSETS folder beside the program', 'Start DRAW'])
    d.card('On a Mac', ['If macOS blocks DRAW:', 'open INSTALL and read MAC-USERS-README', 'It is two commands, one time'])
    with d.cut(): d.picture(Image.new('RGBA', (16, 16)), 'Pictures'); d.new_image('64')  # (the folder that Ctrl+S will show)
    p = d.px
    d.move(p(32, 26)); d.wait(.4)
    d.say('Here it is. DRAW has picked a size that fits your screen.', box=TOP, tail=False); d.wait(2)
    d.say('Too small, or too large? `Ctrl+,` opens the [SETTINGS]{gold} ...', box=TOP, tail=False); d.key('ctrl+comma'); d.wait(1.4)
    d.say('... and UI SCALE makes everything larger. 0 lets DRAW pick.', at=(1283, 302), box=(1300, 84)); d.move((1283, 302)); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('`Alt+Enter` is the full screen, and back.', box=TOP, tail=False); d.wait(2)

    d.say('Now a first picture. `Ctrl+N`, and a double-click on 64 x 64.', box=TOP, tail=False); d.new_image('64'); d.wait(.3)
    d.say('Hold the left button and draw. Anything!', box=TOP, tail=False)
    d.key('b'); d.key(']', 2); d.click(d.chip(GOLD)); d.stroke([p(32 + 20 * math.cos(i / 30 * math.pi), 32 + 20 * math.sin(i / 30 * math.pi)) for i in range(62)], 2)
    d.click(d.chip(BLUE)); d.click(p(25, 26)); d.click(p(39, 26)); d.click(d.chip(RED)); d.stroke([p(32 - 11 * math.cos(i / 20 * math.pi), 37 + 8 * math.sin(i / 20 * math.pi)) for i in range(21)], 1); d.wait(.6)
    d.say('`Ctrl+S` saves it. Type a name that ends in `.draw`: that keeps **everything**, the layers too.', box=TOP, tail=False); d.key('ctrl+s'); d.wait(1.4)
    d.key('ctrl+a'); d.type('first.draw', 160); d.wait(1.6); d.key('Return', 2, .8); d.wait(1)
    d.say('DRAW has also filmed how you drew it. Keep that in the file? Yes, `Enter`.', box=TOP, tail=False); d.wait(1.4); d.key('Return'); d.wait(1.2)
    d.say('Saved. Tomorrow, `Alt+1` opens the last picture again.', box=TOP, tail=False)
    d.new_image('64'); d.wait(.8); d.key('alt+1'); d.wait(1.6)
    d.say('There it is. You are ready to go.', box=SIDE, tail=False); d.move(p(56, 56)); d.wait(3)
