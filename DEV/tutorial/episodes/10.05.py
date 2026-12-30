"""EP10.05: a mock-up of a game menu: the Slice tool, a name, DIVIDE INTO COLUMNS, SCALE, EXPORT FOLDER, a change and all files again; FROM GRID on a tile set."""
import os
from PIL import Image, ImageDraw, ImageFont
from film import ROOT
TITLE = '10.05 - Slices, many files from one picture'
TOP = (380, 1190)
LEARN = ['Mark a part', 'Cut it in even pieces', 'Its own size', 'Write them all', 'Change, and again']
NEXT = ['Many sprites on one sheet', 'EXPORT, one window for all', 'Every layer its own file']
COLORS = dict(N='#1c1c30', P='#5a3c96', p='#3c2864', Y='#ffd23c', O='#c8821e', W='#ffffff', C='#50e6ff', R='#e63c3c', G='#3cbe5a', B='#50b4ff')
ART = """
PPPPPPPPPPPPPPPP
PPPPPPPPPPPPPPPP
PCCNCCNCCNCCNCCP
PCYYYYYYYYYYYYCP
PNYYYYYYYYYYYYNP
PCYWNNNNNNNNWYCP
PCYYYYYYYYYYYYCP
PNOOOOOOOOOOOONP
PCCNCCNCCNCCNCCP
PPPPPPPPPPPPPPPP
PCCNNCCNNCCNNCCP
PCRRCCGGCCBBCCCP
PNRRNNGGNNBBNNNP
PCRRCCGGCCBBCCCP
PCCNNCCNNCCNNCCP
pppppppppppppppp""".split()


def mockup():
    im = Image.new('RGBA', (160, 112), '#3c2864'); d = ImageDraw.Draw(im); d.fontmode = '1'; f = ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS/RETRO/unscii-8.ttf'), 16); f8 = ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS/RETRO/unscii-8.ttf'), 8)
    for y in range(0, 112, 4): d.line([(0, y), (159, y)], fill='#46307a')
    d.text((19, 9), 'STARFALL', '#1c1c30', f); d.text((17, 7), 'STARFALL', '#ffd23c', f)
    d.rounded_rectangle([44, 36, 115, 57], 4, fill='#c8821e'); d.rounded_rectangle([44, 34, 115, 54], 4, fill='#ffaa28', outline='#ffd278'); d.text((64, 40), 'PLAY', '#1c1c30', f8)
    for i, c in enumerate(('#e63c3c', '#3cbe5a', '#50b4ff', '#b464f0')): x = 32 + i * 24; d.rounded_rectangle([x + 2, 72, x + 21, 91], 3, fill='#1c1c30', outline=c)
    d.ellipse([38, 76, 49, 87], fill='#e63c3c'); d.rectangle([42, 79, 45, 84], fill='#ffffff')  # sound
    d.polygon([(63, 86), (68, 76), (73, 86)], fill='#3cbe5a'); d.rectangle([84, 78, 95, 81], fill='#50b4ff'); d.rectangle([84, 84, 95, 87], fill='#50b4ff')
    d.ellipse([109, 76, 120, 87], fill='#b464f0'); d.rectangle([113, 78, 116, 82], fill='#1c1c30'); return im


def before(d):
    f = d.home + '/game/menu'; os.makedirs(f, exist_ok=True); d.picture(mockup(), 'menu'); d.move((1500, 1350))


def film(d):
    p = d.px; o = d.props; drag = lambda a, b, s=1.2: d.stroke([p(*a), p(*b)], s); out = d.home + '/game/menu'
    d.say('A menu for a game, drawn as one picture. The program needs the *parts*: the button, and each icon.', at=p(80, 45), box=TOP); d.wait(1)
    d.say('The Slice tool, `Alt+K`. Drag a box around the button.', at=p(80, 45), box=TOP); d.key('alt+k'); d.wait(.6); drag((43, 33), (117, 59)); d.wait(.8)
    d.say('A *double-click* on it gives it a name. The file will be called that.', at=p(80, 45), box=TOP); d.double_click(p(80, 50)); d.wait(1); d.key('ctrl+a'); d.type('play', 120); d.wait(.4); d.key('Return'); d.wait(1)
    d.say('The icons stand in a row. *One* slice over all of them ...', at=p(80, 82), box=TOP); drag((32, 70), (128, 94)); d.wait(.8)
    d.say('... a *right-click* on it, ==DIVIDE INTO COLUMNS==, 4. Four slices, all the same size.', at=p(80, 82), box=TOP); d.right_click(p(80, 82)); d.wait(.9); d.pop(0, 37); d.wait(1); d.key('ctrl+a'); d.type('4', 100); d.wait(.4); d.key('Return'); d.wait(1.4)
    d.say('They are still selected. ==SCALE== 2: these four come out twice as big, the button does not.', at=(2200, 1040), box=TOP); d.seek('SCALE'); d.click(o('SCALE', .3)); d.key('ctrl+a'); d.type('2', 100); d.key('Return'); d.wait(.4); d.click(p(12, 100)); d.wait(1)
    d.say('Where to? TOOLS > SLICES > ==EXPORT FOLDER== asks once, and the picture remembers it.', box=TOP, tail=False); d.menu('tools', 'SLICES', 'EXPORT FOLDER'); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(out, 10); d.wait(.6); d.key('Return'); d.wait(.8)
    d.wait(.6); d.click(d.flw('OK')); d.wait(1.2)
    d.say('==EXPORT ALL==. Five files, in one click.', at=(2200, 1040), box=TOP); d.seek('EXPORT_ALL'); d.click(o('EXPORT_ALL')); d.wait(1.8); print(os.listdir(out))
    d.hush(); d.key('ctrl+o'); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(out, 10); d.wait(.6); d.key('Return'); d.wait(.8); d.click(d.flw('VIEW_2')); d.wait(1)
    d.say('Each with its name, each in its size.', box=(660, 60), tail=False); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('Now the best of it. The button should be *green*? Change the picture ...', at=p(60, 44), box=TOP); d.key('f'); d.click(d.chip(11)); d.wait(.3); d.click(p(56, 40)); d.wait(.5); d.click(p(67, 42)); d.wait(.3); d.click(p(83, 43)); d.wait(1)
    d.say('... ==EXPORT ALL== again, ==REPLACE THEM==, and all of the files are new. The slices stay in the `.draw`.', at=(2200, 1040), box=TOP); d.key('alt+k'); d.wait(.6); d.seek('EXPORT_ALL'); d.click(o('EXPORT_ALL')); d.wait(1.2)
    d.wait(.8); d.click(d.answer(0)); d.wait(2); d.hush()
    with d.cut(): d.picture(d.episode('10.04')['tiles'](), 'tiles'); d.key('.', 6, .1); d.key('alt+k'); d.move((1500, 1350)); d.wait(.6)
    d.say('A sheet of tiles? With the grid on 16 x 16, a right-click and ==FROM GRID== marks every tile at once.', at=p(32, 16), box=TOP); d.right_click(p(10, 6)); d.wait(1); d.pop(0, 143); d.wait(3)

