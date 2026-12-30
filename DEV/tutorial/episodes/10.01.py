"""EP10.01: the OPEN window (preview, PICTURES, typing, up, MY PLACES), then the BROWSER panel: pictures dragged from it onto the Layers panel."""
import os, shutil
from PIL import Image
from film import ROOT
TITLE = '10.01 - The file window and Browser'
TOP = (420, 60)
LOW = (520, 1100)
LEARN = ['Look before you open', 'Type to find', 'Your own places', 'The Browser panel', 'Drag pictures in']
NEXT = ['Save, open, never lose it', 'Layers, the basics', 'Every layer its own file']
COLORS = dict(N='#1c1c30', Y='#ffd23c', O='#c8911e', W='#ffffff', B='#1e6ec8', L='#6ebeff', F='#ff821e', G='#28a050', S='#e6c88c')
ART = """
NNNNNNNNNNNNNNNN
NYYYYYNNNNNNNNNN
NYYYYYYNNNNNNNNN
NYYYYYYYYYYYYYYN
NYLLLLLLLLLLLLYN
NYLLLLLLLLLLLLYN
NYLLLFFNNLLLLLYN
NYLFFFFFNFLLLLYN
NYLFWWFFFFLLLLYN
NYLFFFFFNFLGLLYN
NYLLLFFLLLLGLLYN
NYLLLLLLLLLLGLYN
NYLBBBBBBBBGBBYN
NYSSSSSSSSSSSSYN
NOOOOOOOOOOOOOON
NNNNNNNNNNNNNNNN""".split()
SETS = dict(SEA=('reef', 'fish fishblue crab jelly shark starfish chest seaweed'), FARM=('farm', 'owl rooster sheep tractor cloud sun moon'),
            TOWN=('neon', 'car car2 cat hotel poster walker'), FAIR=('carnival', 'balloon horse juggler wheel bunting'))


def art(at):
    """Four folders of pictures from the animations in SAMPLES, each with its scene and one GIF that moves."""
    P = os.path.join(ROOT, 'SAMPLES/ANIMPROJECTS')
    for sub, (src, names) in SETS.items():
        os.makedirs(f'{at}/{sub}', exist_ok=True)
        for n in names.split() + ['']:
            im = Image.open(f'{P}/{src}/' + (f'brushes/{n}.gif' if n else f'{src}.gif')); im.seek(0); im.convert('RGBA').save(f'{at}/{sub}/{n or sub.lower()}.png')
        shutil.copy(f'{P}/{src}/{src}.gif', f'{at}/{sub}/{sub.lower()}-moves.gif')


def before(d):
    at = d.home + '/art'; art(at); d.picture(Image.new('RGBA', (160, 120)), 'new')
    d.move((1500, 1350))


def film(d):
    f = d.file; w = d.flw; B = '.brf'
    d.say('`Ctrl+O`. Opening, saving, every export: it is always *this* window.', box=TOP, tail=False); d.wait(.5); d.key('ctrl+o'); d.file_window()
    with d.cut(): d.key('ctrl+l'); d.wait(.5); d.type(d.home + '/art/SEA', 10); d.wait(.6); d.key('Return'); d.wait(.8); d.click(w('VIEW_1')); d.wait(.4)
    d.wait(1.2)
    d.say('One click shows a file on the right. A GIF even *plays* there.', at=w('PV'), box=TOP); d.click(f('chest.png')); d.wait(1); d.click(f('sea-moves.gif')); d.wait(2.6)
    d.say('==PICTURES== shows them all. `Ctrl` and the wheel: bigger, smaller.', at=w('VIEW_2'), box=TOP); d.click(w('VIEW_2')); d.wait(1); d.move(w('LI')); d.hold('ctrl'); d.wheel(True, 3, .3); d.wait(.6); d.wheel(False, 3, .3); d.let_go('ctrl'); d.wait(.8)
    d.say('Too many? Just *type*. `fis`, and only the fish are left. (A starfish is a fish, too.)', at=w('FIND'), box=TOP); d.type('fis', 220); d.wait(1.6)
    d.say('`Esc`: all of them again.', at=w('FIND'), box=TOP); d.key('Escape'); d.wait(1)
    d.say('`Backspace` goes up a folder. A click on a part of the path goes there, too.', at=w('PATH', fx=.2), box=TOP); d.key('BackSpace'); d.wait(1.6)
    d.say('A folder you need often? *Right-click*, ==ADD TO MY PLACES== ...', at=f('SEA', fx=.5), box=TOP); d.right_click(f('SEA')); d.wait(1); x, y = d.at; d.click((x + 150, y + 187)); d.wait(1)
    d.say('... and it is one click away. From every folder, on every day.', at=d.place('SEA'), box=TOP); d.double_click(f('FARM')); d.wait(1.4); d.click(d.place('SEA')); d.wait(1.4)
    d.say('A double-click opens it: the sea.', at=f('sea.png'), box=TOP); d.double_click(f('sea.png')); d.wait(2)
    d.say('And now the same thing as a *panel*: VIEW > PANELS > ==BROWSER==. It stays open while you draw.', box=TOP, tail=False); d.menu('view', 'PANELS', 'BROWSER'); d.wait(1.6);
    def win(): return next(list(map(int, l.split()[2:6])) for l in open(d.dump) if l.startswith('WIN browser '))
    def row(n):  # (wheeled into view)
        for _ in range(12):
            try: at = f(n, B, fx=.5); return at
            except SystemExit: d.move(w('LI', B)); d.wheel(False, 1); d.wait(.4)
    d.say('Take it by its title, out of the way. ==PREVIEW== off, and there is more room.', at=w('PVB', B), box=LOW); x, y, a, h = win(); t = ((x + a / 2) * 3, y * 3 + 12); d.stroke([t, (t[0] + 60, 128)], 1.2); d.wait(.5); d.click(w('PVB', B)); d.wait(.8)
    d.say('The dots between the parts: *drag*, and one gets wider.', at=w('PL', B, fx=1), box=LOW); q = w('PL', B, fx=1); d.stroke([(q[0] + 6, q[1]), (q[0] - 120, q[1])], 1.2); d.wait(1)
    d.say('Now the best of it. *Drag* a picture onto the Layers panel: it is a new layer.', at=d.layer(''), box=LOW); L = d.layer(''); d.stroke([row('shark.png'), (L[0] - 200, L[1] + 150), (L[0], L[1] + 20)], 1.8); d.wait(1.4)
    d.say('And two more.', at=d.layer(''), box=LOW)
    for n in ('chest.png', 'crab.png'): d.stroke([row(n), (L[0] - 200, L[1] + 150), (L[0], L[1] + 20)], 1.5); d.wait(1.2)
    d.say('Its ==X== closes it. Next time it opens where you left it.', at=w('FIND', B), box=LOW); x, y, a, h = win(); d.click(((x + a - 5) * 3, y * 3 + 12)); d.wait(1)
    d.say('`V`, the Move tool, and everything finds its place.', at=d.px(80, 60), box=(420, 1130)); d.key('v'); p = d.px
    for n, a, b in (('crab', (80, 62), (74, 104)), ('chest', (80, 62), (106, 98)), ('shark', (80, 62), (58, 28))): d.click(d.layer(n)); d.wait(.3); d.stroke([p(*a), p(*b)], 1.1); d.wait(.4)
    d.move((1300, 1380)); d.wait(2.5)
