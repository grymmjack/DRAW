"""EP5.06: draw kits: GARDEN and a palette out as AUTUMN KIT, a friend's PUMPKIN KIT in, a palette that is there already."""
import io, os, struct, zipfile
from PIL import Image, ImageDraw
TITLE = '5.06 - Share your brushes in a kit'
TOP = (380, 84)
SIDE = (1880, 760)
LOW = (380, 1000)
LEARN = ['What a kit is', 'Choose what goes in', 'Give it a picture', 'Install one', 'When you have it already']
NEXT = ['Letters with style', 'Your brush drawer']
COLORS = dict(D='#383840', B='#c08040', L='#e0a868', T='#805020', R='#e04040', W='#ffffff', O='#f08020', G='#50a040', S='#f0e0c0')
ART = """
DDDDDDDDDDDDDDDD
DDDDDRRRDDDDDDDD
DDDDRRWRRDDGDDDD
DDDDRWRRRDOOODDD
DDDDDSSSDOOOOODD
DDDDDSSSDOBOBODD
DDDDDDDDDOOOOODD
DLLLLLLLLLLLLLLD
DLBBBBBTTBBBBBLD
DTTTTTTTTTTTTTTD
DBBBBBBTTBBBBBBD
DBBBBBBTTBBBBBBD
DBBBBBBTTBBBBBBD
DBBBBBBTTBBBBBBD
DTTTTTTTTTTTTTTD
DDDDDDDDDDDDDDDD""".split()


def toadstool():
    im = Image.new('RGBA', (14, 14)); g = ImageDraw.Draw(im); g.pieslice((0, 0, 13, 14), 180, 360, fill='#e04040'); g.rectangle((5, 7, 8, 13), fill='#f0e0c0')
    for x, y in ((3, 3), (7, 1), (10, 5)): g.rectangle((x, y, x + 1, y + 1), fill='#ffffff')
    return im


def flower():
    im = Image.new('RGBA', (9, 15)); g = ImageDraw.Draw(im); g.line((4, 7, 4, 14), fill='#307028')
    for x, y in ((1, 3), (5, 3), (3, 0), (3, 6)): g.rectangle((x, y, x + 2, y + 2), fill='#e070c0')
    g.rectangle((3, 3, 5, 5), fill='#ffcc40'); return im


def pumpkin(w, h, face):
    im = Image.new('RGBA', (w, h)); g = ImageDraw.Draw(im); g.ellipse((0, 3, w - 1, h - 1), fill='#f08020'); g.ellipse((w // 3, 3, w - 1 - w // 3, h - 1), fill='#ffa040'); g.rectangle((w // 2 - 1, 0, w // 2, 4), fill='#408030')
    if face:
        for x in (w // 4, w - w // 4 - 3): g.polygon(((x, h // 2), (x + 2, h // 2), (x + 1, h // 2 - 2)), fill='#402010')
        g.line(((w // 4, h - 8), (w // 4 + 3, h - 5), (w - w // 4 - 4, h - 5), (w - w // 4 - 1, h - 8)), fill='#402010')
    return im


def leaf():
    im = Image.new('RGBA', (11, 11)); g = ImageDraw.Draw(im); g.ellipse((1, 1, 8, 7), fill='#d05020'); g.line((2, 8, 8, 2), fill='#ffb060'); g.line((0, 10, 2, 8), fill='#703018'); return im


def dset(pics):
    """A set of brushes as DRAW saves it: 30 bins, each in use or not, its size, its pixels."""
    out = b'DST1' + struct.pack('<3h', 1, 1, 1)
    for i in range(30):
        if i >= len(pics): out += struct.pack('<h', 0); continue
        im = pics[i]; out += struct.pack('<3h', -1, *im.size) + im.tobytes('raw', 'BGRA')
    return out


def gpl(name, *cols): return ('GIMP Palette\nName: %s\nColumns: 8\n#\n' % name + ''.join('%d %d %d\tc%d\n' % (*(int(c[k:k + 2], 16) for k in (0, 2, 4)), i) for i, c in enumerate(cols))).encode()


KIT = '''drawkit=1
name=Pumpkin Kit
description=Pumpkins big and small, and a leaf
author=A friend
screenshot=preview.png
item.brush=PUMPKINS.dset
item.palette=Autumn.gpl
item.palette=Night.gpl
'''


def meadow():
    im = Image.new('RGBA', (160, 100), '#f0c890'); g = ImageDraw.Draw(im); g.ellipse((-20, 46, 90, 140), fill='#a08840'); g.ellipse((60, 52, 190, 150), fill='#907838')
    for x, y in ((14, 56), (44, 52), (30, 66)): im.alpha_composite(toadstool(), (x, y))
    for x, y in ((62, 58), (4, 74), (52, 76)): im.alpha_composite(flower(), (x, y))
    return im


def before(d):
    data = os.path.join(d.home, '.local/share/DRAW')
    for p in ('DRAWER-SETS', 'PALETTES'): os.makedirs(os.path.join(data, p), exist_ok=True)
    open(os.path.join(data, 'DRAWER-SETS/GARDEN.dset'), 'wb').write(dset([toadstool(), flower(), leaf()]))
    open(os.path.join(data, 'PALETTES/Autumn.gpl'), 'wb').write(gpl('Autumn', '402010', '703018', 'a04820', 'd05020', 'f08020', 'ffb060', 'f0c890', '907838'))
    kits = os.path.join(d.home, 'kits'); os.makedirs(kits, exist_ok=True); shot = io.BytesIO(); im = Image.new('RGBA', (96, 60), '#302048')
    for i, x in enumerate((8, 36, 66)): im.alpha_composite(pumpkin(22, 20, i != 1), (x, 24))
    im.save(shot, 'PNG')
    with zipfile.ZipFile(os.path.join(kits, 'PUMPKIN KIT.zip'), 'w') as z:
        z.writestr('kit.ini', KIT); z.writestr('preview.png', shot.getvalue())
        z.writestr('brushes/PUMPKINS.dset', dset([pumpkin(26, 22, True), pumpkin(18, 16, False), pumpkin(34, 28, True), leaf()])); z.writestr('palettes/Autumn.gpl', gpl('Autumn', '302048', '604080', 'f08020', 'ffa040', '408030')); z.writestr('palettes/Night.gpl', gpl('Night', '100818', '302048', '604080', 'c0a0e0'))
    d.picture(meadow(), 'AUTUMN')


def thing(d, key, kind, name, field):
    """A row of the tree (KITT, its box is field 5) or of the list of a kit (KITI: 7 its check box, 8 OVERWRITE, 9 SKIP, 10 KEEP BOTH)."""
    for l in open(d.dump + '.kit', encoding='latin-1'):
        p = l.rstrip('\n').split('|')
        if p[0].startswith(key + ' ') and p[1:3] == [kind, name]: return d._mid(tuple(map(int, p[field - 1].split()[:4])), .5, .5)
    raise SystemExit(f'film: no {name} in the kit window')


def film(d):
    p = d.px; w = d.win
    d.move(p(120, 80))
    d.say('Brushes, a palette, patterns, fonts: to give them away, put them in a [kit]{gold}. That is *one* file.', box=TOP, tail=False); d.wait(2.2)
    d.say('FILE > MORE EXPORTS > EXPORT KIT.', box=TOP, tail=False); d.menu('file', 'MORE EXPORTS', 'EXPORT KIT...'); d.wait(1.8)
    d.say('All that you have, by kind. FIND: `garden`.', at=w('FIND'), box=LOW); d.click(w('FIND')); d.type('garden', 90); d.wait(1); d.click(w('ALL')); d.wait(1.4)
    d.say('The palette, too: FIND `autumn`, and ALL takes what is listed.', at=w('ALL'), box=LOW); d.click(w('FIND')); d.key('ctrl+a'); d.type('autumn', 90); d.wait(.8); d.click(w('ALL')); d.wait(1.4)
    d.say('A name ...', at=w('KNAME'), box=LOW); d.click(w('KNAME')); d.type('Autumn Kit', 90); d.wait(.8)
    d.say('... and a *picture*. USE CANVAS takes the one you have open.', at=w('PICCANVAS'), box=LOW); d.click(w('PICCANVAS')); d.wait(2)
    d.say('EXPORT, and it is a .zip to send to anybody.', at=w('OK'), box=LOW); d.click(w('OK')); d.save_as(os.path.join(d.home, 'kits', 'AUTUMN KIT.zip'), 12); d.wait(1.6)
    d.say('The other way round: a friend sent PUMPKIN KIT. FILE > INSTALL KIT.', box=TOP, tail=False); d.menu('file', 'INSTALL KIT...'); d.file_window()
    d.key('ctrl+l'); d.wait(.4); d.type(os.path.join(d.home, 'kits'), 8); d.key('Return'); d.wait(1.2); d.key('End'); d.wait(.6); d.key('Return'); d.wait(2)
    d.say('What is in it, and its picture. *Nothing* is written yet.', box=LOW, tail=False); d.wait(2.4)
    d.say('You have a palette Autumn already. OVERWRITE, SKIP, or KEEP BOTH?', at=thing(d, 'KITI', 'palette', 'Autumn.gpl', 10), box=LOW); d.wait(1); d.click(thing(d, 'KITI', 'palette', 'Autumn.gpl', 10)); d.wait(1.6)
    d.say('What you do not want, you untick.', at=thing(d, 'KITI', 'palette', 'Night.gpl', 7), box=LOW); d.click(thing(d, 'KITI', 'palette', 'Night.gpl', 7)); d.wait(1.4)
    d.say('INSTALL.', at=w('OK'), box=LOW); d.click(w('OK')); d.wait(1.8)
    d.say('A right-click on the Drawer: PUMPKINS is in the list of sets.', at=d.bin(1), box=TOP); d.right_click(d.bin(1)); d.wait(1.2); d.click(d.bin_menu('PUMPKINS')); d.wait(1.6); d.key('Escape'); d.wait(.4)
    d.say('And on your meadow.', box=SIDE, tail=False)
    for n, x, y in ((1, 100, 70), (2, 126, 64), (3, 134, 84), (4, 84, 86)): d.click(d.bin(n)); d.wait(.5); d.click(p(x, y)); d.wait(.7)
    d.wait(.6); d.say('Give yours away. That is how a *garden* grows.', box=SIDE, tail=False); d.key('ctrl+b'); d.key('b'); d.move(p(80, 12)); d.wait(3)
