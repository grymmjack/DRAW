"""EP6.03: a HIGH SCORES box out of characters: the Character Map, Character Mode, shades on the F-keys, a heart, Alt+U, a frame with the Rectangle."""
from PIL import Image
TITLE = '6.03 - The Character Map'
TOP = (1000, 300)
SIDE = (400, 130)
LEARN = ['See every character', 'Signs no key has', 'Make them bigger', 'Character Mode', 'Shades on F1-F4', 'Frames of characters']
NEXT = ['ANSI art, your first screen', 'Write on your picture', 'C64 screens with PETSCII']
COLORS = dict(N='#101028', B='#3050c0', G='#ffb020', R='#ff4040', W='#e8e8f0')
ART = """
BNBNBNBNBNBNBNBN
NNNNNNNNNNNNNNNB
BNNNNNNNNNNNNNNN
NNGGGGGGGGGGGNNB
BNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNB
BNNRRNRRNNNNNNNN
NNRRRRRRRNWWWNNB
BNRRRRRRRNNNNNNN
NNNRRRRRNNWWWWNB
BNNNRRRNNNNNNNNN
NNNNNRNNNNWWNNNB
BNNNNNNNNNNNNNNN
NNNNNNNNNNNNNNNB
BNNNNNNNNNNNNNNN
NBNBNBNBNBNBNBNB""".split()


def before(d): d.picture(Image.new('RGBA', (320, 192), '#101028'), 'SCORES')


def film(d):
    p = d.px; g = d.glyph
    cell = lambda c, r: p(c * 8 + 4, r * 16 + 8)
    d.move(p(160, 100))
    d.say('A heart, a note, half a block: not one of them is on your keyboard. `T`, and a font with all the *old* signs: QB64 8x16.', at=d.text_bar(), box=(1300, 760)); d.key('t'); d.wait(.6); d.font('', 'QB64 8x16', .5); d.wait(.6)
    d.say('`Ctrl+M`: the **Character Map**. All ==256== of them.', box=SIDE, tail=False); d.key('ctrl+m'); d.wait(1.8)
    d.say('Rest on one, and the status bar tells its number and its size. `Ctrl+wheel` makes them bigger.', at=g(3), box=SIDE); d.move(g(3)); d.wait(2); d.hold('ctrl'); d.wheel(True, 2, .5); d.wait(1.2); d.wheel(False, 2, .5); d.let_go('ctrl'); d.wait(.8)
    d.say('**CHAR** on the bar is *Character Mode*: now the picture is a grid of cells, and each holds one character.', at=d.text_btn('CHAR'), box=(700, 130)); d.click(d.text_btn('CHAR')); d.wait(1.8)
    d.say('A click, and the cursor is in that cell. The arrow keys go to *any* other.', at=cell(6, 0), box=SIDE); d.click(d.chip(20)); d.click(cell(6, 0)); d.wait(.8); d.key('Down', 2, .4); d.key('Right', 4, .3); d.wait(1)
    d.say('`F1` to `F4` are the shades, from light to solid.', at=cell(12, 2), box=SIDE)
    for k in ('F1', 'F2', 'F3', 'F4'): d.key(k); d.wait(.4)
    d.wait(.6); d.type(' HIGH SCORES ', 120)
    for k in ('F4', 'F3', 'F2', 'F1'): d.key(k); d.wait(.25)
    d.wait(1)
    d.say('[Red]{red}, a few cells further, and a click on the ==heart== in the map: typed.', at=g(3), box=SIDE); d.click(d.chip(22)); d.key('Down', 2, .3); d.key('Left', 19, .07); d.wait(.4); d.click(g(3)); d.wait(1.2)
    d.say('The name beside it, in white, and two more below.', box=SIDE, tail=False); d.click(d.chip(31)); d.key('Right'); d.type('ANNA   9000', 120); d.wait(.6); d.key('Down', 2, .3); d.key('Left', 11, .09); d.type('BEN    8200', 120); d.key('Down', 2, .3); d.key('Left', 11, .09); d.type('CARLA  7700', 120); d.wait(.8)
    d.say('`Alt+U` takes the colors of the cell you are on. On the heart: [red]{red} again, for two more signs.', at=cell(11, 4), box=SIDE); d.click(cell(12, 4)); d.wait(.6); d.key('alt+u'); d.wait(1); d.click(cell(12, 6)); d.click(g(14)); d.wait(.7); d.click(cell(12, 8)); d.click(g(16)); d.wait(1); d.key('Escape'); d.wait(.5)
    d.say('The shapes know the cells too. Blue, a shade from the map, `R` for the Rectangle, and drag: a *frame*.', at=g(177), box=SIDE); d.click(d.chip(2)); d.key('r'); d.wait(.6); d.click(g(177)); d.wait(.8); d.stroke([cell(6, 0), cell(34, 11)], 1.4); d.wait(1.6)
    d.say('`T`, and CHAR once more: Character Mode is off, and the grid is gone.', at=(1000, 60), box=(700, 130)); d.key('t'); d.wait(.6); d.click(d.text_btn('CHAR')); d.wait(1.6)
    d.say('A box like this is quickly made. For a *whole screen* of characters there is something better: ==TEXTMODE==, in the next film.', box=SIDE, tail=False); d.move(p(300, 185)); d.wait(3)
