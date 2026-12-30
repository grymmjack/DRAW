"""EP6.07: a Commodore 64 title screen: PETSCII, the Character Map as a brush, big letters of quarter blocks, charsets, a mirrored house, .petmate / .seq."""
import os
from PIL import Image
TITLE = '6.07 - Commodore 64 screens with PETSCII'
TOP = (860, 270)
LOW = (1310, 1205)
MID = (860, 1010)
LEARN = ['A C=64 page', 'Its own characters', 'Paint with a letter', 'Big letters', 'Mirror a block', 'Save for a real C=64']
NEXT = ['ANSI art, your first screen', 'Art for old computers', 'A picture becomes text']
COLORS = dict(B='#352879', L='#6c5eb5', W='#ffffff', R='#9a4a42', G='#588d43', O='#6f4f25', K='#000000', Y='#b8c76f')
ART = """
BBBBBBBBBBBBBBBB
BBWWBWBWWWBWWBBB
BBWBBWBWBWBWBBBB
BBWWBWBWBWBWWBBB
BBYYBYBYBYBYYBBB
BBBBBBBBBBBBBBBB
BBRRBBBBBBBBRRBB
BRRRRBBBBBBRRRRB
RRRRRRBBBBRRRRRR
BOOOOBBBBBBOOOOB
BOOKOBBBBBBOKOOB
BOOKOGGGGGGOKOOB
BBBBBBBBBBBBBBBB
BLLLLLBBBBBBBBBB
BLBBBBBBBBBBBBBB
BBBBBBBBBBBBBBBB""".split()


def before(d): d.picture(Image.new('RGBA', (320, 200), '#101028'), 'PAGE')


def film(d):
    c = d.cell; t = d.txp; g = lambda n: d.glyph(n, 17)
    d.say('A Commodore 64 has no pixels to spare, but 256 little *pictures* on its keys. `Ctrl+N`, SYSTEMS, ==C=64 PETSCII==.', box=(420, 130), tail=False); d.key('ctrl+n'); d.wait(1.2)
    with d.cut(): d._dont_save()
    d.click(d.field('TAB1')); d.wait(1); d.double_click(d.system('C=64 PETSCII')); d.wait(2.4); d.hush()
    with d.cut(): d.click((2136, 723)); d.wait(.6); d.key('Escape', 2); d.move((1260, 740)); d.wheel(True, 1); d.wait(.6)
    d.say('40 x 25 cells, light blue on blue. A click, and you type in the font of the machine.', at=c(3, 23), box=TOP); d.click(c(1, 22)); d.wait(.4); d.type('READY.', 130); d.wait(.6)
    d.say('The colors have the numbers of the C=64: `Ctrl+1` is *white* here, `Ctrl+2` red.', at=t('PAL1'), box=TOP); d.click(c(1, 23)); d.key('ctrl+1'); d.wait(.6); d.type('RUN', 160); d.wait(.8)
    d.say('The Character Map has all 256. A right-click on the ==ball==: picked to paint with, not typed.', at=g(81), box=MID); d.right_click(g(81)); d.wait(1.2)
    d.say('`Esc`, `B` for the brush, green: a hedge of balls.', at=c(18, 20), box=MID); d.key('Escape', 2); d.key('b'); d.wait(.4); d.click(t('PAL5')); d.wait(.3); d.stroke([c(12, 20), c(27, 20)], 1.1); d.wait(.6)
    d.say('Slanted signs make a roof. One for each side.', at=g(78), box=MID); d.click(t('PAL2')); d.click(g(78)); d.wait(.3)
    for i in range(5): d.click(c(2 + i, 15 - i))
    d.click(g(77)); d.wait(.3)
    for i in range(5): d.click(c(7 + i, 11 + i))
    d.wait(.6)
    d.say('A full block and `Shift+R`, the filled Rectangle: walls, a door, a chimney.', at=c(5, 18), box=MID); d.click(g(160)); d.click(t('PAL9')); d.key('shift+r'); d.wait(.4); d.stroke([c(3, 16), c(10, 20)], .6); d.click(t('PAL0')); d.stroke([c(8, 18), c(9, 20)], .4); d.click(t('PAL2')); d.stroke([c(9, 10), c(9, 12)], .4); d.wait(.8)
    d.say('BIG LETTERS on the DRAW tab: every key types one four cells wide, made of **quarter blocks**.', at=t('BIG'), box=MID); d.key('t'); d.wait(.3); d.click(c(12, 1)); d.wait(.4); d.click(t('PAL1')); d.click(t('BIG', tab='DRAW')); d.move(c(30, 12)); d.wait(.6); d.type('GAME', 260); d.wait(.6)
    d.say('Yellow for the next word.', at=t('PAL7'), box=MID); d.click(t('PAL7')); d.click(c(12, 6)); d.type('OVER', 260); d.wait(.6); d.click(t('BIG', tab='DRAW')); d.wait(.4)
    d.say('The C=64 has two sets of characters. CHARSET switches the whole screen, and back.', at=(1944, 622), box=MID); d.click((1944, 622)); d.wait(1.6); d.click((1944, 622)); d.wait(1)
    d.say('One house, two houses: mark it, `S` for a stamp, and `X` turns every sign into its ==mirror picture==.', at=c(7, 15), box=(860, 1040)); d.stroke([c(2, 10), c(11, 20)], .9); d.wait(.4); d.key('s'); d.wait(.6); d.key('x'); d.wait(.6); d.move(c(33, 15)); d.wait(.6); d.click(c(33, 15)); d.wait(.4); d.key('Return'); d.wait(.8)
    d.say('File > SAVE AS: ==.petmate== for the Petmate editor, ==.seq== for a real C=64.', box=(860, 1040), tail=False); at = os.path.join(d.home, 'c64'); os.makedirs(at, exist_ok=True); d.key('ctrl+shift+s'); d.save_as(os.path.join(at, 'title.petmate'), 14); d.wait(1.4)
    d.say('38911 bytes free, and you needed one thousand. *Press play on tape.*', box=(860, 1040), tail=False); d.move((2300, 1000)); d.wait(3)
