"""EP11.10: the INSPECTOR's HISTORY tab writes QB64 statements while a house is drawn: LINE, B, BF, PAINT, CIRCLE; a row and its shape, a step back, SAVE .BAS, the program run; an SVG and an ANSI looked into."""
import os
from PIL import Image
TITLE = '11.10 - Your drawing as code'
TOP = (380, 100)
KEYS_AT = 0  # (top left: at the bottom they would lie over the code)
LEARN = ['Open the inspector', 'Draw and read along', 'A row and its shape', 'Save it as a program', 'Look into other layers']
NEXT = ['Your art as a QB64 program', 'Undo and the history', 'Code layers, a first look']
COLORS = dict(k='#1e1e28', b='#3c5fa5', g='#50b45a', y='#ffd250', r='#eb3c3c', w='#dcdce6', o='#be7832')
ART = """
................
kkkkkkkkkkkkkkkk
kbbbbbbbbbbbbbbk
kkkkkkkkkkkkkkkk
k..............k
k.rrrrr.wwww...k
k..............k
k...yyy.www.ww.k
k...ooo.wwwww..k
k..............k
k.rrr.gggg.ww..k
k..............k
k.www.yy.......k
k..............k
kkkkkkkkkkkkkkkk
................""".split()


def before(d): d.new_image('64'); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = d.px; i = d.insp; box = (1850, 420)
    def drag(key, c, a, b, secs=.7): d.click(d.chip(c)); d.key(key); d.stroke([p(*a), p(*b)], secs); d.wait(.5)
    d.say('Everything that you draw is also a small *program*. Do you want to see it? VIEW > PANELS > ==INSPECTOR==, the tab HISTORY.', box=TOP, tail=False); d.menu('view', 'PANELS', 'INSPECTOR'); d.wait(1.4)
    p = d.px; d.key('b'); d.fit(); d.move((1500, 300)); d.click(i('fold')); d.wait(.8)
    d.say('The sky, with `F`: ==PAINT==, from where, in which color.', box=box, tail=False); d.click(d.chip(4)); d.key('f'); d.click(p(20, 20)); d.wait(1.6)
    d.say('A line: ==LINE==, from where, to where, in which color. And another fill below it.', box=box, tail=False); drag('l', 10, (0, 50), (63, 50)); d.wait(1); d.key('f'); d.click(p(8, 58)); d.wait(1.6)
    d.say('A box is a LINE with a `B`.', box=box, tail=False); drag('r', 19, (16, 28), (46, 50)); d.wait(1.6)
    d.say('A *filled* one has `BF`. The door, and a window.', box=box, tail=False); d.key('f'); d.click(d.chip(30)); d.click(p(30, 40)); drag('shift+r', 22, (34, 39), (41, 49)); drag('shift+r', 3, (21, 34), (28, 40)); d.wait(1.2)
    d.say('The roof: three lines and a PAINT.', box=box, tail=False); drag('l', 24, (12, 27), (31, 11), .5); drag('l', 24, (31, 11), (50, 27), .5); drag('l', 24, (50, 27), (12, 27), .5); d.key('f'); d.click(p(31, 20)); d.wait(1)
    d.say('And the sun is a ==CIRCLE==.', box=box, tail=False); drag('shift+c', 30, (50, 4), (60, 14)); d.wait(1.6)
    r = '(34, 39)-(41, 49)'
    d.say('*Point* at a row, and the picture shows what it has drawn: the door.', at=i(r), box=box); d.move(i(r)); d.wait(2.2)
    d.say('*Click* it, and the picture is as it was then. What comes after it is dim, and not lost: `Ctrl+Y`, step by step, or a click on the last row.', at=i(r), box=box); d.click(i(r)); d.wait(2.4); d.key('ctrl+y'); d.wait(.6); d.key('ctrl+y'); d.wait(.6); d.move(i(r)); d.wheel(False, 6, .1); d.wait(.4); d.click(i('PAINT (55')); d.wait(1.4)
    d.say('==COPY== takes the rows along, for a program of your own. ==SAVE .BAS== makes a whole one.', at=i('btn:SAVE .BAS'), box=box); d.move(i('btn:COPY')); d.wait(1); d.click(i('btn:SAVE .BAS')); d.file_window(); d.wait(.6)
    bas = d.home + '/bas/house.bas'; os.makedirs(os.path.dirname(bas), exist_ok=True)
    with d.cut():
        d.save_as(bas, 10); d.wait(1); d.key('Escape'); im = d.episode('10.09')['ran'](d, bas).crop((0, 0, 64, 64)); from cards import code, window
        c = d.home + '/cards/'; rows = [l[:73] for l in open(bas, encoding='latin-1').read().splitlines()]; code(c + 'prog/prog.png', 'house.bas', rows[:26], last=7); window(c + 'ran/ran.png', 'house', im, 4)
    d.say('That is all of it. No picture file: only what you did.', box=(1300, 1130), tail=False); d.show(c + 'prog/prog.png', 5.5)
    d.say('Built with QB64-PE, and started: your house, drawn by its own little program.', box=TOP, tail=False); d.show(c + 'ran/ran.png', 5)
    with d.cut(): d.key('Escape'); d.wait(.4); d.open_one('SAMPLES/SVG/GJ 2024 Logo.svg'); d.wait(1.4); d.fit(); d.move((1500, 300)); d.wait(.6)
    d.say('The inspector knows other layers, too. A vector layer is ==SVG== in there ...', at=i('tab:SVG'), box=box); d.click(i('tab:SVG')); d.wait(2.4)
    with d.cut():
        a = d.home + '/ansi/HELLO.ANS'; os.makedirs(os.path.dirname(a), exist_ok=True)
        with open(a, 'wb') as f: f.write(b'\r\n'.join([b'\x1b[0;1;34m' + b'\xdc' * 80, b'\x1b[1;37;44m   \x1b[33mHELLO\x1b[37m, this is \x1b[31mA\x1b[32mN\x1b[33mS\x1b[35mI\x1b[37m text!' + b' ' * 52 + b'\x1b[0m', b'\x1b[1;34m' + b'\xdf' * 80 + b'\x1b[0m', b'']))
        d.open(a); d.wait(1.6); d.menu('view', 'PANELS', 'INSPECTOR'); d.wait(1); d.fit(); d.move((1012, 548)); d.wheel(True, 4, .3); d.wait(.5); d.move((1500, 300)); d.wait(.6)
    d.say('... and an ANSI page has its cells, and the ==codes== of the file.', at=i('tab:ANSI CODES'), box=box); d.click(i('tab:CELLS')); d.wait(1.6); d.click(i('tab:ANSI CODES')); d.move((1500, 300)); d.wait(2.6)
