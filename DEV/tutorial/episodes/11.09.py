"""EP11.09: the ACTIONS panel: STICKER = outline + drop shadow, recorded on a crab and played on an owl, a step off, a step with its window, a key, and BATCH: twelve sprites of a folder become twelve stickers."""
import os, shutil
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
IN, OUT = '/tmp/sprites', '/tmp/stickers'
TITLE = '11.09 - Actions, record and replay'
TOP = (380, 100)
LEARN = ['Record what you do', 'Play it on another', 'Skip a step', 'Give it a key', 'Do a whole folder']
NEXT = ['The effect window', 'Undo and the history', 'Customize the toolbars']
COLORS = dict(w='#f0f0f5', r='#eb3c3c', k='#1e1e28', g='#6e6e78', y='#ffd250', d='#28283c')
ART = """
................
.....wwwwww.....
...wwrrrrrrww...
..wrrrrrrrrrrw..
..wrrwrrrrwrrwd.
.wrrrkrrrrkrrrwd
.wrrrrrrrrrrrrwd
.wrrrrrrrrrrrrwd
.wrrkrrrrrrkrrwd
.wrrrkkkkkkrrrwd
..wrrrrrrrrrrwdd
..wrrrrrrrrrrwd.
...wwrrrrrrwwdd.
.....wwwwwwddd..
.......ddddd....
................""".split()
TWELVE = 'reef/crab farm/owl farm/rooster reef/fish reef/chest reef/jelly reef/starfish farm/sheep farm/tractor neon/cat neon/car carnival/balloon'.split()


def sprite(n, size=44):
    g = Image.open(f'{ROOT}/SAMPLES/ANIMPROJECTS/{n.replace("/", "/brushes/")}.gif'); g.seek(n == 'farm/owl'); g = g.convert('RGBA'); g = g.crop(g.getbbox()); k = max(1, (size - 10) // max(g.size)); g = g.resize((g.width * k, g.height * k), 0)
    out = Image.new('RGBA', (max(size, g.width + 22), max(size, g.height + 22))); out.paste(g, ((out.width - g.width) // 2, (out.height - g.height) // 2)); return out


def before(d):
    for f in (IN, OUT): assert not os.path.exists(f), f'{f} is there already'
    os.makedirs(IN)
    for n in TWELVE: sprite(n).save(f'{IN}/{n.split("/")[1]}.png')
    def at(n, x, y): im = Image.new('RGBA', (128, 128)); s = sprite(n, 60); im.paste(s, (x + (64 - s.width) // 2, y + (64 - s.height) // 2)); return im
    d.layers('128', ('PAPER', Image.new('RGBA', (128, 128), '#7896b4')), ('FISH', at(TWELVE[3], 64, 64)), ('ROOSTER', at(TWELVE[2], 0, 64)), ('OWL', at(TWELVE[1], 64, 0)), ('CRAB', at(TWELVE[0], 0, 0)))
    d.fit(); d.click(d.chip(31)); d.right_click(d.chip(0)); d.click(d.layer('CRAB')); d.move((1500, 1350)); d.wait(.4)


def film(d):
    a = d.act; w = d.win; low = (1000, 1130); fx = lambda m, n: (d.menu('effects', m, n), d.wait(1.6)); ok = lambda: (d.click(w('OK')), d.wait(1.4))
    try:
        d.say('A crab, an owl, a rooster, a fish. All of them shall be *stickers*: a white edge, and a shadow. Four times the same work?', box=TOP, tail=False); d.wait(1)
        d.say('No: VIEW > PANELS > ==ACTIONS==. It remembers what you do.', box=TOP, tail=False); d.menu('view', 'PANELS', 'ACTIONS'); d.wait(1.6)
        d.say('==NEW ACTION==, with a name. From now on it is *recording*.', at=a('btn:NEW ACTION'), box=low); d.click(a('btn:NEW ACTION')); d.wait(1.2); d.key('ctrl+a'); d.type('STICKER', 110); d.wait(.6); d.key('Return'); d.wait(1.2)
        d.say('The white edge: EFFECTS > STYLIZE > OUTLINE / STROKE, 2 wide.', box=low, tail=False); fx('STYLIZE', 'OUTLINE'); d.wait(.8); ok()
        d.say('And LAYER FX > DROP SHADOW.', box=low, tail=False); fx('LAYER FX', 'DROP SHADOW'); d.wait(.8); ok()
        d.say('==STOP==. There are the two steps, each with its values below.', at=a('btn:STOP'), box=low); d.click(a('btn:STOP')); d.wait(1.8)
        d.say('Now the *owl*: its layer, the row STICKER, ==PLAY==.', at=a('btn:PLAY'), box=low); d.click(d.layer('OWL')); d.wait(.6); d.click(a('STICKER')); d.wait(.6); d.click(a('btn:PLAY')); d.wait(2)
        d.say('Both at once. And one `Ctrl+Z` takes both back.', at=d.px(96, 32), box=low); d.key('ctrl+z'); d.wait(1.4); d.key('ctrl+y'); d.wait(1.2)
        d.say('A step can sit out: its first box *off*, and the rooster gets the edge only.', at=a('DROP SHADOW', 'on'), box=low); d.click(a('DROP SHADOW', 'on')); d.wait(.5); d.click(d.layer('ROOSTER')); d.wait(.4); d.click(a('STICKER')); d.click(a('btn:PLAY')); d.wait(1.8); d.click(a('DROP SHADOW', 'on')); d.wait(.6)
        d.say('The second box: PLAY *stops* there and shows you the window. For the fish, a thicker edge.', at=a('OUTLINE', 'dlg'), box=low); d.click(a('OUTLINE', 'dlg')); d.wait(.5); d.click(d.layer('FISH')); d.wait(.4); d.click(a('STICKER')); d.click(a('btn:PLAY')); d.wait(1.8); d.number('N_THICK', 4); d.wait(1); ok(); d.wait(.6); d.click(a('OUTLINE', 'dlg')); d.wait(.6)
        d.say('A right-click on it, ==ASSIGN KEY==: say, `J`. From now on `J` makes a sticker.', at=a('STICKER'), box=low); d.right_click(a('STICKER')); d.wait(1); d.click(d.panel_menu(9111)); d.wait(1.2); d.click((1246, 652)); d.wait(.8); d.key('j'); d.wait(1.4); d.click((973, 928)); d.wait(1.4)
        d.say('The best one: a right-click, ==BATCH==. It asks for a folder with pictures ...', at=a('STICKER'), box=low); d.right_click(a('STICKER')); d.wait(1); d.click(d.panel_menu(9113)); d.wait(1.2); d.key('ctrl+a'); d.type(IN, 110); d.wait(1); d.key('Return'); d.wait(1)
        d.say('... for a folder to put the new ones in, and for the kind: PNG.', box=low, tail=False); d.key('ctrl+a'); d.type(OUT, 110); d.wait(1); d.key('Return'); d.wait(1.4); d.key('Return')
        for _ in range(120):
            if os.path.isdir(OUT) and len(os.listdir(OUT)) == len(TWELVE): break
            d.wait(.5)
        d.wait(2)
        with d.cut():
            sheet = Image.new('RGBA', (240, 180), '#7896b4')
            for i, n in enumerate(TWELVE): s = Image.open(f'{OUT}/{n.split("/")[1]}.png').convert('RGBA'); sheet.paste(s, (i % 4 * 60 + (60 - s.width) // 2, i // 4 * 60 + (60 - s.height) // 2), s)
            d.picture(sheet, 'twelve'); d.move((1500, 1350)); d.wait(.6)
        d.say('Twelve pictures in, twelve stickers out, and you did nothing. Here they are, side by side.', box=(1000, 1160), tail=False); d.wait(3)
    finally:
        for f in (IN, OUT): shutil.rmtree(f, ignore_errors=True)
