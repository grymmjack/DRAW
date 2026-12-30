"""EP11.16: the last one: ?, the cheat sheet and the manual; HELP > EXAMPLES: an animated scene, a RIP menu, a code layer; how to show your own work; where to ask; a wall of what was drawn in all films.
The wall: uv run -q --with pillow python DEV/tutorial/wall.py "FOLDER OF THE PLAYLISTS" ~/.cache/draw-tutorial-wall.png"""
import os, shutil
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
TITLE = '11.16 - Where to go from here'
TOP = (380, 100)
LEARN = ['Find any command', 'Where the help is', 'Samples to open', 'Show your work', 'Where to ask']
NEXT = ['A tour of the window']
COLORS = dict(k='#1e1e28', b='#6eb4fa', w='#ffffff', n='#8c5a32', m='#5a3720', r='#eb3c3c', y='#ffd250', g='#50aa50', d='#3c8c46')
ART = """
bbbbbbbbbbbbbbbb
bbwwbbbbbbbbbbbb
bwwwwbbbbbbbwwbb
bbbbbbnnbbbwwwwb
bbbyyyyyyyyybbbb
bbbyyyyyyyyyybbb
bbbyyyyyyyyybbbb
bbbbbbnnbbbbbbbb
bbbrrrrrrrrrbbbb
bbrrrrrrrrrrbbbb
bbbrrrrrrrrrbbbb
bbbbbbnnbbbbbbbb
bbbbbbnmbbbbbbbb
gggggbnmbbgggggg
dgggggnmggggdggg
ggdgggnmggdggggg""".split()
B = '.brf'  # (the BROWSER panel's dump)


def before(d): d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    f = d.file; w = d.flw; side = (1300, 1180)
    def row(n):  # (wheeled into view)
        for _ in range(20):
            try: return f(n, B, fx=.5)
            except SystemExit: d.move(w('LI', B)); d.wheel(False, 1); d.wait(.35)
        raise SystemExit(f'film: no {n} in the BROWSER')
    def go(*names):
        d.menu('help', 'EXAMPLES'); d.wait(1)
        for n in names[:-1]: d.double_click(row(n)); d.wait(1)
        d.double_click(row(names[-1])); d.wait(.8); d._dont_save()
        with d.cut(): d.wait(2); d.fit(); d.move((1500, 1350)); d.wait(.5)
    d.say('You have seen a lot of DRAW. Nobody keeps all of it in mind. You only need to know where to *look*.', box=TOP, tail=False); d.wait(2)
    d.say('`?` finds any command by its name. A few letters, and its key stands beside it.', box=TOP, tail=False); d.key('question'); d.wait(.9); d.type('mirror', 200); d.wait(2.4); d.key('Escape'); d.wait(.6)
    d.say('HELP has the ==CHEAT SHEET==: the keys on one page.', box=side, tail=False); d.menu('help', 'CHEAT'); d.wait(3); d.key('Escape'); d.wait(.6)
    d.say('And the ==MANUAL==, with more than these films could show.', box=side, tail=False); d.menu('help', 'MANUAL', point=True); d.wait(2.4); d.key('Escape'); d.wait(.5)
    d.say('HELP > ==EXAMPLES==: a panel with many things to open and take apart. An animated scene?', box=side, tail=False); d.menu('help', 'EXAMPLES'); d.wait(1.4)
    with d.cut(): d.click(w('PVB', B)); d.wait(.6); d.click(w('VIEW_0', B)); d.wait(.6)
    d.double_click(row('ANIMSCENES')); d.wait(1); d.double_click(row('alien-attack')); d.wait(1); d.double_click(row('alien-attack.draw')); d.wait(1); d._dont_save()
    with d.cut(): d.wait(3); d.move((1500, 1350)); d.wait(.6)
    d.say('`0` and `Enter` on the number pad. How is it done? Look at its *layers* and its X-sheet.', box=TOP, tail=False); d.key('KP_0'); d.wait(1); d.key('KP_Enter'); d.wait(5); d.key('KP_Enter'); d.wait(.4)
    d.say('A menu for a modem of 1992. Each line is still a command that you can change.', box=TOP, tail=False); go('RIP', 'MENU.RIP'); d.wait(3)
    d.say('Or a picture that is a small *program*. DRAW ships with a whole folder of them.', box=TOP, tail=False); go('CODE-LAYERS', 'CITY.draw.bas'); d.wait(4)
    d.say('And your own? Show how it *grew*: VIEW > ==CANVAS RECORDING==. It has been running all the time.', box=side, tail=False); d.menu('view', 'CANVAS REC', point=True); d.wait(2.6); d.key('Escape'); d.wait(.4)
    d.say('Or turn it into a program: FILE > ==EXPORT QB64 PROJECT==. That is what DRAW was made for.', box=side, tail=False); d.menu('file', 'EXPORT QB64', point=True); d.wait(2.6); d.key('Escape'); d.wait(.4)
    d.say('A question? Something does not work, or is missing? HELP > ==GITHUB== and ==ISSUE TRACKER==. Say what you did, and what happened.', box=side, tail=False); d.menu('help', 'ISSUE', point=True); d.wait(3); d.key('Escape'); d.wait(.4); d.hush()
    with d.cut(): wall = os.path.join(d.home, 'wall/wall.png'); os.makedirs(os.path.dirname(wall)); shutil.copy(os.path.expanduser('~/.cache/draw-tutorial-wall.png'), wall)
    d.show(wall, 3)
    d.say('This is what came out of these films. *One* program, many ways.', box=(960, 1290), tail=False); d.wait(4)
    d.say('Now it is your turn. Have fun!', box=(1040, 1310), tail=False); d.wait(4); d.hush()
