"""What the films of chapter 14 share: a desk over DRAW's window (a dark ground, panes with code or a terminal's text, frames with a
title for the windows) and the programs on it, which are the real ones (planet.py builds them). Every film here has GRAB = True."""
import os, re, shutil, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet
from planet import lib
from planet import ROOT, UX, MADE
from PIL import Image, ImageDraw, ImageFont
W, H = 2560, 1440
GROUND, DOT, PANE, BAR, INK, SOFT, GOLD, LILAC = '#1b1b22', '#23232c', '#14141c', '#30303c', '#ffffff', '#9a9aa8', '#ffec8b', '#8d8dec'
WORDS = set('''DIM SHARED AS LONG INTEGER SINGLE STRING _UNSIGNED IF THEN ELSE END DO LOOP WHILE UNTIL FOR TO NEXT SUB FUNCTION SELECT CASE EXIT MOD AND OR NOT
SCREEN _NEWIMAGE _TITLE PRINT CLS PSET CIRCLE LINE PAINT _DEST _PUTIMAGE _DISPLAY _LIMIT _EXIT _RGB32 _RED32 _GREEN32 _BLUE32 _SAVEIMAGE SYSTEM RANDOMIZE USING RND SIN SQR INT
_ANDALSO _ORELSE _MAX _MIN BEEP _WRITEFILE _DIR$ _EMBEDDED$ STR$ VAL'''.split())
UXB = '#ffd28c'
ART = """
.....kkkkkk.....
...kkbbbbbbkk...
..kbbbbggbbbbk..
.kbbbbggggbbbbk.
.kbbggggggbbbbk.
kbbbgggggbbbbbbk
kbbbbggbbbbbggbk
kbbbbbbbbbbggggk
kbbbbbbbbbbggggk
kbbggbbbbbbbggbk
kbggggbbbbbbbbbk
.kbgggbbbbbbbbk.
.kbbggbbbbbbbbk.
..kbbbbbbbbbbk..
...kkbbbbbbkk...
.....kkkkkk.....""".split()
COLORS = dict(b='#2f6fb0', g='#7fae4a', k='#8d8dec')
_fonts = {}


def font(k):
    if k not in _fonts: _fonts[k] = ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS/RETRO/unscii-8.ttf'), 8 * k)
    return _fonts[k]


def _words(d, x, y, t, c, k):  # (word by word: Pillow cuts the tails of a text with a space in it)
    for w in t.split(' '):
        if w: d.text((x, y), w, c, font(k))
        x += 8 * k * (len(w) + 1)


def _parts(row, kind):
    """A row's pieces with their colors."""
    if kind == 'term':
        if row.startswith('$ ') or row.startswith('C:\\'): n = row.index(' ' if row[0] == '$' else '>') + 1; return [(row[:n], '#8fce7a'), (row[n:], INK)]
        return [(row, '#ff9696' if row.startswith('!') else '#c8c8d4')] if not row.startswith('!') else [(row[1:], '#ff9696')]
    if kind == 'text': return [(row, INK)]
    if kind == 'html': ps = re.findall(r'"[^"]*"?|</?[\w-]+|/?>|\{[A-Z]+\}|[\w-]+(?==")|[^"<>{]+|.', row)
    else: ps = [row] if row.lstrip()[:2] == "' " else re.findall(r'"[^"]*"?|\'.*|[A-Za-z_][\w$]*[&~%!#]*|[\d.]+|\s+|.', row)
    def color(t):
        if kind == 'html': return '#ff9696' if t[0] == '"' else '#78c8ff' if t[0] in '</' or t == '>' else GOLD if t[0] == '{' and t[1:2].isupper() else '#c8a0ff' if re.fullmatch(r'[\w-]+', t) and '-' in t and t != '-' else INK
        if t.lstrip().startswith(("'$", '$')): return '#ffb464'
        if t[0] == "'": return '#78a078'
        if t[0] == '"': return '#ff9696'
        if t.startswith('UX_'): return UXB
        if t.upper() in WORDS: return '#78c8ff'
        return '#c8a0ff' if t[0].isdigit() else INK
    return [(t, color(t)) for t in ps]


def pane(im, x, y, w, h, name, rows, kind='bas', k=4, new=(), first=1, app=''):
    """An editor or a terminal with rows in it at x, y; new = the rows that are marked. What does not fit is an error."""
    d = ImageDraw.Draw(im); d.fontmode = '1'; bar = 18 * k; step = 12 * k
    d.rectangle((x - k, y - k, x + w + k, y + h + k), '#50506e'); d.rectangle((x, y, x + w, y + h), PANE); d.rectangle((x, y, x + w, y + bar), BAR)
    _words(d, x + 6 * k, y + 5 * k, name, INK, k); app = app or {'term': 'A TERMINAL', 'text': ''}.get(kind, 'YOUR EDITOR')
    _words(d, x + w - 8 * k * (len(app) + 1), y + 5 * k, app, SOFT, k)
    num = 0 if kind in ('term', 'text') else 5; yy = y + bar + 6 * k
    for i, r in enumerate(rows):
        assert (len(r) + num) * 8 * k + 8 * k <= w, f'{name}: {len(r)} letters, {(w - 8 * k) // (8 * k) - num} fit: {r}'
        assert yy + step <= y + h + 2 * k, f'{name}: {len(rows)} rows, {i} fit'
        if i in new: d.rectangle((x + 4 * k, yy - 2 * k, x + w - 4 * k, yy + 9 * k), '#2c2c4c'); d.rectangle((x + 4 * k, yy - 2 * k, x + 5 * k, yy + 9 * k), GOLD)
        xx = x + 8 * k
        if num: _words(d, xx, yy, f'{first + i:3}', '#5c5c6c', k); xx += num * 8 * k
        for t, c in _parts(r, kind) if r else (): _words(d, xx, yy, t, c, k); xx += 8 * k * len(t)
        yy += step


class Desk:
    """What lies over DRAW while the film is about other programs."""
    def __init__(s, d):
        from Xlib import X
        s.d = d; s.x = d.x; s.X = X; r = s.x.screen().root; s.progs = []; s.im = None; s.home = os.path.join(d.home, 'QB64'); os.makedirs(s.home, exist_ok=True)
        s.win = r.create_window(0, 0, W, H, 0, s.x.screen().root_depth, X.InputOutput, X.CopyFromParent, background_pixel=0x1b1b22)
        s.gc = s.win.create_gc(); a = s.x.intern_atom('_MOTIF_WM_HINTS'); s.win.change_property(a, a, 32, [2, 0, 0, 0, 0])
        s.win.set_wm_name('DESK'); s.win.set_wm_normal_hints(flags=1 | 4 | 16 | 32, x=0, y=0, min_width=W, min_height=H, max_width=W, max_height=H); s.win.map(); s.x.sync(); time.sleep(.5)
        subprocess.run(['xdotool', 'windowmove', str(s.win.id), '0', '0'], env=d.env); s.show()

    def show(s, *panes, frames=()):
        """The desk with panes on it (each the arguments of pane()) and a frame with a title for each program of frames."""
        im = Image.new('RGB', (W, H), GROUND); dr = ImageDraw.Draw(im); dr.fontmode = '1'
        for y in range(12, H, 24):
            for x in range(12, W, 24): dr.rectangle((x, y, x + 2, y + 2), DOT)
        for p in panes: a, kw = p; pane(im, *a, **kw)
        for box, title in [(p.box, p.title) for p in s.progs] + list(frames):
            x, y, w, h = box; dr.rectangle((x - 4, y - 42, x + w + 3, y + h + 3), '#50506e'); _words(dr, x + 14, y - 32, title, INK, 3); _words(dr, x + w - 36, y - 32, 'x', INK, 3)
        pm = s.win.create_pixmap(W, H, s.x.screen().root_depth); pm.put_pil_image(s.gc, 0, 0, im); s.win.change_attributes(background_pixmap=pm)
        s.win.clear_area(0, 0, 0, 0); pm.free(); s.x.sync(); subprocess.run(['xdotool', 'windowactivate', str(s.win.id)], env=s.d.env)
        for p in s.progs: p.up()
        time.sleep(.3)

    def files(s, name):
        """The program's page and source in the folder that the film works in."""
        src, fs, _ = planet.PROGS[name]; open(s.home + '/planet.bas', 'w', encoding='latin-1').write(src())
        for f, c in fs.items(): open(os.path.join(s.home, f), 'w').write(c)

    def start(s, name, box, title='PLANET MAKER', args=(), env=None, cwd=None, files=True):
        """A program of planet.PROGS, its window at box."""
        if files and planet.PROGS[name][1]: s.files(name)
        p = Prog(s, name, box, title, args, env or {}, cwd or s.home); s.progs.append(p); return p

    def quit(s, *progs):
        for p in progs or list(s.progs): p.stop(); s.progs.remove(p)

    def close(s): s.quit(); s.win.unmap(); s.x.sync(); subprocess.run('xdotool search --name "^DRAW v" windowactivate', shell=True, env=s.d.env); time.sleep(.6)


class Prog:
    def __init__(s, desk, name, box, title, args, env, cwd):
        s.desk, s.d, s.box, s.title = desk, desk.d, box, title; exe = os.path.join(MADE, name, 'prog'); s.note = os.path.join(s.d.home, f'form{len(desk.progs)}{name}.txt')
        if not os.path.exists(exe): raise SystemExit(f'film: no program {name}: python3 DEV/tutorial/episodes/planet.py build')
        if os.path.exists(s.note): os.remove(s.note)
        if name[0] == 'p':  # (QB64-PE starts a program in its own folder: PLANET MAKER lies where the film's files are)
            to = os.path.join(cwd, 'planet'); shutil.copy(exe, to + '~'); os.replace(to + '~', to); exe = to
        was = set(s._ids()); s.p = subprocess.Popen([exe, *args], cwd=cwd, env={**s.d.env, 'FILM_NOTE': s.note, **env}, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(100):
            time.sleep(.1); new = [i for i in s._ids() if i not in was]
            if new: break
        else: raise SystemExit(f'film: {name} did not start')
        s.id = new[-1]; time.sleep(.5); good = 0
        for _ in range(40):
            subprocess.run(['xdotool', 'windowsize', s.id, *map(str, box[2:]), 'windowmove', s.id, *map(str, box[:2]), 'windowactivate', s.id], env=s.d.env); time.sleep(.25)
            g = dict(l.split('=') for l in subprocess.run(['xdotool', 'getwindowgeometry', '--shell', s.id], env=s.d.env, capture_output=True, text=True).stdout.split() if '=' in l)
            good = good + 1 if all(abs(int(g[a]) - b) < 9 for a, b in zip(('X', 'Y', 'WIDTH', 'HEIGHT'), box)) else 0
            if good == 2: break
        else: print(f'film: {name} is at {g}, not {box}')
        s.up(); time.sleep(.4)

    def _ids(s): return subprocess.run(['xdotool', 'search', '--onlyvisible', '--name', '.'], env=s.d.env, capture_output=True, text=True).stdout.split()
    def up(s): subprocess.run(['xdotool', 'windowactivate', s.id], env=s.d.env)
    def stop(s): s.p.terminate(); s.p.wait(5)

    # ----- where its controls are: form.txt has UX_tree$ and UX_values$ of each form -----
    def lines(s, form=None):
        try: t = open(s.note, encoding='latin-1').read()
        except OSError: return []
        out, f = [], 0
        for l in t.split('\n'):
            if l.startswith('FORM '): f = int(l[5:])
            elif form in (None, f): out.append((f, l))
        return out

    def value(s, name): return next((l.split('=', 1)[1] for _, l in s.lines() if l.startswith(name + '=')), None)

    size = (960, 480)   # its screen
    place = {1: (640, 0)}  # where its forms are in it

    def box_of(s, what, form=None, nth=0):
        """what = a part of tag#id.class[name=] in UX_tree$."""
        part = re.compile(re.escape(what) + r'(?![\w-])' if what != 'button' else r'^button$')  # ('button' = one without a name)
        for _ in range(40):
            hit = [(f, l.split('\t')) for f, l in s.lines(form) if l.count('\t') == 7 and part.search(l.split('\t')[2]) and l.split('\t')[7] != '0' and float(l.split('\t')[5]) > 0]
            if len(hit) > nth: f, p = hit[nth]; return f, *(float(v) for v in p[3:7])
            time.sleep(.1)
        raise SystemExit(f'film: no {what} in {s.title}\n' + '\n'.join(l for _, l in s.lines(form))[:6000])

    def raw(s, x, y): return round(s.box[0] + x * s.box[2] / s.size[0]), round(s.box[1] + y * s.box[3] / s.size[1])

    def at(s, what, fx=.5, fy=.5, form=None, nth=0):
        """The place of a control on the screen: by its name ('SIZE'), or by a part of tag#id.class[name]."""
        f, x, y, w, h = s.box_of(f'[name={what}]' if what.isupper() and what[0] != '#' else what, form, nth); ox, oy = s.place.get(f, (0, 0)); return s.raw(ox + x + w * fx, oy + y + h * fy)

    def slide(s, name, a, b, secs=1.3, **kw):
        """A slider's knob from the share a of its way to b."""
        f = lambda t: s.at(name, .04 + .92 * t, **kw); s.d.stroke([f(a), f(b)], secs)


def win(k, y=None, w=960, h=480): k = int(k * 4 / 3) / 2; return (round((W - w * k) / 2), round(y * 2 / 3) if y is not None else round((H - h * k) / 2) + 20, round(w * k), round(h * k))  # (k, y: as on a screen of 3840 x 2160)


def _k(k, rows, kind, w, h):
    """The size of the letters: the wanted one (1-6 as on a screen of 3840 x 2160), smaller when the rows are long or many."""
    num = 0 if kind in ('term', 'text') else 5; k = {6: 4, 5: 4, 4: 3, 3: 3}[k]
    while k > 2 and ((max(map(len, rows)) + num + 1) * 8 * k > w or 30 * k + 12 * k * len(rows) > h): k -= 1
    return k


def top(name, rows, kind='bas', new=(), first=1, k=4, x=320, w=1920, y=26, h=None, app=''):
    k = {6: 4, 5: 4, 4: 3, 3: 3}[k]; num = 0 if kind in ('term', 'text') else 5
    while k > 2 and (max(map(len, rows)) + num + 1) * 8 * k > W - 60: k -= 1
    need = (max(map(len, rows)) + num + 1) * 8 * k
    if need > w: w = min(W - 60, need + 8 * k); x = (W - w) // 2
    return (x, y, w, h or 28 * k + 12 * k * len(rows), name, rows), dict(kind=kind, new=new, first=first, k=k, app=app)
def full(name, rows, kind='bas', new=(), first=1, k=4, app=''): k = _k(k, rows, kind, W - 120, 1180); h = 30 * k + 12 * k * len(rows); return (60, max(26, (H - h) // 2 - 80), W - 120, h, name, rows), dict(kind=kind, new=new, first=first, k=k, app=app)


def part(text, a, b):
    """The rows of text from the one with a in it to the one with b, and the number of the first."""
    r = text.rstrip('\n').split('\n'); i = next(n for n, l in enumerate(r) if a in l); j = next(n for n in range(i, len(r)) if b in r[n]); return r[i:j + 1], i + 1


def node(d, q, name):
    """A page in the sandbox's tree, rolled into view and clicked."""
    rows = ['all-controls']
    for l in lib('SAMPLES/CONTROLS/index.txt').split('\n'):
        if ':' in l and l[0] != '#': g, ns = l.split(':', 1); rows += ['+' + g, *ns.split()]
    i = rows.index(name); x, y, w, h = map(float, next(l.split('\t')[3:7] for _, l in q.lines(1) if l.count('\t') == 7 and '#LEFT' in l)); d.move(q.raw(x + w * .5, y + h * .5))
    for _ in range(40):
        a = q.at('.ux-node-row', .4, form=1, nth=i); lo, hi = q.raw(0, y + 30)[1], q.raw(0, y + h - 30)[1]
        if lo < a[1] < hi: break
        d.wheel(a[1] < lo, 1, .1); time.sleep(.2)
    d.click(a); time.sleep(.6)


def tab(d, q, name): d.click(q.at('.ux-tab', form=1, nth=['VALUES', 'EVENTS', 'HTML', 'INSPECT'].index(name))); time.sleep(.5)
def page(q): return lib('SAMPLES/CONTROLS/slider.html')


def paste(d, q, text):
    """The page in the HTML box as it is after a change: pasted as a whole, which looks as if the two words had been typed."""
    d.click(q.at('HTML', .5, .5, form=1)); subprocess.run(['xclip', '-selection', 'clipboard'], input=text.encode(), env=d.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); time.sleep(.3); d.key('ctrl+a'); d.key('ctrl+v'); time.sleep(.5); d.key('ctrl+Home')


# ----- the sandbox: 1266 x 689 at twice the size -----
SANDBOX = (14, 48, 2532, 1378)


def sandbox(q):
    """Where its forms are: 1 is its own, the next one the page in the middle, the last one the inspector."""
    s = lambda: next((l.split('\t') for _, l in q.lines(1) if l.count('\t') == 7 and '#STAGE' in l), None)
    for _ in range(100):
        if s(): break
        time.sleep(.1)
    else: raise SystemExit('film: the sandbox says nothing')
    time.sleep(1); fs = sorted({f for f, _ in q.lines()})
    w = next(l.split('\t') for _, l in q.lines(1) if l.count('\t') == 7); q.size = (float(w[5]), float(w[6])); p = s(); q.place = {1: (0, 0)}; q.stage = (float(p[3]) + 1, float(p[4]))
    def on(what, fx=.5, fy=.5, nth=0):  # (a control of the page in the middle: each page that is opened is a new form)
        ls = q.lines(); insp = {f for f, l in ls if l.startswith('PNAME=')}; f = max(f for f, _ in ls if f > 1 and f not in insp); q.place[f] = q.stage; return q.at(what, fx, fy, form=f, nth=nth)
    q.on = on


def choose(d, q, name):
    """A row of the open THEME list (it is not in UX_tree$: a row is 21 high at scale 1, under the field)."""
    i = sorted(f[:-4] for f in os.listdir(UX + '/THEMES')).index(name); x, y = q.at('THEME', .4, 1, form=1)
    d.click((x, y + round((21 * i + 13) * 2 * q.box[3] / q.size[1]))); time.sleep(.6)


def picture(d, q):
    """VIEWER's list: the two folders of SAMPLES, then its one picture (checker.png), which is clicked."""
    d.click(q.at('.ux-br-item', .4, nth=len({x for _, x in q.lines() if '.ux-br-item' in x}) - 1)); time.sleep(.8)


def checked(k):
    """ux-check on a page with two things UX does not draw: what it really says."""
    open(k.home + '/fancy.html', 'w').write('<form id="FANCY">\n  <style>\n    .row { display: grid; }\n    h1 { box-shadow: 2px 2px 4px black; }\n  </style>\n  <h1>PLANET MAKER</h1>\n  <div class="row">SIZE</div>\n</form>\n')
    t = subprocess.run([UX + '/TOOLS/ux-check', 'fancy.html'], cwd=k.home, env={**k.d.env, 'DISPLAY': ''}, capture_output=True, text=True).stdout.rstrip(); rows = ['$ ux-check planet.html', subprocess.run([UX + '/TOOLS/ux-check', 'planet.html'], cwd=k.home, env={**k.d.env, 'DISPLAY': ''}, capture_output=True, text=True).stdout.rstrip(), '', '$ ux-check fancy.html']
    for l in t.split('\n'):
        import textwrap; rows += textwrap.wrap(l, 92, subsequent_indent='    ')
    return rows


def browser(s, rows, box, url=None):
    """A page in Chrome, without its bars: rows of planet.html with the two lines of the browser kit, or a page of the samples."""
    if url is None:
        url = s.home + '/browser.html'; open(url, 'w').write(f'<!DOCTYPE html>\n<link rel="stylesheet" href="file://{UX}/BROWSER-KIT/ux.css">\n<script src="file://{UX}/BROWSER-KIT/ux.js" defer></script>\n' + '\n'.join(rows))
    s.show(frames=[(box, 'A BROWSER - ' + os.path.basename(url).replace('browser.html', 'planet.html'))]); x, y, w, h = box
    s.chrome = subprocess.Popen(['google-chrome', f'--app=file://{url}', f'--user-data-dir={s.d.home}/chrome', '--no-first-run', '--no-default-browser-check', '--disable-gpu', '--force-device-scale-factor=2', '--allow-file-access-from-files', f'--window-position={x},{y}', f'--window-size={w // 2},{h // 2}', '--disable-sync', '--password-store=basic'], env=s.d.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(100):
        time.sleep(.2); ids = subprocess.run(['xdotool', 'search', '--onlyvisible', '--class', 'chrome'], env=s.d.env, capture_output=True, text=True).stdout.split()
        if ids: break
    else: raise SystemExit('film: no browser')
    time.sleep(2); s.cid = ids[-1]; subprocess.run(['xdotool', 'windowsize', s.cid, str(w), str(h), 'windowmove', s.cid, str(x), str(y), 'windowactivate', s.cid], env=s.d.env); time.sleep(1.5)


def unbrowse(s): s.chrome.terminate(); s.chrome.wait(10); time.sleep(.3)


Desk.browser, Desk.unbrowse = browser, unbrowse


def inspect(d, q):
    """Where the inspector's own form is (it lies in #INSPECTBOX of the sandbox)."""
    box = next(l.split('\t') for _, l in q.lines(1) if l.count('\t') == 7 and '#INSPECTBOX' in l); f = next(f for f, l in q.lines() if l.startswith('PNAME=')); q.place[f] = (float(box[3]), float(box[4]))
    return lambda what, fx=.5, fy=.5: q.at(what, fx, fy, form=f)
