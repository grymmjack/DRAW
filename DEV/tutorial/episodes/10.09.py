"""EP10.09: a house (Line, Rectangle, Fill), a tree (brush), a title (text), a layer each; EXPORT QB64 PROJECT, the program, run; a change; QB64 PROGRAM; a sprite as DATA."""
import os, subprocess
from PIL import Image
from cards import code, window
TITLE = '10.09 - Your art as a QB64 program'
TOP = (380, 1190)
LEARN = ['Export a program', 'Change, and again', 'All in one file', 'A sprite for a game', 'A layer is a SUB', 'Run it']
NEXT = ['EXPORT, one window for all', 'Code layers, a first look', 'Save it as a GIF']
COLORS = dict(B='#1428a0', W='#ffffff', C='#50e6ff', Y='#ffd23c', R='#e63c3c', G='#3cbe5a', K='#14142a')
ART = """
WWWWWWWWWWWWWWWW
WBBBBBBBBBBBBBBW
WBYBYBYBBBBBBBBW
WBBBBBBBBBRBBBBW
WBCCCBBBBRRRBBBW
WBBBBBBBRRRRRBBW
WBCCCCBRRRRRRRBW
WBBBBBBBWWWWWBBW
WBCCBBBBWWKWWBBW
WBBBBBBBWWKWWBBW
WBCCCCBGGGGGGGBW
WBBBBBBBBBBBBBBW
WWWWWWWWWWWWWWWW
......KKKK......
....KKKKKKKK....
................""".split()
QB = os.path.expanduser('~/git/qb64pe/qb64pe')


def before(d):
    d.new_image('128'); os.makedirs(d.home + '/bas', exist_ok=True); d.move((1500, 1350))


def ran(d, bas):
    """The program built with QB64-PE and started on a screen of its own: what its window shows."""
    exe, png = bas[:-4] + '.run', d.home + '/ran.png'
    subprocess.run([QB, '-w', '-x', bas, '-o', exe], check=True, cwd=os.path.dirname(QB), stdout=subprocess.DEVNULL, timeout=200)
    subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 800x600x24', 'bash', '-c', '"$1" & P=$!; sleep 4; scrot -o "$2"; kill $P', 'x', exe, png], check=True, cwd=os.path.dirname(bas), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    return Image.open(png).convert('RGB').crop((0, 0, 128, 128))  # (no window manager: it stands at 0, 0)


def rows(bas, start, n):
    """n lines of a program from the one that begins with start, and its number there."""
    l = open(bas, encoding='latin-1').read().splitlines(); i = next(k for k, r in enumerate(l) if r.startswith(start)); return [r[:73] for r in l[i:i + n]], i + 1


def film(d):
    p = d.px; w = d.win; drag = lambda a, b, s=.9, **k: d.stroke([p(*a), p(*b)], s, **k); L = d.home + '/bas/house'
    d.say('A house, with the plain tools: Rectangle, Line, Fill. DRAW *remembers* each step.', box=TOP, tail=False); d.rename('', 'HOUSE')
    d.key('shift+r'); d.click(d.chip(3)); drag((0, 0), (127, 127)); d.click(d.chip(10)); drag((0, 100), (127, 127)); d.click(d.chip(29)); drag((50, 62), (102, 108)); d.click(d.chip(22)); drag((70, 82), (84, 108)); d.click(d.chip(30)); drag((88, 74), (97, 83), .6)
    d.key('l'); d.click(d.chip(24)); drag((44, 62), (76, 36), .7); drag((76, 36), (108, 62), .7); drag((108, 62), (44, 62), .7); d.key('f'); d.click(p(76, 52)); d.wait(.8)
    d.say('A new layer, and a tree with the brush. And a word with the Text tool.', box=TOP, tail=False); d.key('ctrl+shift+n'); d.wait(.6); d.rename('', 'TREE'); d.key('b'); d.key(']', 5, .08); d.click(d.chip(19)); drag((24, 104), (24, 76), .7); d.key(']', 8, .06); d.click(d.chip(9)); d.stroke([p(16, 70), p(32, 70), p(24, 56), p(17, 66)], 1.2); d.wait(.4)
    d.key('t'); d.wait(.6); d.click(d.chip(31)); d.click(p(12, 12)); d.wait(.4); d.type('MY HOUSE', 90); d.wait(.6); d.key('Escape'); d.wait(.8)
    d.say('FILE > ==EXPORT QB64 PROJECT==, `Ctrl+Shift+Q`. A name for it.', box=TOP, tail=False); d.menu('file', 'EXPORT QB64'); d.file_window(); d.wait(1)
    with d.cut(): d.save_as(L + '.bas', 10); d.wait(1.2)
    d.say('A program, and a folder with what it needs: the tree as a PNG, the font of the word.', at=d.answer(0), box=TOP); d.wait(2.4); d.click(d.answer(0)); d.wait(.6)
    d.say('The door should be blue? Change it, `Ctrl+Shift+Q`: the *same* program again, without a question.', at=p(76, 96), box=TOP); d.click(d.layer('HOUSE')); d.wait(.3); d.key('f'); d.click(d.chip(3)); d.click(p(76, 96)); d.wait(.8); d.key('ctrl+shift+q'); d.wait(2.4); d.click(d.answer(0)); d.wait(.6)
    d.say('No folder beside it? FILE > EXPORT, the tab ==QB==: a *QB64 PROGRAM* has all in one file.', box=(380, 60), tail=False); d.menu('file', 'EXPORT...'); d.wait(1.4); d.click(w('TAB_QB')); d.wait(1); d.click(w('FMT', .3, .044 + .075 * 7)); d.wait(2); d.click(w('CANCEL')); d.wait(.6)
    d.say('And for a *game*? Its layer, a selection around the tree ...', at=p(24, 70), box=TOP); d.click(d.layer('TREE')); d.wait(.4); d.key('m'); drag((3, 38), (46, 111), 1.2); d.wait(.6)
    d.say('... then ==GET / PUT ARRAY AS DATA==. A sprite as numbers.', box=(380, 60), tail=False); d.menu('file', 'EXPORT...'); d.wait(1.4); d.click(w('TAB_QB')); d.wait(.6); d.click(w('FMT', .3, .044 + .075 * 2)); d.wait(1.6); d.click(w('OK')); d.save_as(d.home + '/bas/tree.put.bas', 10); d.wait(1.6); d.hush()
    with d.cut():
        im = ran(d, L + '.bas'); c = d.home + '/cards/'; r, n = rows(L + '.bas', 'SUB HOUSE_1', 20); code(c + 'house/house.png', 'house.bas', r, top=n, last=9)
        m, k = rows(L + '.bas', "' --- Compositing", 14); code(c + 'main/main.png', 'house.bas', m, top=k, last=6)
        a, _ = rows(d.home + '/bas/tree.put.bas', "' tree", 3); b, k2 = rows(d.home + '/bas/tree.put.bas', 'treeDat:', 20); code(c + 'tree/tree.png', 'tree.put.bas', b, top=k2, last=6); window(c + 'ran/ran.png', 'house', im, 2)
    d.say('Now look *into* the program. Each layer has its line: a SUB for the house, a picture for the tree, a SUB for the word.', box=(1300, 1130), tail=False); d.show(c + 'main/main.png', 5.5)
    d.say('And the house? These are *your* steps. Rectangles, lines, a fill, with your colors. You can read them, and change them.', box=(1300, 1130), tail=False); d.show(c + 'house/house.png', 7)
    d.say('Built with QB64-PE, and started: BASIC draws your picture.', box=TOP, tail=False); d.show(c + 'ran/ran.png', 5)
    d.say('The sprite is a list of numbers. Copy it into *your* game, and PUT shows it.', box=(1300, 1130), tail=False); d.show(c + 'tree/tree.png', 5)
