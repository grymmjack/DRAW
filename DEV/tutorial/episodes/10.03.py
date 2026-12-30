"""EP10.03: six sprites of SAMPLES on six layers, on top of each other; names, EXPORT LAYERS with SHEET: HORIZONTAL, PACKED, JSON, 200 %; the sheet and its data."""
import os, shutil
from PIL import Image
from film import ROOT
from cards import code
TITLE = '10.03 - Many sprites on one sheet'
TOP = (660, 84)
LIST = (1680, 560)
LEARN = ['A layer for each one', 'Names for the game', 'Pack them on a sheet', 'Where is each one?', 'A second size']
NEXT = ['Cut a sheet into sprites', 'Slices, many files from one picture', 'Save it as a GIF']
COLORS = dict(N='#1c1c30', S='#3c3c5a', R='#e63c3c', D='#8c1e28', Y='#ffd23c', B='#50b4ff', b='#1e5aa0', G='#3cbe5a', W='#ffffff', O='#ff821e')
ART = """
NNNNNNNNNNNNNNNN
NSSSSSSSSSSSSSSN
NSRRRRSYYSBBBBSN
NSRWWRSYYSBWWBSN
NSRRRRSYYSBBBBSN
NSDRRDSYYSbBBbSN
NSD..DSYYSb..bSN
NSSSSSSYYSSSSSSN
NSGGGGSSSSOOOOSN
NSGWGGGGGSOWWOSN
NSGGGGGGGSOOOOSN
NSG.GG.GGSOOOOSN
NSSSSSSSSSO..OSN
NSWWWWWWWSO..OSN
NSSSSSSSSSSSSSSN
NNNNNNNNNNNNNNNN""".replace('.', 'S').split()
WHO = (('tractor', 'farm', 'tractor', (18, 34)), ('horse', 'carnival', 'horse2', (36, 26)), ('owl', 'farm', 'owl', (30, 18)), ('crab', 'reef', 'crab', (20, 24)), ('fish', 'reef', 'fishblue', (44, 40)), ('hero', 'carnival', 'juggler', (28, 22)))


def before(d):
    ims = []
    for i, (n, src, f, at) in enumerate(WHO):
        g = Image.open(f'{ROOT}/SAMPLES/ANIMPROJECTS/{src}/brushes/{f}.gif'); g.seek(0); g = g.convert('RGBA'); im = Image.new('RGBA', (72, 64)); im.paste(g.crop(g.getbbox()), at); ims.append((n if n not in ('hero', 'fish') else f'Layer {i + 1}', im))
    d.layers(*ims); f = d.home + '/game'; os.makedirs(f, exist_ok=True); d.key('ctrl+shift+s'); d.save_as(f + '/animals.draw', 10); d.wait(1.2)
    if d._up('.box', 'BOX 1'): d.click(d.answer(1)); d.wait(1)
    d.move((1500, 1350))


def film(d):
    w = d.win; at = d.home + '/game'
    d.say('Six sprites, a layer for each. That they lie *on top of each other* does not matter at all.', at=d.px(40, 36), box=TOP); d.wait(1)
    d.say('Give each a name: a double-click on it. The game will ask for it.', at=d.layer('Layer 6'), box=TOP); d.rename('Layer 6', 'hero'); d.wait(.4); d.rename('Layer 5', 'fish'); d.wait(.8)
    d.say('FILE > EXPORT PART > ==EXPORT LAYERS==. Six files, each cut to its sprite.', box=LIST, tail=False); d.menu('file', 'EXPORT PART', 'EXPORT LAYERS'); d.wait(2)
    d.say('But a game loads *one* picture faster than six. SPRITE SHEET, ==HORIZONTAL==: all in a row.', at=w('SHEET_HORIZONTAL'), box=LIST); d.click(w('SHEET_HORIZONTAL')); d.wait(1.8)
    d.say('==PACKED== puts them close together: less that is empty.', at=w('SHEET_PACKED'), box=LIST); d.click(w('SHEET_PACKED')); d.wait(1.8)
    d.say('And how does the game know where the owl is? ==JSON==: a second file with every name and every place.', at=w('JSON'), box=LIST); d.click(w('JSON')); d.wait(1.8)
    d.say('A set twice as big, for large screens: ==200%==.', at=w('MAG_200'), box=LIST); d.click(w('MAG_200')); d.wait(1.8)
    d.say('==EXPORT==.', at=w('EXPORT'), box=LIST); d.wait(.4); d.click(w('EXPORT')); d.wait(2); d.hush();
    sheet = os.path.join(d.home, 'show', 'sheet.png'); os.makedirs(os.path.dirname(sheet), exist_ok=True); print(sorted(os.listdir(at)))
    big = next(f for f in sorted(os.listdir(at)) if 'sheet' in f and '200' in f); shutil.copy(f'{at}/{big}', sheet)
    d.show(sheet, .4); d.say('All six on one picture. Nobody had to line them up.', box=(1900, 1100), tail=False); d.wait(2.5); d.hush()
    data = next(f for f in sorted(os.listdir(at)) if f.endswith('.json')); rows = open(f'{at}/{data}').read().split('\n'); a = next(i for i, r in enumerate(rows) if 'owl' in r)
    text = os.path.join(d.home, 'data', 'data.png'); os.makedirs(os.path.dirname(text), exist_ok=True); code(text, data, rows[a:a + 21], [1], a + 1)
    d.show(text, .3); d.say('And the list for the game: here is the owl, so many pixels from the left, so many from the top.', box=(1500, 1130), tail=False); d.wait(4); d.hush()
    d.say('For the steps of a *walk* there is a better way: frames. ANIM > EXPORT writes their sheet.', box=(660, 1200), tail=False); d.wait(2.5)
