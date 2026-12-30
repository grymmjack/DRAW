"""EP6.09: CONVERT TO ANSI on Vermeer's girl (SAMPLES/COLOR-TEST/PHOTOS, public domain): the yellow line, 80X25, presets, ADJUST, BLOCKS, the other three kinds, signed."""
from PIL import Image
from film import ROOT
TITLE = '6.09 - A picture becomes text art'
LOW = (70, 1000)
HIGH = (70, 190)
LEARN = ['A picture to ANSI', 'Before and after', 'Ready-made looks', 'Colors that show', 'ASCII and PETSCII', 'Sign it']
NEXT = ['ANSI that moves', 'ANSI art, your first screen', 'Turn a photo into pixel art']
COLORS = dict(K='#101010', S='#ffffff', B='#aa5500', C='#55ffff', U='#0000aa', Y='#ffff55', R='#ff5555', G='#aaaaaa')
ART = """
KKKKKKKKYYYKKKKK
KKKKKGGCCUYYKKKK
KKKKGGCCUUUYKKKK
KKKGGCCUUUUYYKKK
KKKGSSCUUUUYYKKK
KKKSSSSBUUUYYKKK
KKKSKSKSBUUBYKKK
KKKSSSSSBBKBYKKK
KKKSSBSSBBKKYYKK
KKKSSBSBBBKKYYKK
KKKSRRRBBKKKYYKK
KKKKSSSBBSKKYYKK
KKKKSSBBSSKKKYKK
KKKKKKBSSKKKKYYK
KKKKKKSSBBKKKYYK
KKKKKSSBBBBKKKYY""".split()


def before(d):
    d.picture(Image.open(ROOT + '/SAMPLES/COLOR-TEST/PHOTOS/PORTRAIT-PEARL-EARRING.jpg').convert('RGB').crop((0, 220, 1280, 1020)).resize((640, 400), Image.LANCZOS), 'girl')


def film(d):
    c = d.conv
    def val(n, v): d.double_click(c('V:' + n)); d.key('ctrl+a'); d.type(v, 140); d.key('Return'); d.wait(.9)
    d.say('Vermeer, 1665. How would the girl look on a *bulletin board* of 1992? IMAGE > ==CONVERT TO ANSI==.', box=(720, 130), tail=False); d.menu('image', 'CONVERT TO ANSI'); d.wait(2)
    d.say('Left of the yellow line the picture, right of it the text. *Drag the line.*', at=c('PV', .5, .75), box=LOW); d.stroke([c('PV'), c('PV', .12)], 1.6); d.stroke([c('PV', .12), c('PV', .8)], 2.2); d.stroke([c('PV', .8), c('PV', .3)], 1.4); d.wait(.6)
    d.say('80 X 25 is one screen of old. More columns, more detail.', at=c('G:80X25'), box=LOW); d.click(c('G:80X25')); d.wait(1); d.click(c('VW:2')); d.wait(1.4)
    d.say('Someone has tried a lot already: 42 ==presets==. The arrow takes the next one.', at=c('P:NEXT'), box=LOW)
    for i in range(6): d.click(c('P:NEXT')); d.wait(1.5)
    d.wait(.6)
    d.say('RESET, and by hand. Only 16 colors, so most of the picture turns gray.', at=c('RESET'), box=HIGH); d.click(c('RESET')); d.wait(1); d.click(c('G:80X25')); d.wait(1.4)
    d.say('More ==SATURATION== brings the colors back. A little CONTRAST clears the dark wall.', at=c('V:SATURATION'), box=HIGH); val('SATURATION', '0.7'); d.wait(.8); val('CONTRAST', '0.2'); d.wait(1.2)
    d.say('BLOCKS: what it may draw with. No half blocks: only shades, softer. I want them back.', at=c('W:1'), box=HIGH); d.click(c('W:1')); d.wait(.8); d.click(c('BK:HALVES')); d.wait(2); d.click(c('BK:HALVES')); d.wait(1.2)
    d.say('The same girl in ==ASCII==: letters and signs, nothing else.', at=c('K:ASCII'), box=LOW); d.click(c('K:ASCII')); d.wait(2.4)
    d.say('In ==PETSCII==, for a C=64.', at=c('K:PETSCII'), box=LOW); d.click(c('K:PETSCII')); d.wait(2.4)
    d.say('In ==UNICODE==: any color, eight pieces to a cell. *Still only text.*', at=c('K:UNICODE'), box=LOW); d.click(c('K:UNICODE')); d.wait(2.8)
    d.say('Each kind keeps its own settings. Back to ANSI, and CONVERT.', at=c('CONVERT'), box=LOW); d.click(c('K:ANSI')); d.wait(1); d.click(c('CONVERT')); d.wait(1.5); d.hush()
    with d.cut(): d.key('Escape'); d.wait(.4); d.fit()
    d.say('A new layer. The painting is still there, under it.', at=d.layer('Layer 1 ANSI', 'name'), box=(1150, 130)); d.click(d.layer('Layer 1 ANSI', 'eye')); d.wait(1.3); d.click(d.layer('Layer 1 ANSI', 'eye')); d.wait(1)
    d.say('And it is text: `T`, a click, and you sign it. Every character can be changed.', at=d.cell(5, 23), box=(620, 260)); d.key('t'); d.wait(.6); d.click(d.cell(3, 23)); d.wait(.6); d.type('AFTER VERMEER', 140); d.wait(1.6)
    d.hush(); d.key('Escape'); d.wait(2.5)
