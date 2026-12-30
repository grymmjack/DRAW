"""EP6.01: letters with style: SUNSET from red to yellow, outline, shadow, spacing; the look kept as a text style for RADIO."""
from PIL import Image, ImageDraw
TITLE = '6.01 - Letters with style'
TOP = (1000, 300)
SIDE = (1880, 620)
LOW = (380, 1000)
LEARN = ['Select letters', 'A color for each', 'Outline and shadow', 'Bold and italic', 'Room between letters', 'Keep it as a style']
NEXT = ['The font collection', 'Write on your picture', 'Ramps and color schemes']
COLORS = dict(R='#c20000', O='#e06a00', G='#ffa500', Y='#fff080', D='#201038', P='#603060', B='#101028')
ART = """
DDDDDDDDDDDDDDDD
DDDDDDDDDDDDDDDD
DRRDODOGDGYYYYYD
DRDDODOGGGYDDYDD
DDRDODOGGGYYDYDD
DRRDOOOGDGYYYYDD
DDDDDDDDDDDDDDDD
PPPPPPPPPPPPPPPP
PPPPPYYYYYYPPPPP
PPPPGGGGGGGGPPPP
PPPPDDDDDDDDPPPP
PPPOOOOOOOOOOPPP
BBBBBBBBBBBBBBBB
BBBBBOOBOOOBBBBB
BBBBBBBOOBBBBBBB
BBBBBBBBBBBBBBBB""".split()


def dusk():
    im = Image.new('RGBA', (160, 100)); g = ImageDraw.Draw(im)
    for y, c in enumerate(('#201038', '#301848', '#482058', '#683060', '#904060', '#b85858')): g.rectangle((0, y * 12, 159, y * 12 + 11), fill=c)
    g.ellipse((56, 46, 104, 94), fill='#ffc060'); g.rectangle((0, 72, 159, 99), fill='#181830')
    for y, a, b in ((75, 58, 102), (79, 64, 96), (83, 68, 92), (88, 74, 86)): g.rectangle((a, y, b, y + 1), fill='#d08850')
    return im


def before(d): d.picture(dusk(), 'DUSK')


def size(d, n):
    """The size list of the Text bar, a click on its row n."""
    t = list(map(int, d.state('TEXTBAR'))); at = d.text_bar('size'); d.click(at); d.wait(.9)
    d.click((at[0], at[1] + round((n * 12 + 16) * 2.5)))


def film(d):
    p = d.px
    d.move(p(120, 60))
    d.say('Every letter can have a **look of its own**. `T`, a size, a click, a word.', at=d.tool('text'), box=(420, 380)); d.key('t'); d.wait(.8); size(d, 16); d.wait(.6); d.click(d.chip(31)); d.click(p(26, 14)); d.wait(.4); d.type('SUNSET', 130); d.wait(1)
    d.say('A double-click takes a word, three a line, four *everything*.', at=p(60, 26), box=SIDE); d.double_click(p(60, 26)); d.wait(1.6)
    d.say('Letter by letter: `Home`, then `Shift+Right`. A click on a color, and only this letter has it.', at=d.chip(23), box=LOW); d.key('Home'); d.wait(.4); d.key('shift+Right'); d.wait(.7); d.click(d.chip(23)); d.wait(1)
    d.say('The next one, and the next: [red]{red}, [orange]{#FF8800}, [yellow]{#FFF080}.', box=SIDE, tail=False)
    for c in (22, 20, 21, 30, 30):
        d.key('Right'); d.key('shift+Right'); d.wait(.35); d.click(d.chip(c)); d.wait(.35)
    d.key('End'); d.wait(1.2)
    d.say('`Ctrl+A`, all of it. This button puts an ==outline== round the letters, the number beside it is its size.', at=d.text_btn('OUTLINE'), box=TOP); d.key('ctrl+a'); d.wait(.7); d.click(d.text_btn('OUTLINE')); d.wait(.8); d.key('End'); d.wait(1.6)
    d.say('And a ==shadow==, 2 to the right and 2 down. A click on a number makes it one more.', at=d.text_btn('SHADOW'), box=TOP); d.key('ctrl+a'); d.wait(.5); d.click(d.text_btn('SHADOW')); d.wait(1); d.click(d.text_btn('SY')); d.wait(.6); d.key('End'); d.wait(1.6)
    d.say('`Ctrl+B` is **bold**, `Ctrl+I` *italic*, `Ctrl+U` __underlined__. The same keys take it off again.', at=d.text_btn('B'), box=TOP); d.key('ctrl+a'); d.wait(.4)
    for k in 'biu': d.key('ctrl+' + k); d.wait(.9)
    for k in 'ui': d.key('ctrl+' + k); d.wait(.6)
    d.key('End'); d.wait(1)
    d.say('`Alt+Right` moves the letters apart, `Alt+Left` together.', box=SIDE, tail=False); d.key('ctrl+a'); d.key('alt+Right', 3, .5); d.wait(.6); d.key('alt+Left', 2, .5); d.key('End'); d.wait(1.2)
    d.say('While you type, `Ctrl+Z` steps back through *the text* only. The picture is not touched.', box=SIDE, tail=False); d.key('ctrl+z', 2, .7); d.wait(.6); d.key('ctrl+y', 2, .7); d.wait(1)
    d.say('Move through the word: the bar always shows the letter the cursor is at.', at=d.text_btn('SYNC'), box=TOP); d.key('Home'); d.wait(.6); d.key('Right', 5, .7); d.wait(.8)
    d.say('Such a look is worth keeping. **S** on the bar, a name, and it is a *style*.', at=d.text_btn('SAVE'), box=TOP); d.click(d.text_btn('SAVE')); d.wait(1); d.key('ctrl+a'); d.type('Dusk', 100); d.wait(.6); d.key('Return'); d.wait(1); d.key('Escape'); d.wait(.6)
    d.say('Another word. DUSK from the list of styles, and it looks the same.', at=d.text_btn('STYLE'), box=TOP); d.click(d.text_btn('STYLE')); d.wait(1); d.key('d'); d.wait(.4); d.key('d'); d.wait(.4); d.key('Return'); d.wait(.6); d.click(p(46, 63)); d.wait(.4); d.type('RADIO', 130); d.wait(.8); d.key('Escape')
    d.say('Two words, one style. The next poster is *half done* already.', box=SIDE, tail=False); d.move(p(140, 92)); d.wait(3)
