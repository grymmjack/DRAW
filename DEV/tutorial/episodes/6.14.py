"""EP6.14: the modem preview: an ANSI page (Vermeer's girl of 6.09), speeds, steps, STOP HERE AND EDIT, a RIP picture, a teletext page, the GIF."""
import os
from PIL import Image
from film import ROOT
TITLE = '6.14 - Over the modem'
TOP = (100, 90)
RIGHT = (1720, 500)
LEARN = ['Art as it arrived', '300 baud and up', 'Step by step', 'Stop and edit', 'Save it as a GIF']
NEXT = ['ANSI art, your first screen', 'Preview and full screen']
COLORS = dict(K='#101010', S='#ffffff', B='#aa5500', C='#55ffff', U='#0000aa', Y='#ffff55', R='#ff5555', G='#aaaaaa', W='#dddddd')
ART = """
KKKKKKKKYYYKKKKK
KKKKKGGCCUYYKKKK
KKKKGGCCUUUYKKKK
KKKGGCCUUUUYYKKK
KKKGSSCUUUUYYKKK
KKKSSSSBUUUYYKKK
KKKSKSKSBUUBYKKK
KKKSSSSSWWWWWWWW
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK
KKKKKKKKKKKKKKKK
KKGGGGGGGGGGGGKK
KKGRGYGGGGGGCGKK
KKGGGGGGGGGGGGKK
KKKKKKKKKKKKKKKK""".split()


def before(d):
    d.picture(Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/PORTRAIT-PEARL-EARRING.jpg').convert('RGB').crop((0, 220, 1280, 1020)).resize((640, 400), Image.LANCZOS), 'girl')
    c = d.conv; d.menu('image', 'CONVERT TO ANSI'); d.wait(1.5); d.click(c('G:80X25')); d.wait(.6)
    for n, v in (('SATURATION', '0.7'), ('CONTRAST', '0.2')): d.double_click(c('V:' + n)); d.key('ctrl+a'); d.type(v); d.key('Return'); d.wait(.5)
    d.click(c('CONVERT')); d.wait(1.5); d.key('Escape'); d.fit(); d.key('b'); d.wait(.4)


def film(d):
    m = d.modem
    d.say('Art on a bulletin board did not *appear*. It came down the telephone line, letter by letter.', box=(330, 130), tail=False); d.wait(1)
    d.say('Look at it that way: VIEW > ==MODEM PREVIEW==, or `.` on the number pad.', box=(330, 130), tail=False); d.wait(.4); d.hush(); d.key('KP_Decimal'); d.wait(9)
    d.say('2400 baud, a modem of 1990: 240 characters in a second.', at=m('SPEED'), box=RIGHT); d.wait(1.4)
    d.say('`Down` is slower. At 300, you had time for a coffee.', at=m('SPEED'), box=RIGHT); d.key('Down', 2, .4); d.key('Home'); d.key('space'); d.wait(4.5)
    d.say('`Up` is faster. 14400: *that* was luxury.', at=m('SPEED'), box=RIGHT); d.key('Up', 5, .4); d.key('Home'); d.key('space'); d.wait(4.5)
    d.say('`Space` stops it, and the codes are shown. `Right` is one step further.', at=m('PLAY'), box=RIGHT); d.click(m('SEEK', .5)); d.wait(.3); d.key('space'); d.wait(.4)
    if d.state('MODEM')[0] != '0': d.key('space')
    for _ in range(10): d.key('Right', gap=.05); d.wait(.35)
    d.wait(.6)
    d.say('The bar goes anywhere. And ==STOP HERE AND EDIT== puts the cursor on the character that has just come in.', at=m('EDIT'), box=RIGHT); d.click(m('SEEK', .62)); d.wait(.8); d.click(m('EDIT')); d.wait(2); d.hush()
    d.say('A RIP picture draws itself: lines first, then the words, then the buttons.', box=(330, 130), tail=False)
    with d.cut(): d.key('Escape'); d.open_one('SAMPLES/RIP/MENU.RIP'); d.wait(.6)
    d.wait(1); d.hush(); d.key('KP_Decimal'); d.wait(.4); d.key('Down', 5, .1); d.key('Home'); d.key('space'); d.wait(8); d.key('Escape'); d.wait(.5)
    d.say('A teletext page works as well. Each row is a packet.', box=(330, 130), tail=False)
    with d.cut(): d.open_one('SAMPLES/TELETEXT/HELLO.tti'); d.wait(.6)
    d.wait(1); d.hush(); d.key('KP_Decimal'); d.wait(5)
    d.say('`X` saves the loading, at this speed, as an animated GIF. For everybody who was not there.', at=m('EXPORT'), box=RIGHT); d.key('x'); d.wait(1.2); at = os.path.join(d.home, 'gif'); os.makedirs(at, exist_ok=True); d.click(m('LIST1')); d.wait(1); d.save_as(os.path.join(at, 'hello.gif'), 14); d.wait(3)
