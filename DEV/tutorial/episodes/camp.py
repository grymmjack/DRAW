"""What the films of chapter 13 share: the theme CAMPFIRE in the state a film starts with (it is made for the film and gone after it),
the night picture, and where the inspector's buttons, rows and values are (the dump's TEBTN / TETR / TEROW / TEN lines)."""
import atexit, os, shutil, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import campart
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
MINE = os.path.join(ROOT, 'ASSETS/THEMES/CAMPFIRE')
CFG = MINE + '/THEME.CFG'
TOOLS = MINE + '/IMAGES/TOOLBOX/'
ARGS = ['--theme-edit', '--theme-name', 'CAMPFIRE', '--theme-edit-base', 'DEFAULT']
OFF = (1100, 1380)   # the pointer out of the way
MID = (560, 420)     # a bubble's corner: on the picture
LOW = (560, 1020)    # below it
ART = """
........yy......
.......yeey.....
......yeeey.....
......yeeeey....
.....yeereey....
....yeerrreey...
....yerrwrrey...
....yerwwwrey...
.....erwwwre....
......rwwwr.....
..bb...www...bb.
..bttbb...bbttb.
....bbttttbb....
..bbttbb.bbttbb.
..bbb.......bbb.
................""".split()
COLORS = dict(y='#ffd75a', e='#ff7a1e', r='#c8321e', w='#fff4dc', b='#5a3a2c', t='#c48a54')


def gone():
    if os.path.isdir(MINE): shutil.rmtree(MINE)


def clear(): gone(); atexit.register(gone)

# what film 13.04 sets by hand, before the eight colors: later films keep it
BYHAND = [('MENU_BAR_FG', '255,215,90,255 EXACT'), ('MENU_BAR_BORDER', '255,163,0,255 EXACT'), ('STATUS_BG_COLOR', '90,58,44,255 EXACT'), ('ICON_BAR_BG', '90,58,44,255 EXACT')]


def theme(colors=False, icons=(), pointer=False, splash=False, values=()):
    """CAMPFIRE as far as the films before have brought it. values = [('TOOLBAR', 'KEY', 'value')]."""
    clear(); shutil.copytree(os.path.join(ROOT, 'ASSETS/THEMES/DEFAULT'), MINE); open(MINE + '/.theme-base', 'w').write('DEFAULT\n')
    if colors: t = open(CFG, encoding='latin-1').read(); open(CFG, 'w', encoding='latin-1').write('# CAMPFIRE: a warm night outside\n\nCOLORS=' + campart.COLORS + '\n\n' + t)
    if colors: values = BYHAND + list(values)
    if values:
        t = open(CFG, encoding='latin-1').read().split('\n')
        for key, v in values:
            n = next(i for i, l in enumerate(t) if l.split('=')[0].strip() == key); t[n] = f'{key} = {v}'
        open(CFG, 'w', encoding='latin-1').write('\n'.join(t))
    for n in icons: campart.icon(n).save(TOOLS + n + '.png')
    if pointer: campart.image(campart.POINTER).save(MINE + '/CURSORS/cursor-brush.png')
    if splash: campart.night(91, 146, .7, (.72, .13)).convert('RGB').save(MINE + '/splash.png')


def palette(home):
    """CAMPFIRE's twelve colors, for the second DRAW."""
    open(home + '/CAMPFIRE.GPL', 'w').write(campart.gpl()); return home + '/CAMPFIRE.GPL'


def scene(d): d.layers('128', ('NIGHT', campart.night(128, 128))); d.fit(); d.move(OFF); d.wait(.4)


# ----- the inspector -----
def lines(d, key, ext=''):
    try: return [l.rstrip('\n') for l in open(d.dump + ext, encoding='latin-1') if l.startswith(key + ' ')]
    except OSError: return []


def on(d, want=True, pick=True):
    """The inspector there, or not (Ctrl+Alt+`); pick=False: INSPECT off again, nothing lights up under the pointer."""
    if bool(lines(d, 'TESTATE')) != want: d.key('ctrl+alt+grave'); d.wait(1)
    if want and not pick: d.click(btn(d, 'INSPECT')); d.wait(.4); d.move(OFF); d.wait(.3)


def find(d, get, what, secs=8, ext=''):
    for _ in range(int(secs * 5)):
        r = get()
        if r: return r
        time.sleep(.2)
    raise SystemExit(f'film: the inspector has no {what}\n' + '\n'.join(lines(d, 'TEROW', ext)[:40] + lines(d, 'TEBTN', ext)[:3]))


def mid(box, fx=.5, fy=.5): x, y, w, h = map(int, box); return round(x + w * fx), round(y + h * fy)


def btn(d, name, ext=''):
    return find(d, lambda: next((mid(l.split()[2:6]) for l in lines(d, 'TEBTN', ext) if l.split()[1] == name), None), 'button ' + name)


def item(d, text, ext=''):
    return find(d, lambda: next((mid(l.split(' ', 5)[1:5], .3) for l in lines(d, 'TEMENU', ext) if l.split(' ', 5)[5].startswith(text)), None), 'menu row ' + text)


def node(d, name, fx=.5, fy=.5, ext=''):
    """A part on the screen, by the start of 'nkey label' or of its label."""
    def get():
        ps = [p for p in (l.split(' ', 7) for l in lines(d, 'TEN', ext)) if int(p[4]) > 0]
        for hit in (str.__eq__, str.startswith):  # (BUTTON FILL is not BUTTON FILL WITH FG COLOR)
            for p in ps:
                if hit(p[7], name) or hit(p[7].split(' ', 1)[-1], name): return mid(p[2:6], fx, fy)
    return find(d, get, 'part ' + name)


def _rolled(d, key, match, over, what, fx, ext, top=True):
    """A row of a list, by rolling the list until it is in view."""
    get = lambda: next((l.split(' ')[1:] for l in lines(d, key, ext) if match(l)), None)
    r = get()
    for up, n in ((False, 60), (True, 120)) if r is None else ():
        d.move(over())
        for _ in range(n):
            d.wheel(up, 1, .05); time.sleep(.12); r = get()
            if r: break
        if r: time.sleep(.5); r = get(); break
    if r is None: raise SystemExit(f'film: no {what}')
    return r


def tree(d, label, fx=.3):
    over = lambda: mid(lines(d, 'TETR')[5].split(' ')[1:5], .4)
    return mid(_rolled(d, 'TETR', lambda l: l.split(' ', 5)[5] == label, over, 'tree row ' + label, fx, '')[:4], fx)


def _row(d, name, ext=''):
    over = lambda: mid(lines(d, 'TEROW', ext)[len(lines(d, 'TEROW', ext)) // 2].split(' ')[1:5], .2)
    return _rolled(d, 'TEROW', lambda l: l.split(' ', 7)[7] == name or l.split(' ', 7)[7].endswith('/' + name), over, 'row ' + name, 0, ext)


def row(d, name, fx=.2, ext=''): return mid(_row(d, name, ext)[:4], fx)


def val(d, name, part='text', ext=''):
    """A key's value: 'text' (a number, a word), 'swatch', 0 .. 3 (a color's red, green, blue, alpha), 'dropper' / 'edit' (the button at the end)."""
    r = _row(d, name, ext); x, y, w, h, vx = map(int, r[:5]); s = h / 10; yy = round(y + h / 2)
    if part in ('dropper', 'edit'): return round(x + w - (6 if part == 'dropper' else 12) * s), yy
    return round(vx + (4 if part == 'swatch' else 12 if part == 'text' else 11 + part * 17 + 8) * s), yy


def value(d, name, ext=''): return next((l.split(' ', 2)[2] for l in lines(d, 'TEVAL', ext) if l.split(' ', 2)[1] == name), '')


def typed(d, name, v, part=0, ext=''):
    """A value typed in: a double-click on it, the new one, Enter."""
    d.double_click(val(d, name, part, ext)); d.wait(.5); d.key('ctrl+a'); d.type(v); d.wait(.4); d.key('Return'); d.wait(.6)


# ----- the second DRAW, where a picture of the theme is drawn -----
class Second:
    """The DRAW that EDIT opens: its window put at x, y, w, h of the screen, its own dump. Colors by their letter in campart.C."""
    def __init__(s, d, x, y, w, h):
        s.d = d; s.box = (x, y, w, h)
        for _ in range(100):
            time.sleep(.2); ids = subprocess.run(['xdotool', 'search', '--name', '^DRAW v'], env=d.env, capture_output=True, text=True).stdout.split()
            if len(ids) > 1: break
        else: raise SystemExit('film: no second DRAW')
        s.first = min(ids, key=int); s.win = max(ids, key=int); time.sleep(2)
        s.place(); time.sleep(1.5)

    def place(s):
        """Its window to the box, again until it stays there (DRAW sets its own size while it starts)."""
        want, good = list(s.box), 0
        for _ in range(40):
            subprocess.run(['xdotool', 'windowsize', s.win, *map(str, want[2:]), 'windowmove', s.win, *map(str, want[:2]), 'windowactivate', s.win], env=s.d.env); time.sleep(.5)
            g = dict(l.split('=') for l in subprocess.run(['xdotool', 'getwindowgeometry', '--shell', s.win], env=s.d.env, capture_output=True, text=True).stdout.split() if '=' in l)
            now = [int(g[k]) for k in ('X', 'Y', 'WIDTH', 'HEIGHT')]; scr = s.state('SCR') or [1, 1]
            good = good + 1 if all(abs(a - b) < 9 for a, b in zip(now, want)) and abs(now[2] / int(scr[0]) - now[3] / int(scr[1])) < .05 else 0
            if good == 3: s.box = tuple(now); return
        raise SystemExit(f'film: the second DRAW is at {now}, not {want} (SCR {scr})')

    def state(s, key):
        was = s.d.dump; s.d.dump = s.d.home + '/dump2.txt'
        try: return s.d.state(key)
        finally: s.d.dump = was

    @property
    def k(s): return s.box[2] / int(s.state('SCR')[0])

    def at(s, x, y): return round(s.box[0] + x * s.k), round(s.box[1] + y * s.k)

    def px(s, x, y):
        z = int(s.state('VIEW')[0]) / 100; ox, oy = map(int, s.state('CVORG')[:2]); return s.at(ox + (x + .5) * z, oy + (y + .5) * z)

    def chip(s, c):
        x, y, w, h = map(int, s.state('PSTRIPG')[:4]); return s.at(x + (campart.C[c]) * w + w / 2, y + h / 2)

    def fit(s):
        """Its picture as large as it goes, the Brush in hand."""
        x, y, w, h = map(int, next(p[6:10] for p in (l.split() for l in open(s.d.home + '/dump2.txt', encoding='latin-1')) if p and p[0] == 'BTN' and p[1] == 'toolbox' and p[5] == 'hand'))
        s.d.double_click(s.at(x + w / 2, y + h / 2)); time.sleep(.5); s.d.key('b'); time.sleep(.3)

    def close(s, secs=2):
        """Away with it (its picture is saved), the first DRAW has the keys again."""
        subprocess.run(['xdotool', 'windowactivate', s.win], env=s.d.env); s.d.key('ctrl+q'); time.sleep(secs); subprocess.run(['xdotool', 'windowactivate', s.first], env=s.d.env); time.sleep(.5)

    def draw(s, art, colors=None, was=None):
        """Draws the letters of art one color after the other: runs along rows or columns, whatever needs fewer strokes."""
        r = campart.rows(art); d = s.d
        for c in colors or [c for c in campart.C if c in art]:
            d.click(s.chip(c)); left = {(x, y) for y, l in enumerate(r) for x, q in enumerate(l) if q == c}
            while left:
                best = []
                for x, y in left:
                    for dx, dy in ((1, 0), (0, 1), (1, 1), (1, -1)):
                        run = [(x, y)]
                        while (run[-1][0] + dx, run[-1][1] + dy) in left: run.append((run[-1][0] + dx, run[-1][1] + dy))
                        if len(run) > len(best): best = run
                p = [s.px(*q) for q in best]
                if len(p) == 1: d.click(p[0])
                else: d.stroke([p[0], p[-1]], .18 + .05 * len(p))
                left -= set(best)
