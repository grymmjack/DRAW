#!/usr/bin/env python3
"""film.py EPISODE.py [OUT_DIR] - films one tutorial episode and saves it as an .mp4. [Linux]

Everything happens on a hidden screen of its own (Xvfb, 2560 x 1440: the toolbox
and the bins stand four wide, and YouTube has that size) in a DRAW that starts for the
first time: a throwaway profile, so all settings are DRAW's defaults and nothing of anybody's is in
the picture. The episode drives the mouse and the keyboard; DRAW records itself (VIEW >
WALKTHROUGH), the bubbles are written into the recording, and DRAW makes the video from it
(--export-walkthrough). The .walk is kept beside the .mp4, so an episode can be opened and
changed in DRAW's own player too.

An episode is a Python file with TITLE (= the file's name) and a function  film(d).  See class Film
for what d can do and episodes/ for examples. LEARN = [...] and NEXT = [...] with ART and COLORS (a
sprite, its letters) give it a first screen WHAT YOU WILL LEARN and a last one WHAT'S NEXT (cards.py),
shown in DRAW's own full screen view.

Needs: Xvfb, openbox, xdotool, ffmpeg, scrot, xclip, python-xlib and pillow (or uv, which gets the two).
  DRAW_BIN=./DRAW.run   which DRAW (in the repo's folder, where its ASSETS are)
  FILM_KEEP=1           keep the profile and print where it is
  FILM_REHEARSE=1       play it without a video: a sheet with the screen at the end of each bubble, its words
                        below (OUT_DIR/TITLE.png)
"""
import importlib.util, math, os, random, re, runpy, shutil, signal, struct, subprocess, sys, tempfile, time

from cards import card

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W, H = 2560, 1440
OPTIONS = {  # what differs from a first start: only what is about filming, not about DRAW
    'WALK_COUNTDOWN': 0, 'WALK_FPS': 30, 'WALK_HOLD_FILES': 'FALSE',  # (OPEN and SAVE are shown: the profile is empty)
}
PRESS = float(os.environ.get('FILM_PRESS', .09))  # how long a click is held: longer on a slow machine, whose DRAW misses a short one
REHEARSE = bool(os.environ.get('FILM_REHEARSE'))
KEYS = {'[': 'bracketleft', ']': 'bracketright', '\\': 'backslash', '`': 'grave', ' ': 'space', '=': 'equal', '-': 'minus',
        ',': 'comma', ';': 'semicolon', '.': 'period', '/': 'slash', "'": 'apostrophe', 'enter': 'Return', 'esc': 'Escape'}


TRACK = 44  # a slider's in Tool Options: SELBAR_TRACK_W
HISTORY = 14  # DP_HISTORY


RETOUCH = next(l for l in open(os.path.join(ROOT, 'TOOLS/RETOUCH.BI')) if 'RTCH_BAR_KEYS' in l).split('"')[1].split()

class Film:
    """What an episode can do. Places are (x, y) on the screen; get them from px(), tool(), chip() ..."""

    def __init__(self, home, env):
        from Xlib import display
        self.home, self.env, self.dump = home, env, os.path.join(home, 'dump.txt')
        self.x = display.Display(env['DISPLAY'])
        self.at = (W // 2, H // 2)
        self.marks = []    # wall times of the presses, to find the recording's clock
        self.bubbles = []  # wall time, words, what it points at, where it stands, wall time it ends
        self.cuts = []     # wall time from, to: not in the video
        self.fasts = []    # wall time from, to, speed
        self.zooms = []    # wall time from, to, how near, the middle
        self.rnd = random.Random(4)
        self.grab = None

    # ----- what DRAW says about itself -----
    def state(self, key):
        """The fields of the first line KEY ... in DRAW's own dump."""
        for _ in range(200):
            try:
                for l in open(self.dump, encoding='latin-1'):
                    if l.startswith(key + ' '): return l.split()[1:]
            except OSError: pass
            time.sleep(.05)
        raise SystemExit('film: DRAW says nothing about ' + key)

    @property
    def k(self):
        """How many px of the screen one of DRAW's is."""
        return round(W / int(self.state('SCR')[0]))

    def px(self, x, y):
        """Where the canvas pixel x, y is (its middle)."""
        z = int(self.state('VIEW')[0]) / 100; ox, oy = map(int, self.state('CVORG')[:2])
        k = self.k; tall = int(self.state('CANVR')[3]) * int(self.state('CANVAS')[0]) / int(self.state('CANVAS')[1]) / max(1, int(self.state('CANVR')[2]))  # (a true pixel shape: an ANSI page is 4 : 3)
        if abs(tall - 1) < .03: tall = 1
        return (round((ox + (x + .5) * z) * k), round((oy + (y + .5) * z * tall) * k))

    def tool(self, name, panel='toolbox'):
        """The middle of a button, by its name in the dump (brush, dot, eraser, cmd:958 ...)."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p and p[0] == 'BTN' and p[1] == panel and p[5] == name: return self._mid(p[6:10])
        raise SystemExit(f'film: no button {name} in {panel}')

    def _mid(self, box, fx=.5, fy=.5):
        x, y, w, h = map(int, box); return (round((x + w * fx) * self.k), round((y + h * fy) * self.k))

    def bar(self, n, at=None):
        """Control n of Tool Options (the numbers: SBC_ in GUI/SEL-BAR.BI): its middle, or at = 0 .. 1 of a slider's track.
        The retouch tools: the two letters of RTCH_BAR_KEYS (TOOLS/RETOUCH.BI)."""
        if isinstance(n, str): n = 320 + RETOUCH.index(n)
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['SELBARC', str(n)]: x, y, w, tx = map(int, p[2:6]); break
        else: raise SystemExit(f'film: no control {n} in Tool Options')
        return self._surf(10, x + w / 2 if at is None else tx + at * (TRACK - 1), y + 7)

    def _surf(self, panel, x, y):
        """A place in a panel's own units (panel = its DP_ number in GUI/DOCK.BI): each has a scale of its own."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['PSURF', str(panel)]: s, ox, oy = float(p[3]) / self.k, int(p[4]), int(p[5]); x, y = ox + (x - ox) * s, oy + (y - oy) * s
        return round(x * self.k), round(y * self.k)

    def act(self, name, part='name'):
        """The ACTIONS panel: a row by its name (part: on, dlg = the boxes before it, fold, name), or one of its buttons ('btn:STOP' REC PLAY 'NEW SET' 'NEW ACTION' DELETE RENAME)."""
        a = list(map(int, self.state('ACTP')[:14]))
        if name[:4] == 'btn:':
            n = 'STOP REC PLAY NEW SET NEW ACTION DELETE RENAME'.replace('NEW ', 'NEW-').split().index(name[4:].replace(' ', '-')) + 1
            r = next(list(map(int, p[2:5])) for p in map(str.split, open(self.dump, encoding='latin-1')) if p[:2] == ['ACTPB', str(n)]); return self._surf(15, r[0] + r[2] / 2, r[1] + a[5] / 2 + 1)
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 8)
            if p[0] == 'ACTPR' and p[8].upper().startswith(name.upper()):
                return self._surf(15, a[1] + {'on': 9, 'dlg': 21, 'fold': 33 + int(p[3]) * 10}.get(part, 60 + int(p[3]) * 10), a[12] + 1 + (int(p[1]) - 1 - a[8]) * a[5] + a[5] / 2)
        raise SystemExit(f'film: no {name} in ACTIONS')

    def insp(self, name, fx=.3):
        """The INSPECTOR: a tab ('tab:HISTORY'), a button ('btn:SAVE .BAS'), or a row in sight by a piece of it (the last such row)."""
        L = [l.rstrip('\n') for l in open(self.dump, encoding='latin-1')]; c = list(map(int, self.state('CODEV')[:15]))
        if name[:4] == 'tab:':
            b = next(l for l in L if l.startswith('INSPT ') and f'|{name[4:]}|' in l).split('|')[0].split(); x, y, w, h = map(int, b[2:6]); return self._surf(21, x + w / 2, y + h / 2)
        if name == 'fold': x, y, w, h = map(int, self.state('INSPD')[:4]); return self._surf(21, x + w / 2, y + h / 2)  # (the line that folds the facts at its left)
        if name[:4] == 'btn:':
            n = next(l for l in L if l.startswith('INSPB ') and '|' + name[4:] in l).split()[1]; b = next(l.split() for l in L if l.startswith(f'CODEVB {n} ')); return self._surf(21, int(b[2]) + int(b[4]) / 2, int(b[3]) + 5)
        r = [int(l.split()[1]) for l in L if l.startswith('CODEVR ') and name in l]; r = [i for i in r if c[8] < i <= c[8] + c[6]]
        if not r: raise SystemExit(f'film: no {name} in the INSPECTOR')
        return self._surf(21, c[1] + c[3] * fx, c[11] + (r[-1] - 1 - c[8]) * c[5] + c[5] / 2)

    def bin(self, n):
        """Bin n (1 ...) of the Drawer."""
        f = list(map(int, self.state('DRAWERL')[:12])); cols = f[0]; x, y, w, h, gx, gy = f[6:12]; n -= 1
        u = next((float(p[3]) / self.k for p in map(str.split, open(self.dump, encoding='latin-1')) if p[:2] == ['PSURF', '3']), 1)  # (a bin's size is in the panel's own units)
        return round((x + (n % cols * (w + gx) + w / 2) * u) * self.k), round((y + (n // cols * (h + gy) + h / 2) * u) * self.k)

    def bin_menu(self, row):
        """A row of the Drawer's open right-click menu, or a set in the column beside it (the start of its name)."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 3)
            if p[0] == 'DRAWERMI' and p[3].upper().startswith(row): return round(int(p[1]) * self.k), round(int(p[2]) * self.k)
        raise SystemExit(f'film: no {row} in the Drawer menu')

    def adjust(self, handle):
        """A handle of FILL ADJUST's box: 1 the middle, 2 / 3 its sides, 4 the far corner, 5 the round one."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['FILLADJH', str(handle)]: return round(float(p[2]) * self.k), round(float(p[3]) * self.k)
        raise SystemExit('film: no box to adjust the fill')

    def clear_chip(self):
        """The transparent color in the status bar."""
        x, y = map(int, self.state('STCHIP')[:2]); return (round((x + 4) * self.k), round((y + 4) * self.k))

    def swatch(self, back=False):
        """The foreground (or background) color in the status bar."""
        x, y = map(int, self.state('SBSW')[:2]); return (round((x + 5 + 12 * back) * self.k), round((y + 5) * self.k))

    def palette_name(self):
        return self._mid(tuple(map(int, self.state('PALNAME')[:4])), fx=.3)

    def type(self, text, gap=90):
        self.tell('quiet'); subprocess.run(['xdotool', 'type', '--delay', str(gap), '--', text], env=self.env, check=True); time.sleep(.3); self.tell('loud')

    def tell(self, line):  # (a film with GRAB: a line for the grabber)
        if self.grab: self.grab.stdin.write(line + '\n'); self.grab.stdin.flush()

    def run(self, command):
        """The command palette: ?, its name, Enter."""
        self.key('question'); time.sleep(.8); self.type(command); time.sleep(.6); self.key('Return'); time.sleep(.6)

    def layer(self, name, part='name', at=1):
        """A place in the Layers panel: the row of the layer with this name ('' = the current one), part = 'eye', 'lock', 'thumb',
        'name' or 'opacity' (at = 0 its foot .. 1 its top); of a group 'fold' and 'geye'. d.folded = the rows a folded group above it hides."""
        z, names, now = {}, {}, None
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 3)
            if p[0] == 'LAYER': z[p[1]] = int(p[2])
            elif p[0] == 'LAYERN': names[p[1]] = p[3].strip().upper(); now = p[1] if p[2] == '-1' else now
        slot = next((s for s, n in names.items() if n == name.upper()), None) if name else now
        if slot is None: raise SystemExit(f'film: no layer {name} in {list(names.values())}')
        row = sum(v > z[slot] for v in z.values()) - getattr(self, 'folded', 0); g = list(map(int, self.state('LPGEO')))
        x = {'eye': 7, 'lock': 17, 'thumb': 32, 'name': 60, 'opacity': 138, 'fold': 5, 'geye': 18}[part]
        y = g[0] + row * g[1] + (g[1] / 2 if part != 'opacity' else 3 + 13 * (1 - at))
        return self._surf(4, self._panel('layers')[0] + x, self._panel('layers')[1] + y)

    def _panel(self, name):
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['P', name]: return list(map(int, p[4:8]))
        raise SystemExit(f'film: no panel {name}')

    def title(self, panel, fx=.4):
        """A panel's title bar (or its upper edge), docked or floating: a drag moves it, a right-click has its menu."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['P', panel]:
                b = list(map(int, p[14:18]))
                if b[2]: return self._mid(b, fx)
        raise SystemExit(f'film: no panel {panel} is open')

    def dock_tab(self, panel):
        """The tab of a panel that shares its place with others; a + behind the name = the free part of that line."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['P', panel.rstrip('+')]:
                b = list(map(int, p[14:20])); return ((b[0] + b[2] - 30 if panel[-1] == '+' else b[4] + b[5] / 2) * self.k, (b[1] + b[3] / 2) * self.k)

    def workflow(self, name):
        """One of the workspace buttons over the toolbox, by the name on it."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:1] == ['WF']: ox, oy = int(p[3]), int(p[4])
            if p[:1] == ['WFB'] and ' '.join(p[8:]).startswith(name): return ((ox + int(p[2]) + int(p[4]) / 2) * self.k, (oy + int(p[3]) + int(p[5]) / 2) * self.k)
        raise SystemExit(f'film: no workspace button {name}')

    def bars(self, name, fx=.5, fy=.5, row=0):
        """CUSTOMIZE TOOLBARS: a control by its name in the dump (tab1-tab5 search add remove div showdiv colsup reset done), 'av0' / 'ls0' + row = a row in view."""
        at = None
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['TBC', name]: at = self._mid(tuple(map(int, p[2:6])), fx, fy + row)
        if at: return at
        raise SystemExit(f'film: no {name} in CUSTOMIZE TOOLBARS')

    def panel_menu(self, item):
        """A row of a panel's open right-click menu by its number (GUI/DOCK-MENU: 1 left edge, 2 right edge, 5 to its title, 6 float, 20 AUTO, 22 2x, 23 3x, 24 4x ...)."""
        for l in open(self.dump, encoding='latin-1'):
            r = l.split()
            if r[:1] == ['DMENUR'] and r[2] == str(item): return ((int(r[6]) + 30) * self.k, (int(r[3]) + 6) * self.k)
        raise SystemExit(f'film: no row {item} in the menu')

    def preview(self, fx=.5, fy=.5):
        """A place in the Preview's window (0 .. 1 of it); a name instead = a row of its open right-click menu: 'FIT' 'SMOOTH' 'FOLLOW' 'BOX', a zoom like 400, 'BLACK' ..."""
        if isinstance(fx, str) or fx > 1:
            want = {'FIT': 1, 'SMOOTH': 2, 'FOLLOW': 3, 'BOX': 4}.get(fx, fx)
            return self._mid(self._line('.modal', f'ROW {want}')[1:5], .3)
        return self._mid(tuple(map(int, self.state('PVW')[1:5])), fx, fy)

    def crec(self, name, fx=.5):
        """CANVAS RECORDING's window: FIRST PLAY LAST FPS 1X .. 8X, SEEK (fx along it), IN OUT (its markers; fx = a frame: where it belongs), LOOP TIMES FOREVER, APNG GIF PNGS VIDEO START CLOSE, PIC."""
        v = self._line('.crecv', 'CRECV'); v = [int(float(q)) for q in v]; x0, y0, _, bw, b2, by, b2y = v[:7]; tr = v[-8:]; low = ('APNG', 'GIF', 'PNGS', 'VIDEO', 'START', 'CLOSE')
        if name in low: x, y = 8 + (b2 + 4) * low.index(name) + b2 / 2, b2y + 10
        elif name in ('FIRST', 'PLAY', 'LAST', 'FPS'): x, y = 8 + (bw + 4) * ('FIRST', 'PLAY', 'LAST', 'FPS').index(name) + bw * (.3 if name == 'FPS' else .5), by + 10
        elif name in ('1X', '2X', '4X', '8X'): x, y = 8 + (bw + 4) * 4 + bw * (('1X', '2X', '4X', '8X').index(name) + .5) / 4, by + 10
        elif name == 'SEEK': x, y = tr[6] + (tr[7] - tr[6]) * fx, tr[0] + 17
        elif name in ('IN', 'OUT'): x, y = (tr[1] + 2 if name == 'IN' else tr[2] - 2), tr[0] + 3
        elif name == 'FRAME': x, y = tr[6] + (tr[7] - tr[6]) * (fx - 1) / max(1, int(self.state('CREC')[2]) - 1), tr[0] + 3
        elif name in ('LOOP', 'TIMES', 'FOREVER'): x, y = {'LOOP': 14, 'TIMES': v[22] + v[23] / 2, 'FOREVER': v[24] + v[25] / 2}[name], v[15] + 8
        else: x, y = b2 * 3, v[8] + v[10] * fx
        return round((x0 + x) * self.k), round((y0 + y) * self.k)

    def newest(self):
        """The first file in OPEN's list (a throwaway profile has only the ones that were just made)."""
        return self.file(next(l.rstrip('\n').split(' ', 6)[6].strip() for l in open(self.dump + '.flw', encoding='latin-1') if l.startswith('FLWI ') and '.walk' in l))

    def tline(self, row, sec):
        """The time line of the walkthrough player: row TIME KEYS MOUSE BUBBLES PAUSES CUTS ZOOM at a second of what plays."""
        w = self._line('.artw', 'ARTWX'); n = float(' '.join(w).split('|')[0].split()[2]); b = [int(v) for v in self._line('.artw', 'ARTWC LANES')[1:5]]
        return round((b[0] + 46 + sec * 1000 * (b[2] - 50) / n) * self.k), round((b[1] + 'TIME KEYS MOUSE BUBBLES PAUSES CUTS ZOOM'.split().index(row) * 11 + 6) * self.k)

    def witem(self, kind, nth=1):
        """What is on it: kind bubble pause cut fast zoom -> its second, how long it shows, and three places on the screen: what it points at (a zoom: its middle), its corner, the middle of it in the time line."""
        q = ' '.join(self._line('.artw', 'ARTWX')).split('|', 3)[3].split('~'); gx, gy, gs = map(int, q[0].split()[2:5]); b = [int(v) for v in self._line('.artw', 'ARTWC SHOWN')[1:5]]
        i = [v.split(' ', 9) for v in q[1:] if v.split()[0] == str('bubble pause cut fast zoom'.split().index(kind) + 1)][nth - 1]; v = list(map(int, i[1:9]))
        at = lambda x, y: (round((b[0] + (gx + x * gs / 1000) / self.k) * self.k), round((b[1] + (gy + y * gs / 1000) / self.k) * self.k))
        return v[2] / 1000, v[3] / 1000, at(v[4], v[5]), at(v[6], v[7]), self.tline('BUBBLES PAUSES CUTS CUTS ZOOM'.split()['bubble pause cut fast zoom'.split().index(kind)], (v[2] + v[3] / 2) / 1000)

    def walk(self, name):
        """While DRAW records a walkthrough (a film with GRAB): REC, BUBBLE, PAUSE, STOP in the status bar."""
        w = self.state('WALK'); a, b = {'REC': (int(w[14]) - 40, int(w[14]) - 8), 'BUBBLE': (w[14], w[15]), 'PAUSE': (w[6], w[7]), 'STOP': (w[8], w[9])}[name]
        return round((int(a) + int(b)) / 2 * self.k), int(w[10]) * self.k

    def badge(self):
        """REC in the status bar."""
        c = self.state('CREC'); return round((int(c[6]) + int(c[7])) / 2 * self.k), round((int(c[8]) + int(c[9])) / 2 * self.k)

    def redbox(self):
        """The middle of the red box in the Preview: the part that the canvas shows."""
        a = list(map(int, self.state('PVVB')[1:5])); return round((a[0] + a[2]) / 2 * self.k), round((a[1] + a[3]) / 2 * self.k)

    def layer_bar(self, part, at=.5):
        """The bar over the rows of the Layers panel: 'blend', 'eye', 'lock', 'opacity' (at = 0 .. 1)."""
        w, y, h, bx, bw, ex, lx, sx, sw = map(int, self.state('LPBAR')[:9])
        return self._surf(4, {'blend': bx + bw / 2, 'eye': ex + 5, 'lock': lx + 5, 'opacity': sx + sw * at}[part], y + h / 2)

    def rename(self, name, new):
        """A layer's name, double-clicked in the Layers panel."""
        for _ in range(3):
            self.double_click(self.layer(name)); time.sleep(.8); self.key('ctrl+a'); self.type(new); self.key('Return'); time.sleep(.7)
            if any(l.split(' ', 3)[3].strip().upper() == new.upper() for l in open(self.dump, encoding='latin-1') if l.startswith('LAYERN ')): return
        raise SystemExit(f'film: the layer is not called {new}')

    def clipboard(self, img):
        """Another program's Copy: a pillow image."""
        p = os.path.join(self.home, 'clip.png'); img.save(p)
        subprocess.run(['xclip', '-selection', 'clipboard', '-t', 'image/png', '-i', p], env=self.env, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def layers(self, *named):
        """layers(('WALL', image), ('HERO', image)): a document of these layers, the first one the lowest (for with d.cut()).
        A tile of NEW IMAGE as the first one ('128', ('WALL', image) ...): a new document, one without a name."""
        new = isinstance(named[0], str)
        if new: self.new_image(named[0])
        for i, (name, img) in enumerate(named[new:]):
            if i == 0 and not new:
                if img: self.picture(img, name.lower())  # (None: it is open already)
            else:
                n = self._layers(); self.key('ctrl+a'); time.sleep(.2)  # (all selected: the picture goes to 0, 0 and not to the middle of the view)
                for _ in range(4):  # (now and then the clipboard is not ready)
                    self.clipboard(img); time.sleep(.5); self.key('ctrl+shift+v')
                    for _ in range(20):
                        time.sleep(.3)
                        if self._layers() > n: break
                    if self._layers() > n: time.sleep(.8); self.key('Return'); time.sleep(.3); self.key('ctrl+d'); time.sleep(.2); break  # (Enter: the paste box is done)
                else: raise SystemExit(f'film: {name} was not pasted')
            self.rename('', name)
        if new: self.click(self.layer('BACKGROUND')); self.key('ctrl+shift+Delete'); time.sleep(.5); self.click(self.layer(named[-1][0]))
        self.key('b')

    def _layers(self):
        return sum(l.startswith('LAYERN ') for l in open(self.dump, encoding='latin-1'))

    def step(self, name, last=False):
        """A row of the History panel (the first, or the last one, with this name; 'NEW' = its top row)."""
        g = list(map(int, self.state('HISTP'))); at = None
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 3)
            if p[0] == 'HISTPR' and name in p[3].upper() and (at is None or last): at = int(p[1])
        if at is None: raise SystemExit(f'film: no step {name} in the History')
        return self._surf(HISTORY, g[1] + g[3] * .4, g[10] + (at - g[8] + .5) * g[5])

    def history_button(self, n):
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['HISTPB', str(n)]: x, y, w = map(int, p[2:5]); return self._surf(HISTORY, x + w / 2, y + 5)
        raise SystemExit(f'film: no History button {n}')

    def menu(self, *names, point=False):
        """menu('view', 'PANELS', 'HISTORY'): opens it, goes over the rows (the start of their names), clicks the last (point = only goes there)."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p and p[0] == 'MROOT' and p[1] == names[0]: self.click((round((int(p[2]) + int(p[3]) / 2) * self.k), 6 * self.k)); break
        else: raise SystemExit(f'film: no menu {names[0]}')
        row = None
        for level, n in enumerate(names[1:]):
            time.sleep(.5); seen = None
            for _ in range(120):
                at = None
                for l in open(self.dump, encoding='latin-1'):
                    p = l.rstrip('\n').split(' ', 13)
                    if p[0] == 'MROW' and p[1] == str(level) and p[13].upper().startswith(n): label = p[13]; at = (round((int(p[4]) + 30) * self.k), round((int(p[5]) + 5) * self.k)); break
                if not at and _ < 70:
                    if _ % 12 == 11 and row: self.move((row[0] + _, row[1]))
                    time.sleep(.1); continue  # (a flyout on a busy machine)
                if at and seen != at and _ and level == 0: seen = at; time.sleep(.2); continue  # (it scrolled: until the row stands still)
                if not at or 12 * self.k < at[1] < 1440 - (6 if level else 46) * self.k: break
                self.move((at[0], 720)); self.wheel(at[1] < 720, 1, .12); time.sleep(.12)  # (a menu longer than the screen)
            if not at: print(''.join(l for l in open(self.dump, encoding='latin-1') if l[:4] == 'MROW')); raise SystemExit(f'film: no {n} in the menu {names[0]}')
            if row: self.move((at[0], row[1]))  # (sideways into the second menu first: a slanted way over the rows closes it)
            elif names[0] == 'ai': self.move((at[0] - 24 * self.k, at[1]))  # (its name is narrow: straight down, or ANIM opens on the way)
            self.move(at)
            for t in range(24):  # (until this row is the lit one: a flyout passed on the way may still be the open one)
                if self._lit(level, n): break
                time.sleep(.1)
                if t in (9, 17): self.move((at[0] + 40, at[1])) if not row else (self.move(row), time.sleep(.5), self.move((at[0], row[1])), self.move(at))
            if level == len(names) - 2 and not point: self.click(at)
            row = at
        if point: return
        time.sleep(.4)
        if len(names) > 1:  # (a row with a box switches and the menu stays)
            for _ in range(10):  # (first some time: Esc after the menu has closed by itself would end what it began)
                if not any(l.startswith('MROW ') for l in open(self.dump, encoding='latin-1')) or self._window(): break  # (a window holds the menu's dump: Esc would close it)
                time.sleep(.5)
                if _ in (2, 4): self.move((row[0] + 3 - _, row[1]))  # (an idle DRAW does not write its dump again: the menu may be gone long since)
                if _ > 6 and '...' not in label: self.key("Escape")  # (ANIMATED GIF...: its window is on the way)

    def menu_row(self, n):
        """A row of the open menu by the start of its name, only to point at it."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 13)
            if p[0] == 'MROW' and p[13].upper().startswith(n): return round((int(p[4]) + 30) * self.k), round((int(p[5]) + 5) * self.k)
        raise SystemExit(f'film: no {n} in the open menu')

    def _lit(self, level, n):
        return any(p[0] == 'MROW' and p[1] == str(level) and p[11] != '0' and p[13].upper().startswith(n) for p in (l.rstrip('\n').split(' ', 13) for l in open(self.dump, encoding='latin-1')) if len(p) > 13)

    def box(self, name, level=0):
        """The box of a row in the open menu (a click there switches it, the menu stays)."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 13)
            if p[0] == 'MROW' and p[1] == str(level) and p[13].upper().startswith(name): return round((int(p[4]) + 8) * self.k), round((int(p[5]) + 5) * self.k)
        raise SystemExit(f'film: no {name} in the open menu')

    def wheel(self, up, times=1, gap=.16):
        for _ in range(times): self._button(4 if up else 5, True); self._button(4 if up else 5, False); time.sleep(gap)

    def picture(self, img, name='picture'):
        """Opens a picture made with pillow, as if it had been drawn before (for with d.cut())."""
        at = os.path.join(self.home, name); os.makedirs(at, exist_ok=True); img.save(os.path.join(at, name + '.png')); self.open(os.path.join(at, name + '.png')); self.fit()

    def fit(self):
        """All of the picture between the panels (a double-click on the Hand), the Brush in hand."""
        self.double_click(self.tool('hand')); time.sleep(.4); self.key('b')

    def organizer(self, n, row=.5):
        """Widget n of the Organizer (0 ...), row = how far down in it."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['ORGW', str(n)]: return self._mid(p[2:6], fy=row)
        raise SystemExit(f'film: no Organizer widget {n}')

    def check(self, **want):
        """What the picture must be drawn with (BRUSH_SIZE=1, TOOL='BRUSH', PIXEL_PERFECT=1 ...: the names in the
        dump's NEWSET line); the film stops when DRAW has something else, so no episode shows what it does not say."""
        for _ in range(40):
            now = dict(p.split('=', 1) for p in ' '.join(self.state('NEWSET')).split('|') if '=' in p)
            wrong = {k: now.get(k) for k, v in want.items() if now.get(k) != str(v)}
            if not wrong: return
            time.sleep(.05)
        raise SystemExit(f'film: wanted {want}, DRAW has {wrong}')

    def chip(self, n):
        """Color n of the palette strip (0 = the first one after the clear chip)."""
        x, y, w, h = map(int, self.state('PSTRIPG')[:4]); return self._mid((x + n * w, y, w, h))

    def new_image(self, tile):
        """File > New, a tile of COMMON double-clicked; what was drawn is not kept."""
        tiles = {'16': (30, 56), '32': (84, 60), '64': (148, 66), '128': (225, 72)}
        self.key('ctrl+n'); time.sleep(.9)
        self._dont_save()
        p = list(map(int, self._line('.newimg', 'NEWIMGW'))); tx, ty = tiles[tile]
        self.double_click((p[5] + tx * p[2], p[6] + ty * p[2])); time.sleep(1)

    def field(self, name, fx=.5):
        """A control of the NEW IMAGE window by its name there (WIDTH, TAB1, TILE2, PALETTE, OK ...)."""
        for l in open(self.dump + '.newimg', encoding='latin-1'):
            p = l.split()
            if p[:2] == ['NEWIMGC', name]: return self._mid(tuple(map(int, p[2:6])), fx=fx)
        raise SystemExit(f'film: no {name} in NEW IMAGE')

    def system(self, name):
        """A tile of its SYSTEMS (QB, USER) tab, by its name: the list is rolled until it is in view."""
        names = next(l for l in open(self.dump + '.newimg', encoding='latin-1') if l.startswith('NEWIMGT ')).rstrip().split('|')[1:]
        n = [x.upper() for x in names].index(name) + 1
        for _ in range(40):
            seen = {int(p[1][2:]): list(map(int, p[2:6])) for p in (l.split() for l in open(self.dump + '.newimg', encoding='latin-1')) if p and p[0] == 'NEWIMGC' and re.fullmatch(r'LT\d+', p[1])}
            if n in seen and seen[n][3] >= max(b[3] for b in seen.values()): return self._mid(tuple(seen[n]))
            self.move(self._mid(tuple(list(seen.values())[len(seen) // 2]))); self.wheel(n < min(seen), 1); time.sleep(.3)
        raise SystemExit(f'film: no tile {name}')

    def animation(self, what, n=0):
        """The Animation panel: 'fps-', 'fps+' (and frame w h gutter margin hold: 'hold+'), 'nav' n (|< < PLAY > >|), 'loop' n."""
        x, y, w, h, sc = map(int, self.state('ANIMP')[2:7]); l = list(map(int, self.state('ANIMPL')[:15])); pad, span = l[12], l[13] - 2 * l[12]
        if what in ('nav', 'loop'):
            of = 5 if what == 'nav' else 4; cw = (span - 2 * (of - 1)) // of; nx, ny = pad + n * (cw + 2) + cw / 2, l[0] if what == 'nav' else l[7]
        elif what[:-1] in ('before', 'after', 'opacity'): nx, ny = (l[9] if what[-1] == '-' else l[10]) + l[11] / 2, int(self.state('ANIMPL')[17 + ('before', 'after', 'opacity').index(what[:-1])])
        else: nx, ny = (l[9] if what[-1] == '-' else l[10]) + l[11] / 2, l[1 + ('w', 'h', 'gutter', 'margin', 'fps', 'hold').index(what[:-1])]
        return round((x + nx * sc / 100) * self.k), round((y + (ny + l[8] / 2) * sc / 100) * self.k)

    MROWS = dict(PATH=1, FRAMES=2, MOVE=3, TURN=4, SIZE=5, OPACITY=6, TINT=7, EVERY=8, EASE=9, MOVEBTN=10, MODE=2, IN=3, CEL=4, XY=5, FLIP=6, SOURCE=7, SOUND=8)

    def mrow(self, row, box=None, chip=None, of=3):
        """The Animation panel's rows for MOVE BRUSH and for a clip layer (MROWS): number box 1-3 (3 = the right one), or chip 0 ... of so many."""
        x, y, w, h, sc = map(int, self.state('ANIMP')[2:7]); l = list(map(int, self.state('ANIMPL')[:15])); m = list(map(int, self.state('ANIMPM'))); pad, span = l[12], l[13] - 2 * l[12]
        if row == 'SOUND': c = list(map(int, self.state('ANIMPC'))); nx = c[9 + 2 * chip] + c[10 + 2 * chip] / 2
        elif chip is not None: cw = (span - 2 * (of - 1)) // of; nx = pad + chip * (cw + 2) + cw / 2
        elif box: nx = m[-5 + box] + m[-1] / 2
        else: nx = pad + 12
        return round((x + nx * sc / 100) * self.k), round((y + (m[self.MROWS[row]] + l[8] / 2) * sc / 100) * self.k)

    def mput(self, row, box, v):
        """A number typed into one of these boxes."""
        self.double_click(self.mrow(row, box)); time.sleep(.5); self.key('ctrl+a'); self.type(str(v), 110); time.sleep(.2); self.key('Return'); time.sleep(.5)

    # ----- frames: the X-sheet and its lanes -----
    LANES = dict(X=1, Y=2, SCALEX=3, SCALEY=4, ROTATE=5, OPACITY=6, TINT=7, PIVOTX=8, PIVOTY=9, VOLUME=10, PAN=11, BLEND=12, BLUR=13, PIXELATE=14, INVERT=15, NOISE=16)
    XITEMS = dict(VALUE=31000, LINEAR=31001, EASE_IN=31002, EASE_OUT=31003, EASE_BOTH=31004, STEP=31005, DELETE=31010, ADDKEY=31011, NOMOD=31020, SINE=31021,
                  TRIANGLE=31022, SQUARE=31023, SAW=31024, NOISE=31025, REMOVE=31030, AMOUNT=31040, PERIOD=31041)

    def sheet(self, size, count, fps, *named, name='scene', cols=None):
        """sheet((48, 48), 8, 8, ('WALK', [image, None, ...]), ('SKY', image)): an animation of these layers, the first one the
        lowest (for before() or with d.cut()). One image = the same on every frame."""
        from PIL import Image, PngImagePlugin
        w, h = size; cols = cols or math.ceil(math.sqrt(count)); rows = -(-count // cols); out = []
        for n, pics in named:
            page = Image.new('RGBA', (w * cols, h * rows))
            for i in range(count):
                p = pics if not isinstance(pics, (list, tuple)) else pics[i] if i < len(pics) else None
                if p: page.paste(p, (i % cols * w, i // cols * h))
            out.append((n, page))
        path = os.path.join(self.home, 'sheet-' + name, name + '.png'); os.makedirs(os.path.dirname(path), exist_ok=True)
        info = PngImagePlugin.PngInfo(); info.add(b'drAn', struct.pack('<10h', 1, w, h, 0, 0, count, 1, fps, 0, 0)); out[0][1].save(path, pnginfo=info)
        self.open(path); time.sleep(.6); self.layers((out[0][0], None), *out[1:])

    def _lines(self, key):
        return [l.split() for l in open(self.dump, encoding='latin-1') if l.startswith(key + ' ')]

    def _slot(self, name):
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 3)
            if p[0] == 'LAYERN' and p[3].strip().upper() == name.upper(): return p[1]
        raise SystemExit(f'film: no layer {name}')

    def _xs(self): return list(map(int, self.state('ANIMXS')))

    def taller(self, rows):
        """The X-sheet's lower edge dragged down by so many layer rows (up with a minus)."""
        l = list(map(int, self.state('ANIMLB'))); x, y = (l[1] + l[3]) // 2 * self.k, (l[7] - 1) * self.k
        self.stroke([(x, y), (x, y + rows * self._xs()[16] * self.k)], .8); time.sleep(.5)

    def _xf(self, f, fx=.5):
        p = self.state('ANIMXSF')
        for i in range(0, len(p) - 2, 3):
            if int(p[i]) == f: return int(p[i + 1]) + int(p[i + 2]) * fx
        raise SystemExit(f'film: frame {f} is not in the X-sheet')

    def xcell(self, name, f, fx=.5):
        """The cell of a layer and a frame in the X-sheet; name = '#' the frame numbers, 'HOLD', 'TAGS', 'NOTES', 'SOUND'."""
        a = self._xs(); rh, lh = a[7], a[16]
        if name == '#': y = a[3] + 1 + rh / 2
        elif name == 'HOLD': y = a[3] + 1 + rh + a[14] * lh + rh / 2
        elif name in ('TAGS', 'NOTES', 'SOUND'): y = int(self.state({'TAGS': 'ANIMXST', 'NOTES': 'ANIMXSN', 'SOUND': 'ANIMXSS'}[name])[0]) + rh / 2
        else: y = next((int(p[3]) for p in self._lines('ANIMXSR') if p[2] == self._slot(name)), -1) + lh / 2
        if y < 0: raise SystemExit(f'film: {name} is out of view in the X-sheet')
        return round(self._xf(f, fx) * self.k), round(y * self.k)

    def xname(self, name, part='name'):
        """A layer's row at the left of the X-sheet: 'name', 'eye', 'dot' (records), 'arrow' (its lanes)."""
        a = self._xs(); y = self.xcell(name, a[10])[1]
        if part == 'arrow': x = next(int(p[3]) for p in self._lines('ANIMXSLO') if p[1] == self._slot(name)) + 4
        else: x = {'eye': a[2] + 6, 'dot': a[2] + 27, 'name': a[2] + 60}[part]
        return round(x * self.k), y

    def xlane(self, name, lane, f, fx=.5):
        """A place in the row of a layer's lane: LANES, or its number."""
        a = self._xs(); L = str(self.LANES.get(lane, lane))
        for p in self._lines('ANIMXSLN'):
            if p[1] == self._slot(name) and p[2] == L: return round(self._xf(f, fx) * self.k), round((int(p[3]) + a[16] / 2) * self.k)
        raise SystemExit(f'film: {name} shows no lane {lane}')

    def xitem(self, v):
        """An item of the X-sheet's open menu: XITEMS, or its number."""
        v = str(self.XITEMS.get(v, v))
        for _ in range(20):
            for p in self._lines('ANIMXLM'):
                for i in range(4, len(p) - 1, 2):
                    if p[i] == v: return round((int(p[1]) + int(p[3]) * .4) * self.k), round((int(p[i + 1]) + 6) * self.k)
            time.sleep(.1)
        raise SystemExit(f'film: no item {v} in the menu: {self._lines("ANIMXLM")}')

    def lane(self, name, lane, f=1):
        """+ LANE > lane: its first key is on frame f."""
        a = self._xs(); y = next((int(p[2]) for p in self._lines('ANIMXSLA') if p[1] == self._slot(name)), None)
        if y is None: raise SystemExit(f'film: the lanes of {name} are closed')
        self.click((round(self._xf(f) * self.k), round((y + a[16] / 2) * self.k))); time.sleep(.5)
        self.click(self.xitem(31100 + self.LANES[lane] if lane in self.LANES else lane)); time.sleep(.6)

    def xkey(self, name, lane, f, v=None, menu=None):
        """A key on frame f of a lane (double-click), its value typed, an item of its menu (EASE_IN ...)."""
        at = self.xlane(name, lane, f); L = str(self.LANES.get(lane, lane)); have = lambda: any(p[1] == self._slot(name) and p[2] == L and any(q.split(':')[0] == str(f - 1) for q in p[7:]) for p in self._lines('ANIMXSLN'))
        if not have(): self.double_click(at); time.sleep(.6)
        said = lambda: any(p[1] == self._slot(name) and p[2] == L and any(q.split(':')[:2] == [str(f - 1), str(v)] for q in p[7:]) for p in self._lines('ANIMXSLN'))
        for _ in range(2 if v is not None else 0):  # (a busy machine can lose the double-click: once more, if the number is not there)
            if _ and said(): break
            self.double_click(at); time.sleep(.7); self.key('ctrl+a'); self.type(str(v), 120); time.sleep(.3); self.key('Return'); time.sleep(.6)
        if menu: self.right_click(at); time.sleep(.6); self.click(self.xitem(menu)); time.sleep(.6)

    def pane(self, x, y, k=0):
        """The pixel x, y of the frame in pane k of the lightbox."""
        p = list(map(int, self.state('ANIMLBP')))[2 + k * 5:7 + k * 5]; w, h = map(int, self.state('ANIM')[3:5])
        return round((p[1] + (x + .5) * p[3] / w) * self.k), round((p[2] + (y + .5) * p[4] / h) * self.k)

    def found(self):
        """The Pixel Art Analyzer's picked place: x1, y1, x2, y2."""
        for l in open(self.dump + '.artw', encoding='latin-1'):
            if l.startswith('ARTWX '): return list(map(int, l.split()[5:9]))
        raise SystemExit('film: the analyzer is not open')

    def text_bar(self, what='font'):
        """The FONT or the 'size' button of the Text bar."""
        t = list(map(int, self.state('TEXTBAR'))); return self._surf(9, t[6] + (t[7] / 2 if what == 'font' else t[7] + 30), t[9] + 6)

    def font(self, folder, name, gap=.35):
        """A font from the Text bar's list, by the keys: a letter to the folder, Right, a letter to the font (as the list calls it), Enter."""
        self.click(self.text_bar()); time.sleep(.9)
        for want, then in ((folder, 'Right'), (name, 'Return')) if folder else ((name, 'Return'),):
            for _ in range(90):
                self.key(want[0].lower(), gap=gap)
                if any(l.startswith('TBDDK ') and l.strip().split(' ', 6)[-1].upper() == want.upper() for l in open(self.dump, encoding='latin-1')): break
            else: raise SystemExit(f'film: no {want} in the font list')
            time.sleep(.8); self.key(then); time.sleep(.8)

    def glyph(self, n, a=65):
        """Character n of the Character Map (its 16 x 16 grid; CMAPV is the A, number a: 17 in PETSCII)."""
        n += 65 - a
        x, y, w, h = map(int, self.state('CMAPV')[:4]); return self._mid((x + (n % 16 - 1) * (w + 1), y + (n // 16 - 4) * (h + 1), w, h))

    def cell(self, c, r, half=None):
        """A cell of the TEXTMODE layer in hand (half: 0 its upper half, 1 its lower one)."""
        t = next((list(map(int, l.split()[1:])) for l in open(self.dump, encoding='latin-1') if l.startswith('TMHG ')), None)
        if not t: raise SystemExit('film: no TEXTMODE layer in hand')
        return self.px(t[5] + (c + .5) * t[3] - .5, t[6] + (r + (.5 if half is None else .25 + .5 * half)) * t[4] - .5)

    def txp(self, code, fx=.5, fy=.5, tab=None):
        """A control of the TEXTMODE panel by its code in the dump (KIND, TDF, FRAME, TAB:BLOCK ...), its tab clicked first if tab is given; wheeled into view."""
        if tab and self.state('TXP')[-1].strip('|') != tab: self.click(self.txp('TAB:' + tab)); time.sleep(.6)
        was = None
        for _ in range(60):
            v = list(map(int, self.state('TXP')[:11]))
            for l in open(self.dump, encoding='latin-1'):
                p = l.split('|')[0].split()
                if p and p[0] == 'TXPC' and p[10] == code:
                    if p[6] == '-1' and was != p[2:6]: was = p[2:6]; time.sleep(.25); break
                    if p[6] == '-1': return self._surf(18, int(p[2]) + int(p[4]) * fx, int(p[3]) + int(p[5]) * fy)
                    self.move(self._surf(18, v[1] + v[3] / 2, v[7] + v[8] / 2)); self.wheel(int(p[3]) < v[7]); time.sleep(.2); break
            else: raise SystemExit(f'film: no {code} in the TEXTMODE panel')
        raise SystemExit(f'film: {code} does not come into view')

    def roomy(self):
        """The TEXTMODE workspace without its Character Map and Preview: 80 x 25 cells fit at 50 % then. The Text tool stays."""
        self.key('ctrl+m'); time.sleep(.8); self.click((2130, 45)); time.sleep(.6); self.double_click(self.tool('hand')); time.sleep(.6); self.key('t'); time.sleep(.5)

    def ansi(self, page, name='PAGE', cols=80, rows=25):
        """Opens a page of 80 x 25 (cols x rows) cells made here (for before()), the Text tool in hand: page = {(col, row): (character 0-255, color + 16 * background)}."""
        body = b''.join(bytes(page.get((c, r), (32, 7))) for r in range(rows) for c in range(cols)); at = os.path.join(self.home, name); os.makedirs(at, exist_ok=True)
        sauce = b'SAUCE00' + b' ' * 75 + b'20260303' + struct.pack('<I', len(body)) + bytes([5, cols // 2]) + bytes(8) + bytes([0, 4]) + b'IBM VGA'.ljust(22, b'\0')
        open(os.path.join(at, name + '.bin'), 'wb').write(body + b'\x1a' + sauce); self.open(os.path.join(at, name + '.bin')); time.sleep(1)
        if any(l.startswith('WIN preview') for l in open(self.dump, encoding='latin-1')): self.roomy()
        else: self.fit(); self.key('t'); time.sleep(.5)

    def pick(self, at, row):
        """A dropdown whose list is DRAW's own (the TEXTMODE panel's KIND, BSET ...): opened at that place, its row 0 ... clicked."""
        try: os.remove(self.dump + '.modal')
        except OSError: pass
        self.click(at); time.sleep(1)
        for l in open(self.dump + '.modal', encoding='latin-1'):
            p = l.split()
            if p[:2] == ['ROW', str(row)]: self.click(self._mid(p[3:7] if len(p) > 6 and not p[2].isdigit() else p[2:6])); time.sleep(.6); return
        raise SystemExit(f'film: no row {row} in the list')

    def text_btn(self, name):
        """A button of the Text bar (TEXT_BTN_ in GUI/TEXT-BAR.BI)."""
        i = dict(B=3, I=4, U=5, S=6, MONO=11, LINE=12, CHAR=14, STYLE=15, UPDATE=16, SAVE=17, DELETE=18, OUTLINE=19, OCOLOR=20, OSIZE=21, SHADOW=22, SCOLOR=23, SX=24, SY=25, L=26, C=27, R=28, AA=29, SYNC=30, TDF=31)[name]
        for l in open(self.dump, encoding='latin-1'):
            q = l.split()
            if q and q[0] == 'TBBTN' and int(q[1]) == i: return self._surf(9, int(q[2]) + 6, int(q[3]) + 6)
        raise SystemExit(f'film: no {name} on the Text bar')

    def pen(self, ctl, at=None, of=0):
        """Control ctl of the PEN CONTROL panel (PENP_CTL_ in GUI/PEN-PANEL.BI: 24 the tabs, 10 SMOOTH POSITION, 11 its modes, 12 AMOUNT,
        25 the MOUSE modes, 32 / 33 TAPER ...): its left end (a box), at = 0 .. 1 of a slider, or part at (0 ...) of its of parts."""
        l = [x.split() for x in open(self.dump, encoding='latin-1') if x.startswith(('PENPL ', 'PENPC ', 'PENPT ', 'WIN pen '))]
        pw, ph = next((int(x[2]), int(x[3])) for x in l if x[0] == 'PENPL'); wx, wy, ww, wh = next(tuple(map(int, x[2:6])) for x in l if x[0] == 'WIN')
        c = next((list(map(int, x[2:7])) for x in l if x[0] == 'PENPC' and x[1] == str(ctl)), None); t = next(x for x in l if x[0] == 'PENPT')
        if not c: raise SystemExit(f'film: no control {ctl} in PEN CONTROL')
        x0, x1, y, tx0, tx1 = c; nx, ny = x0 + 3, y + 4
        if of: x0 += 0 if ctl in (24, 25) else int(t[-2]) - int(t[-1]); nx, ny = x0 + (x1 - x0 + 1) * (2 * at + 1) / (2 * of), y + 3
        elif at is not None: nx = tx0 + at * (tx1 - tx0)
        return round((wx + nx * ww / pw) * self.k), round((wy + ny * wh / ph) * self.k)

    def pen_preset(self, name):
        """A preset of PEN CONTROL: a right-click on the panel, its row."""
        names = sorted((f[:-4] for f in os.listdir(os.path.join(ROOT, 'ASSETS/PRESETS/PEN')) if f.endswith('.pen')), key=str.lower)
        x, y = self.pen(24, 0, 4); self.right_click((x, y + 60 * self.k)); time.sleep(.8)
        for l in open(self.dump, encoding='latin-1'):
            r = l.split()
            if r[:1] == ['DMENUR'] and r[2] == str(101 + names.index(name)): self.click(((int(r[6]) + 30) * self.k, (int(r[3]) + 5) * self.k)); return
        raise SystemExit(f'film: no preset {name}')

    def _window(self):
        """True while one of the windows of win() is open."""
        for ext in ('.fxw', '.artw', '.palimg', '.export', '.clw', '.cvw', '.kit', '.sauce', '.codefx', '.ai'):
            try: r = open(self.dump + ext, encoding='latin-1').readline().split()
            except OSError: continue
            if len(r) > 2 and r[2 if ext == '.artw' else 1] != '0': return True
        return False

    def win(self, name, fx=.5, fy=.5, of=None):
        """A control of an open window by its name in the window's dump (OK, TO, ROW0, DITHER ...): effect windows, EXPORT,
        LOAD FROM LOSPEC, CREATE FROM IMAGE, the color window, RESIZE IMAGE WITH CONTENT, BLEND LAST EFFECT."""
        for ext, key in (('.fxw', 'FXWB'), ('.artw', 'ARTWC'), ('.palimg', 'PFIB'), ('.export', 'EXPDB'), ('.clw', 'CLWB'), ('.cvw', 'CVWB'), ('.kit', 'KITB'), ('.sauce', 'SAUCEC'), ('.trace', 'CFXB'), ('.codefx', 'CFXB'), ('.expl', 'EXPLC'), ('.legal', 'SLC'), ('.ctl', 'CTLB'), ('.ai', 'AIWB')):
            if of and ext != of: continue  # (the color window over another one)
            try: rows = [l.split() for l in open(self.dump + ext, encoding='latin-1')]
            except OSError: continue
            if not rows or not rows[0] or rows[0][2 if ext == '.artw' else 1] == '0': continue
            for p in rows:
                if p[:2] == [key, name]: return self._mid(tuple(map(int, p[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in the open window')

    def keyrow(self, name, fx=.5, fy=.5):
        """CUSTOMIZE CONTROLS: the key of the row called so, in sight (fx 10 = its SET, far to the right: 'SET' as fx)."""
        for l in open(self.dump + '.ctl', encoding='latin-1'):
            p = l.rstrip('\n').split('|')
            if l[:5] == 'CTLR ' and p[1] == name:
                x, y, w, h = map(int, p[3].split())
                if fx == 'SET': r = self._line('.ctl', 'CTLB ROWS'); return self._mid((int(r[1]) + int(r[3]) - 28, y, 1, h))
                return self._mid((x, y, w, h), fx, fy)
        raise SystemExit(f'film: no row {name} in CUSTOMIZE CONTROLS')

    TABS = 'GENERAL GRID PALETTE PANELS AUDIO FONTS APPEARANCE DIRS BROWSER ANIMATION PEN TEXTMODE CODE VECTOR'.split()

    def setting(self, name, fx=.5, fy=.5):
        """SETTINGS: a tab by its name in TABS ('tab:PANELS'), a button of its foot ('btn:OK'), or a control by its key in DRAW.cfg, wheeled into view."""
        for _ in range(40):
            rows = [l.split() for l in open(self.dump + '.settings', encoding='latin-1')]
            want = ['SETTAB', str(self.TABS.index(name[4:]))] if name[:4] == 'tab:' else ['SETBTN', name[4:]] if name[:4] == 'btn:' else ['SETTMB', name]
            clip = next(r for r in rows if r[0] == 'SETCLIP')
            for r in rows:
                if r[:2] == want and (want[0] != 'SETTMB' or int(r[3]) + int(r[5]) <= int(clip[2]) and int(r[3]) >= int(clip[1])): return self._mid(tuple(map(int, r[2:6])), fx, fy)
            t = next(r for r in rows if r[:2] == ['SETTAB', '0']); down = not any(r[:2] == want and int(r[3]) < int(clip[1]) for r in rows)
            self.move(((int(t[2]) + int(t[4]) + 12) * self.k, (int(clip[1]) + int(clip[2])) / 2 * self.k)); self.wheel(not down, 1); time.sleep(.35)
        raise SystemExit(f'film: no {name} in SETTINGS')

    def smap(self, name, fx=.5, fy=.5):
        """STYLE MAP: a control by its id in the dump (OK TAB_2 LEV_0 UNDO BEFORE S_K1 C_7 ...), or 'part:MENU BAR' (in the picture), 'list:EFFECTS'
        (its button below), 'color:ACCENT' 'pipette:ACCENT' 'let go:ACCENT' (a row), 'slider:HUE', 'shows:TICKS', 'look:CANDY', 'piece:OK BUTTON' (in the sample)."""
        kind, _, what = name.partition(':'); bi = open(os.path.join(ROOT, 'CFG/THEME-COLORS.BM'), encoding='latin-1').read()
        items = lambda sub: '|'.join(re.findall(r'"([A-Z0-9 |]{9,})"', bi[bi.index(f'FUNCTION {sub}$ ('):].split('END FUNCTION')[0])).replace('||', '|').split('|')
        slot = lambda: items('THC_name').index(what) + 1
        key, ident = 'SMAPB', name
        if kind == 'part': key, ident = 'SMAPR', what.replace(' ', '_')
        elif kind == 'piece': key, ident = 'SMAPE', f'E_{slot()}'
        elif kind == 'list': ident = f"A_{items('THC_part_name').index(what) + 1}"
        elif kind in ('color', 'pipette', 'let go'): ident = {'color': 'C', 'pipette': 'P', 'let go': 'X'}[kind] + f'_{slot()}'
        elif kind == 'look': ident = f"L_{(['DEFAULT'] + sorted(f for f in os.listdir(ROOT + '/ASSETS/THEMES') if f != 'DEFAULT')).index(what) + 1}"
        below = 0
        if kind == 'slider': n = 'HUE SATURATION BRIGHTNESS CONTRAST SHADE INVERT'.split().index(what) + 1; ident = f'S_K{min(n, 5)}'; below = 26 * (n == 6)  # (INVERT: two buttons under SHADE, without a name)
        if kind == 'shows': ident = f"S_O{'KNOB|TRACK|OUTLINE|FILL|TICKS|DEFAULT TICK'.split('|').index(what) + 1}"
        side = re.match(r'[CPXSNLM]_', ident) or ident in ('ICO_1', 'LSAVE', 'LCOPY', 'LPASTE', 'LNAME')
        for _ in range(60):
            rows = {tuple(p[:2]): p[2:6] for p in (l.split() for l in open(self.dump + '.smap', encoding='latin-1')) if len(p) >= 6}; b = rows.get((key, ident))
            if b:
                x, y, w, h = map(int, b); y += below
                if not side or key != 'SMAPB': return self._mid((x, y, w, h), fx, fy)
                top, foot = (int(rows['SMAPB', n][1]) for n in ('TAB_1', 'R1')); top += int(rows['SMAPB', 'TAB_1'][3])
                if y >= top and y + h <= foot: return self._mid((x, y, w, h), fx, fy)
                self.move(((int(rows['SMAPB', 'TAB_1'][0]) + 20) * self.k, (top + foot) / 2 * self.k)); self.wheel(y < top, 1)  # (over the names: over a slider the wheel moves it)
            time.sleep(.3)
        raise SystemExit(f'film: no {name} in the STYLE MAP')

    def paint(self, name, color):
        """STYLE MAP: a color's row, its window, the color typed, OK."""
        self.click(self.smap('color:' + name)); time.sleep(1.2); self.click(self.win('HEX', of='.clw')); self.key('ctrl+a'); self.type(color, 110); time.sleep(1)
        for _ in range(3):
            if not self._up('.clw', 'CLW 1'): break
            self.key('Return'); time.sleep(.7)
        time.sleep(.6)

    def held(self, to, secs=2):
        """A button held down for a while."""
        self.move(to); self._button(1, True); time.sleep(secs); self._button(1, False); time.sleep(.8)

    def modem(self, name, fx=.5, fy=.5):
        """A button of the MODEM PREVIEW, or its SEEK bar."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['MODEMB', name]: return self._mid(tuple(map(int, p[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in the modem preview')

    def conv(self, name, fx=.5, fy=.5):
        """A control of CONVERT TO ANSI ... (TC_qa_name$ in GUI/TEXTCONV: K:ANSI P:NEXT G:80X25 W:1 S:SATURATION V:CONTRAST BK:HALVES VW:0 PV CONVERT), wheeled into view."""
        for _ in range(12):
            l = [x.split() for x in open(self.dump + '.tconv', encoding='latin-1')]; off = next((int(x[2]) for x in l if x[:2] == ['TCH', name]), 0)
            if not off: break
            r = next(x for x in l if x[0] == 'TCR'); self.move(self._mid(tuple(map(int, r[1:5])), .97, .5)); self.wheel(off < 0, 1); time.sleep(.5)
        for x in l:
            if x[:2] == ['TCC', name]: return self._mid(tuple(map(int, x[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in CONVERT TO')

    def slide(self, name, a, b, secs=1.2):
        """A slider of an open window, pulled from a to b (0 .. 1)."""
        self.stroke([self.win(name, a), self.win(name, b)], secs); time.sleep(.5)

    def number(self, name, v):
        """A number typed into a window's box."""
        self.click(self.win(name, .25)); self.key('ctrl+a'); self.type(str(v)); self.key('Tab'); time.sleep(.6)

    def panel(self, name, fx=.5, fy=.5):
        """A control of the COLOR MIXER (T0 ... HEX MIX: the names of win()) or of 3D COLOR SPACE (SP0-SP3 SOLID CLOUD SLICE CUT)."""
        if name in ('SV', 'HUE'): i = 4 * (name == 'HUE'); return self._mid(tuple(map(int, self.state('CMIX')[i:i + 4])), fx, fy)
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p and p[0] in ('CMXB', 'C3DUB') and p[1] == name: return self._mid(tuple(map(int, p[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in a color panel')

    def solid(self, fx, fy):
        """A place on 3D COLOR SPACE's picture (parts of the whole panel)."""
        return self._mid(tuple(map(int, self.state('C3DU')[5:9])), fx, fy)

    def props(self, name, fx=.5, fy=.5):
        """A control of LAYER PROPERTIES (ADD, LANE_1, MIX_1, ON_1, I_SIZE, D_I_ANGLE ...: the names of its form)."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['LPPB', name]: return self._mid(tuple(map(int, p[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in LAYER PROPERTIES')

    def effect(self, name):
        """LAYER PROPERTIES > ADD: opens the list, wheels to this effect or saved style, clicks it."""
        fx = ('PICK FILTER BLUR CHROMATIC CRT DISPLACE DISSOLVE EDGES EMBOSS FILM GLITCH GRADIENT-MAP HALFTONE HOLOGRAM HUE-SATURATION INVERT KALEIDOSCOPE MASK MIRROR OLD-SCREEN '
              'PIXELATE POSTERIZE RIPPLE SHARPEN SNAP-TO-PALETTE SWIRL VIGNETTE WAVE STYLE BEVEL COLOR-OVERLAY DROP-SHADOW GLASS GRADIENT-OVERLAY INNER-GLOW INNER-SHADOW LONG-SHADOW '
              'OUTER-GLOW REFLECTION STROKE').split()
        styles = 'FILM-SUPER-8 GAME-TITLE NEON-SIGN OLD-TELEVISION PALETTE-GLOW STICKER'.split(); n = name.upper().replace(' ', '-')  # (the last ones of the list, by name)
        self.click(self.props('ADD')); time.sleep(.8); x, y = self.props('ADD')
        if n in fx:
            i = fx.index(n); narrow = self._narrow()
            at = 15.5 + 12.8 * i + (5 if i == 33 else 10 if i > 33 else 0) + (11 * ((i > 14) + (i > 23)) if narrow else 0); turns = max(0, math.ceil((at - 150) / 80)); at -= 80 * turns
        else: turns = 16; at = (1308 - y) / self.k - 12.8 * (len(styles) - 1 - styles.index(n))  # (the list ends where the panel does)
        self.move((x, y + 60 * self.k)); time.sleep(.3)
        if turns: self.wheel(False, turns, .12); time.sleep(.4)
        self.click((x - 10 * self.k, y + round(at * self.k))); time.sleep(.8)

    def _narrow(self):
        """LAYER PROPERTIES has a scroll bar beside it: HUE SATURATION and SNAP TO PALETTE take two lines in ADD's list then."""
        return any(p[:2] == ['LPPB', 'ADD'] and int(p[4]) < 90 for p in map(str.split, open(self.dump, encoding='latin-1')))

    def diamond(self, name):
        """The diamond beside a setting of LAYER PROPERTIES (its key on this frame), and its state: 0 one value, 1 changes, 2 a key here."""
        for l in open(self.dump, encoding='latin-1'):
            p = l.split()
            if p[:2] == ['LPPK', name]: return round(int(p[3]) * self.k), round(int(p[4]) * self.k)
        raise SystemExit(f'film: no diamond {name}')

    def swatches(self, what):
        """SWATCHES: a number = that swatch (1 ...), 'set' = the name over them, 'gear', 'menu', or the start of a row in its open menu
        ('COLUMNS=16' = that chip of the row)."""
        if isinstance(what, str) and what in ('grid', 'set', 'gear', 'menu'):
            i = ('grid', 'set', 'gear', 'menu').index(what) * 4; return self._mid(tuple(map(int, self.state('SWATG')[i:i + 4])))
        row, _, chip = str(what).partition('='); ids = {}
        for l in open(self.dump, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 9)
            if p[0] == 'SWATC' and p[1] == str(what): return self._mid(tuple(map(int, p[2:6])))
            if p[0] == 'SWATMI' and p[9].strip().upper().startswith(row):
                if not chip: return self._mid(tuple(map(int, p[5:9])), fx=.3)
                ids[p[3]] = 1
            if p[0] == 'SWATMC' and p[1] in ids and l.split(' ', 7)[7].strip().upper() == chip: return self._mid(tuple(map(int, p[3:7])))
        raise SystemExit(f'film: no {what} in SWATCHES')

    def answer(self, n):
        """Button n (0 ...) of the open question."""
        for _ in range(80):  # (it may still be on its way)
            if self._up('.box', 'BOX 1'):
                for l in open(self.dump + '.box', encoding='latin-1'):
                    p = l.split()
                    if p[:2] == ['BOXC', f'B{n}']: return self._mid(tuple(map(int, p[2:6])))
            time.sleep(.1)
        raise SystemExit(f'film: no button {n}')

    def _dont_save(self):
        if self._up('.box', 'BOX 1') and not self._up('.box', 'BOX 1 THIS IS AN ANSIMATION'): self.key('d'); time.sleep(.9)

    def open(self, path):
        """File > Open: the first file of its folder; what was drawn is not kept."""
        self.key('alt+o' if path.endswith(('.draw', '.tti', '.obj', '.glb')) else 'ctrl+o'); time.sleep(1)
        for _ in range(60):  # (a busy machine: the question or the file window)
            if self._up('.box', 'BOX 1') or self._files_up(): break
            time.sleep(.1)
        self._dont_save(); self.pick_file(path); time.sleep(1); self._dont_save()

    def pick_file(self, path):
        """In the file window that is open (or on its way): the first file of path's folder."""
        self.file_window(); at = os.path.dirname(path)
        for _ in range(5):
            self.key('ctrl+l'); time.sleep(.5); subprocess.run(['xdotool', 'type', '--delay', '12', '--', at], env=self.env, check=True); time.sleep(.6); self.key('Return')
            if self._listing(at): break
        else: raise SystemExit(f'film: the file window did not go to {at}')
        for k in ('Home', 'Return'): self.key(k); time.sleep(.6)

    def _listing(self, at):
        """Whether the file window shows this folder (it has 4 seconds for it)."""
        for _ in range(40):
            time.sleep(.1)
            try:
                if any(l.startswith('FLWP ') and l.split(None, 1)[1].strip().rstrip('/') == at.rstrip('/') for l in open(self.dump + '.flw', encoding='latin-1')): return True
            except (OSError, IndexError): pass
        return False

    def pick_name(self, folder, name):
        """In the file window that is open: this folder of the repository, wheeled until the file is seen, and a double-click on it."""
        self.file_window(); at = os.path.join(ROOT, folder)
        for _ in range(5):
            self.key('ctrl+l'); time.sleep(.5); subprocess.run(['xdotool', 'type', '--delay', '12', '--', at], env=self.env, check=True); time.sleep(.6); self.key('Return')
            if self._listing(at): break
        for _ in range(60):
            rows = [l.rstrip('\n').split(' ', 6) for l in open(self.dump + '.flw', encoding='latin-1') if l.startswith('FLWI ')]; r = next((p for p in rows if p[6].strip() == name), None)
            if r: time.sleep(.4); self.double_click(self._mid(tuple(map(int, r[2:6])), .3)); time.sleep(.8); return
            if rows: self.move(self._mid(tuple(map(int, rows[len(rows) // 2][2:6])), .3)); self.wheel(False, 2, .1)
            time.sleep(.3)
        raise SystemExit(f'film: no {name} in {folder}')

    def copy(self, path, name=None):
        """A sample of the repository in a folder of its own (for open() and pick_file()); gives its new place."""
        to = os.path.join(self.home, 'copy-' + (name or os.path.basename(path)), name or os.path.basename(path)); os.makedirs(os.path.dirname(to), exist_ok=True); shutil.copy(os.path.join(ROOT, path), to); return to

    def episode(self, n):
        """Another episode's names (its before(), its pictures)."""
        return runpy.run_path(os.path.join(ROOT, 'DEV/tutorial/episodes', n + '.py'))

    def _files_up(self):
        try: return open(self.dump + '.flw', encoding='latin-1').readline().split()[1:2] == ['1']
        except OSError: return False

    def file_window(self):
        """Waits until OPEN or SAVE AS is there (a busy machine takes a while)."""
        for _ in range(100):
            try:
                if open(self.dump + '.flw', encoding='latin-1').readline().split()[1:2] == ['1']: break
            except OSError: pass
            time.sleep(.1)
        time.sleep(.8)

    def save_as(self, path, gap=20):
        """In SAVE AS: the name (or a whole path) typed. The first Enter takes it, the second one saves."""
        self.file_window(); self.key('ctrl+a'); self.type(path, gap); time.sleep(.8); self.key('Return', 2, .9)
        for _ in range(60):
            if self._up('.flw', 'FLW 0'): return
            time.sleep(.1)
        raise SystemExit('film: SAVE AS is still open')

    def fresh(self, path):
        """In NEW CODE LAYER's window: the folder (cut out), then a new name in NAME, and MAKE IT."""
        self.file_window(); at = os.path.dirname(path)
        with self.cut():
            self.key('ctrl+l'); time.sleep(.5); self.type(at, 12); time.sleep(.6); self.key('Return')
            if not self._listing(at): raise SystemExit(f'film: the file window did not go to {at}')
        self.click(self.flw('NAME')); self.type(os.path.basename(path), 90); time.sleep(1.4); self.click(self.flw('OK'))
        for _ in range(60):
            if self._up('.flw', 'FLW 0'): return
            time.sleep(.1)
        raise SystemExit('film: NEW CODE LAYER is still open')

    def flw(self, name, of='.flw', fx=.5, fy=.5):
        """A field of the file window (FLWC NAME x y w h), or of='.brf' of the BROWSER panel."""
        p = next(l.split() for l in open(self.dump + of, encoding='latin-1') if l.startswith(f'FLWC {name} ')); return self._mid(list(map(int, p[2:6])), fx, fy)

    def file(self, name, of='.flw', fx=.3, fy=.5):
        """A file or folder in its list, by name (it has to be in view)."""
        for l in open(self.dump + of, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 6)
            if p[0] == 'FLWI' and p[6].strip() == name: return self._mid(tuple(map(int, p[2:6])), fx, fy)
        raise SystemExit(f'film: no {name} in the list')

    def place(self, name, of='.flw'):
        """One of the places at its left, by its label."""
        for l in open(self.dump + of, encoding='latin-1'):
            p = l.rstrip('\n').split(' ', 5)
            if p[0] == 'FLWL' and p[5].split('|')[0].strip().upper() == name.upper(): return self._mid(tuple(map(int, p[1:5])), .4)
        raise SystemExit(f'film: no place {name}')

    def tile(self, name):
        """EXPORT: a machine's tile (SYSTEMS, QB, USER), wheeled into view between the tabs and the list of formats."""
        for _ in range(40):
            l = open(self.dump + '.export', encoding='latin-1').read().splitlines(); b = {p[1]: list(map(int, p[2:6])) for p in (x.split() for x in l) if p and p[0] == 'EXPDB' and len(p) > 5}
            r = next((list(map(int, x.split('|')[0].split()[2:6])) for x in l if x.startswith('EXPDT') and x.split('|')[1].strip() == name), None)
            if not r: raise SystemExit(f'film: no machine {name}')
            top = b['TAB_COMMON'][1] + b['TAB_COMMON'][3]; low = b['FMT'][1]
            if top + 8 < r[1] + r[3] / 2 < low - 8: return self._mid(tuple(r))
            self.move(self._mid((b['TAB_COMMON'][0], top, 80, 80))); self.wheel(r[1] < top, 1, .12); time.sleep(.25)
        raise SystemExit(f'film: {name} does not come into view')

    def open_one(self, path):
        """A file of DRAW's own (SAMPLES/...): a copy of it, alone in a folder."""
        at = os.path.join(self.home, 'open-' + os.path.splitext(os.path.basename(path))[0].replace(' ', '-')); os.makedirs(at, exist_ok=True)
        self.open(shutil.copy(os.path.join(ROOT, path), at))

    def show(self, path, secs):
        """A picture alone, full screen, for secs; its frames play from the first one. How it got there is cut out."""
        with self.cut():
            self.key('Escape', 2, .4); time.sleep(.3)  # (a player or a preview that is still open)
            self.open(path); self.key('KP_Decimal'); time.sleep(.6); self.key('h'); self.key('Home'); time.sleep(.5); self.key('space', gap=.1); self.tell('alone')
        self.state('ANIMFS'); time.sleep(secs)

    def card(self, heading, items, last=4):
        """A screen of text in the middle of an episode (what cannot be filmed inside of DRAW), made as the first one is."""
        self.cards += 1; p = os.path.join(self.home, f'card{self.cards}', 'card.png'); os.makedirs(os.path.dirname(p))
        self.show(p, card(p, 'learn', self.ep.TITLE, items, self.ep.ART, self.ep.COLORS, last=last, heading=heading))
        if REHEARSE: self.say(heading + ': ' + ' | '.join(items)); self.hush()
        with self.cut(): self.key('Escape'); time.sleep(.5)

    def cut(self):
        """with d.cut(): what is done in it is not in the video, which goes through black there."""
        d = self
        class C:
            def __enter__(s): s.t = time.time()
            def __exit__(s, *a): d.cuts.append((s.t, time.time()))
        return C()

    def _line(self, ext, key):
        for l in open(self.dump + ext, encoding='latin-1'):
            if l.startswith(key + ' '): return l.split()[1:]
        raise SystemExit(f'film: no {key} in the dump{ext}')
    def _up(self, ext, begins):
        try: return open(self.dump + ext, encoding='latin-1').readline().startswith(begins)
        except OSError: return False

    # ----- the hand -----
    def _to(self, x, y):
        from Xlib import X
        from Xlib.ext import xtest
        xtest.fake_input(self.x, X.MotionNotify, x=int(round(x)), y=int(round(y))); self.x.flush()
        self.at = (x, y)

    def _button(self, n, down):
        from Xlib import X
        from Xlib.ext import xtest
        xtest.fake_input(self.x, X.ButtonPress if down else X.ButtonRelease, n); self.x.flush()
        if down and n < 4: self.marks.append(time.time())

    def glide(self, pts, secs):
        """Along the points in secs: starts and ends gently."""
        lens = [0]
        for a, b in zip(pts, pts[1:]): lens.append(lens[-1] + math.dist(a, b))
        t0, i = time.time(), 0
        while lens[-1] > 0:
            t = min(1, (time.time() - t0) / secs); s = t * t * t * (10 - 15 * t + 6 * t * t) * lens[-1]
            while i < len(pts) - 2 and lens[i + 1] < s: i += 1
            k = (s - lens[i]) / max(1e-6, lens[i + 1] - lens[i]); a, b = pts[i], pts[i + 1]
            self._to(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
            if t >= 1: break
            time.sleep(1 / 120)

    def move(self, to, secs=None):
        """The pointer goes there: a little arc, longer ways take longer."""
        a, d = self.at, math.dist(self.at, to)
        if d < 1: return
        bend = self.rnd.uniform(-.08, .08); mx, my = (a[0] + to[0]) / 2 - (to[1] - a[1]) * bend, (a[1] + to[1]) / 2 + (to[0] - a[0]) * bend
        pts = [((1 - t) ** 2 * a[0] + 2 * t * (1 - t) * mx + t * t * to[0], (1 - t) ** 2 * a[1] + 2 * t * (1 - t) * my + t * t * to[1]) for t in [i / 40 for i in range(41)]]
        self.glide(pts, secs or .25 + .16 * math.log2(1 + d / 30))

    def click(self, to, button=1):
        self.move(to); time.sleep(.18); self._button(button, True); time.sleep(PRESS); self._button(button, False); time.sleep(.25)

    def right_click(self, to): self.click(to, 3)

    def double_click(self, to):
        self.move(to); time.sleep(.2)
        for _ in range(2): self._button(1, True); time.sleep(PRESS * .7); self._button(1, False); time.sleep(PRESS * .8)
        time.sleep(.3)

    def stroke(self, pts, secs=None, button=1, holding=(), carry=None, tap=()):
        """Draws along the points with the button held; holding = keys that go down once it is ('Shift_L', 'Control_L').
        carry = where the finished shape is taken to with Space held as well;
        tap = keys pressed at the end of the drag, before the button is let go."""
        self.move(pts[0]); time.sleep(.15); self._button(button, True); time.sleep(.12)
        for k in holding: self._key('keydown', k); time.sleep(.1)
        n = sum(math.dist(a, b) for a, b in zip(pts, pts[1:]))
        self.glide(pts, secs or max(.35, n / 700)); time.sleep(.1)
        for k in tap: time.sleep(.3); self.key(k); time.sleep(.3)
        if carry: time.sleep(.5); self._key('keydown', 'space'); time.sleep(.2); self.glide([pts[-1], carry], 1); time.sleep(.3)
        self._button(button, False); time.sleep(.2)
        if carry: self._key('keyup', 'space')
        for k in reversed(holding): self._key('keyup', k); time.sleep(.1)

    # ----- vector layers (the dump VECO / VECN / VECNH / VECNC: objects from 1, nodes from 1) -----
    def objects(self):
        """[(number, kind, (x1, y1, x2, y2) in canvas pixels, selected)]"""
        return [(int(l[1]), l[3], tuple(map(float, l[6:10])), l[5] != '0') for l in self._lines('VECO')]

    def vsel(self):
        """The box of the selected object, in canvas pixels."""
        time.sleep(.3); return next(o[2] for o in self.objects() if o[3])

    def pop(self, k, y, x=55):
        """A row of a right-click menu that is open: k = 0 the menu, 1 its submenu; y = how far below its top, in DRAW's pixels."""
        a = [int(v) for v in self._lines('POPUP')[k][2:6]]; self.click(((a[0] + x) * self.k, (a[1] + y) * self.k)); time.sleep(.9)

    # -- code layers: their form in LAYER PROPERTIES
    def drawn(self, most=90):
        """Until the program of a code layer has drawn all its frames."""
        time.sleep(2)
        for _ in range(most * 2):
            time.sleep(.5); l = self._lines('CLAYJ')
            if not l or l[0][1] == '0': return

    def code(self, name, folder='SAMPLES/CODE-LAYERS'):
        """Ctrl+O: a code layer as a document of its own."""
        self.key('ctrl+o'); self._dont_save(); self.pick_name(folder, name)

    def head(self, name, fx=.5):
        """The rows over the form: PRESET, SAVE, REN, DEL, AMOUNT, GO."""
        return self._mid(next(l[2:6] for l in self._lines('LPPX') if l[1] == name), fx)

    def tab(self, i):
        """Tab i of VAPORWAVE's form: SKY, LAND, FLOOR, FX."""
        a = list(map(int, self._lines('LPP')[0][2:4])); return round(a[0] * self.k + (101, 208, 334, 95)[i]), round(a[1] * self.k + (198, 198, 198, 239)[i])

    def pull(self, n, v, lo, hi, secs=.9, step=1):
        """A slider of the form, pulled to v; the wheel does the last steps."""
        at = lambda k: self.props(n, .03 + .94 * (k - lo) / (hi - lo)); self.stroke([at(float(self.value(n))), at(v)], secs); time.sleep(.5)
        for _ in range(3):
            c = round(float(self.value(n)))
            if abs(c - v) >= step: self.wheel(c < v, round(abs(v - c) / step)); time.sleep(.5)

    def mid(self, key, n=None, fx=.5, fy=.5):
        """The middle of the box a dump line gives: mid('DSPE'), mid('DSPB', 7) (the line whose first word is 7)."""
        l = next(x for x in self._lines(key) if n is None or x[1] == str(n)); i = 1 if n is None else 2; return self._mid(tuple(map(int, l[i:i + 4])), fx, fy)

    def seek(self, n):
        """Scrolls the form in LAYER PROPERTIES until control n can be seen."""
        a = list(map(int, self._lines('LPP')[0][2:6])); self.move(((a[0] + 18) * self.k, (a[1] + a[3] - 40) * self.k))
        for _ in range(20):
            y = self.props(n)[1] / self.k
            if a[1] + 80 < y < a[1] + a[3] - 14: return
            self.wheel(y < a[1] + 80, 1); time.sleep(.25)

    def shown(self, most=60):
        """Until a code effect's window has made its preview (the first time an effect is used it is built first)."""
        time.sleep(.6)
        for _ in range(most * 2):
            t = open(self.dump + '.codefx', encoding='latin-1').read()
            if 'CFXJ 0' in t and 'CFXS PREVIEW' in t: return
            time.sleep(.5)

    def grip(self, box):
        """The lower right handle of the box of what is selected: 4 of DRAW's pixels outside of it, at any zoom."""
        a, b = self.px(box[2], box[3]), self.px(box[2] + 1, box[3] + 1); return tuple(round(u - (v - u) / 2 + 4 * self.k) for u, v in zip(a, b))

    def node(self, o, n, h=0):
        """A node of object o in view; h = its handle 1 or 2, 'ring' = the ring inside its corner."""
        for l in self._lines('VECNC' if h == 'ring' else 'VECNH' if h else 'VECN'):
            if l[1:3] == [str(o), str(n)] and (h in (0, 'ring') or l[3] == str(h)): i = 4 if h and h != 'ring' else 3; return round(float(l[i]) * self.k), round(float(l[i + 1]) * self.k)
        raise SystemExit(f'film: no node {o} {n} {h}')

    def value(self, name): return next((l.split('=', 1)[1].strip() for l in open(self.dump, encoding='latin-1') if l.startswith(f'LPPV {name}=')), '')

    def spin(self, name, want, most=24):
        """The wheel over a control of LAYER PROPERTIES until it says want: a dropdown (down the list, then up), or a number."""
        self.move(self.props(name)); time.sleep(.4)
        try: num = float(want)
        except ValueError: num = None
        up = num is not None and float(self.value(name) or 0) < num
        for go in (up, not up):
            for _ in range(most):
                if self.value(name) == str(want): return
                was = self.value(name); self.wheel(go, 1, .1); time.sleep(.3)
                if self.value(name) == was: break
        if self.value(name) != str(want): raise SystemExit(f'film: {name} is {self.value(name)}, not {want}')

    def alt_drag(self, a, b, secs=1.2, key='alt'):
        """A drag in which Alt goes down on the way (a vector object: a copy; Alt before it would pick the one underneath)."""
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        self.move(a); time.sleep(.2); self._button(1, True); time.sleep(.15); self.glide([a, m], secs / 2); self._key('keydown', key); time.sleep(.25)
        self.glide([m, b], secs / 2); time.sleep(.2); self._button(1, False); time.sleep(.15); self._key('keyup', key); time.sleep(.5)

    def _key(self, what, k): subprocess.run(['xdotool', what, KEYS.get(k, k)], env=self.env, check=True)

    def key(self, combo, times=1, gap=.28):
        """key('ctrl+z'), key(']', 5)"""
        parts = combo.split('+') if len(combo) > 1 else [combo]
        if combo == 'Escape' and self.grab: self.tell('back')
        for _ in range(times):
            for m in parts[:-1]: self._key('keydown', m); time.sleep(.07)
            self._key('keydown', parts[-1]); time.sleep(.1); self._key('keyup', parts[-1])
            for m in reversed(parts[:-1]): time.sleep(.05); self._key('keyup', m)
            time.sleep(gap)

    def hold(self, k): self._key('keydown', k); time.sleep(.35)
    def let_go(self, k): time.sleep(.2); self._key('keyup', k); time.sleep(.2)
    def wait(self, secs): time.sleep(secs)

    # ----- the words -----
    def say(self, text, at=None, box=None, tail=True):
        """A speech bubble from now on until the next say() or hush(). The picture waits while it types; what
        comes after it happens beside it. at = what it points at (else the pointer), box = its corner.
        tail=False: it points at nothing (what is said is about no one place)."""
        self.hush(); self.bubbles.append([time.time(), text, at or self.at, box, None, tail]); time.sleep(.6)

    def hush(self):
        if self.bubbles and self.bubbles[-1][4] is None:
            self.bubbles[-1][4] = time.time()
            if REHEARSE: subprocess.run(['scrot', '-o', f'{self.home}/look-{len(self.bubbles):02}.png'], env=self.env)

    def near(self, to, zoom=2.5):
        """with d.near(d.px(100, 30), 3): the video moves in there while it is done, and out again."""
        d = self
        class N:
            def __enter__(s): s.t = time.time(); time.sleep(.9)
            def __exit__(s, *a): time.sleep(.5); d.zooms.append((s.t, time.time(), zoom, to)); time.sleep(.6)
        return N()

    def fast(self, speed=4):
        """with d.fast(4): what is done in it plays that much faster."""
        d = self
        class F:
            def __enter__(s): s.t = time.time()
            def __exit__(s, *a): d.fasts.append((s.t, time.time(), speed))
        return F()


# ----- the recording's file (native/walk_rec.h) -----
def walk_input(path):
    b = open(path, 'rb').read(); assert b[:8] == b'DRAWALK1'
    at, inp, size, length = 8, '', None, 0
    while at + 5 <= len(b):
        kind = chr(b[at]); n = struct.unpack_from('<I', b, at + 1)[0]; d = b[at + 5:at + 5 + n]; at += 5 + n
        if kind == 'I': inp += d.decode()
        elif kind == 'F': size = struct.unpack_from('<3I', d)[1:]
        elif kind == 'E': length = struct.unpack('<I', d)[0]
    return [l.split(' ') for l in inp.splitlines()], size, length


def plain(text):  # without the marks of its formatting (TOOLS/WALK-MARKS)
    for a, b in ((r'`(.+?)`', r'\1'), (r'\[([^\]]+)\]\{#?\w+\}', r'\1'), (r'(\*\*|__|==|~~)(?=\S)(.+?)(?<=\S)\1', r'\2'), (r'(?<!\w)\*(?=\S)(.+?)(?<=\S)\*(?!\w)', r'\1')): text = re.sub(a, b, text)
    return text


def wrap(text, n):  # (about as DRAW does it, to know a bubble's size)
    out = []
    for para in text.split('\n'):
        l = ''
        for w in para.split():
            if l and len(l) + 1 + len(w) > n: out.append(l); l = w
            else: l = (l + ' ' + w).strip()
        out.append(l)
    return out


def bubbles_into(path, d):
    """The bubbles and the faster parts as the recording's X block (TOOLS/WALK-EDIT.BI has the lines)."""
    lines, size, length = walk_input(path); inp = [(int(l[0]), l[1:]) for l in lines]
    # the recording's clock: the presses it has against the presses that were made
    held, downs = 0, []
    for ms, l in inp:
        if l[0] == 'B':
            v = int(l[1])
            if v & ~held: downs.append(ms)
            held = v
    assert downs and len(downs) <= len(d.marks), f'{len(downs)} presses recorded, {len(d.marks)} made'
    # (a slow machine's DRAW can miss one of two quick presses: each is held against the nearest, not against its number)
    made = [m * 1000 for m in d.marks]; best = None
    for m in made:
        for first in downs[:3]:
            off = sorted((min((q - ms - (m - first) for q in made), key=abs) for ms in downs)); mid = off[len(off) // 2]
            miss = sum(abs(o - mid) for o in off) / len(off)
            if best is None or miss < best[0]: best = (miss, m - first + mid)
    lost = [q for q in made if min(abs(q - ms - best[1]) for ms in downs) > 400 and 0 <= q - best[1] <= length]
    print(f'film: the clocks agree within {best[0]:.0f} ms; presses made {len(made)}, recorded {len(downs)}')
    for q in lost: print(f'film: NOT RECORDED: the press at {(q - best[1]) / 1000:.1f} s')
    assert best[0] < 150
    ms = lambda t: max(0, min(length, round(t * 1000 - best[1])))
    x = ['V 1']
    # how much shorter a to b is for the parts that play faster, and for what is cut out of it
    gone = lambda a, b: round(sum(max(0, min(b, ms(f1)) - max(a, ms(f0))) * (1 - 1 / s) for f0, f1, s in d.fasts + [(f0, f1, 1e9) for f0, f1 in d.cuts]))
    u = size[1] / 1080
    for t, text, (px, py), box, end, tail in d.bubbles:
        rows = wrap(plain(text), 34); words = text; a, b = ms(t), ms(end)
        w, h = (max(map(len, rows)) * 12 + 40) * u, (len(rows) * 30 + 34) * u
        if box is None:
            bx = px + 60 if px + 60 + w < size[0] - 12 else px - 60 - w
            by = py - 60 - h if py - 60 - h > 12 else py + 60
            box = (max(12, bx), max(12, min(size[1] - h - 12, by)))
        show = len(plain(words)) * 1000 // 25 + max(900, b - a - 150 - gone(a, b))  # it types (25 letters a second), then stays
        x.append(f'B {a} {show} 1 0 1 {px:.0f} {py:.0f} {box[0]:.0f} {box[1]:.0f}|' + words.replace('\\', '\\\\').replace('\n', '\\n'))
        x.append(f'L DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|{"WEDGE" if tail else "NONE"}|NONE|SMOOTH')
    x += [f'C {ms(a)} {ms(b) - ms(a)}' for a, b in d.cuts]
    x += [f'F {ms(a)} {ms(b) - ms(a)} {s}' for a, b, s in d.fasts]
    x += [f'Z {ms(a)} {ms(b) - ms(a)} {round(z * 100)} {c[0]:.0f} {c[1]:.0f} 1' for a, b, z, c in d.zooms]
    x.append('A OFF|2.5|0.8|1.0|4|STAY')
    t = ('\n'.join(x) + '\n').encode('latin-1', 'replace')
    with open(path, 'ab') as f: f.write(b'X' + struct.pack('<I', len(t)) + t)
    types = [(ms(b[0]), len(plain(b[1])) * 40) for b in d.bubbles]
    return lambda t: (ms(t) - gone(0, ms(t)) + sum(n for a, n in types if a < ms(t))) / 1000  # (a moment of the filming -> the second of the video)


def mix(parts, path):
    """One .wav for under a film: parts = (at, file, from, seconds, gain, fade in, fade out), all in seconds; gain also as an ffmpeg expression of t (the film's time)."""
    a = ['ffmpeg', '-nostdin', '-loglevel', 'error', '-y']; f = []
    for i, (at, src, off, secs, gain, fin, fout) in enumerate(parts):
        a += ['-ss', f'{off:.3f}', '-t', f'{secs:.3f}', '-i', src]
        f.append(f'[{i}:a]aformat=sample_rates=48000:channel_layouts=stereo,afade=t=in:d={max(.01, fin)},afade=t=out:st={max(0, secs - fout):.3f}:d={max(.01, fout)},adelay={max(0, round(at * 1000))}:all=1,volume=eval=frame:volume=\'{gain}\'[s{i}]')
    f.append(''.join(f'[s{i}]' for i in range(len(parts))) + f'amix=inputs={len(parts)}:duration=longest:normalize=0,alimiter=limit=0.9[o]')
    subprocess.run(a + ['-filter_complex', ';'.join(f), '-map', '[o]', path], check=True); return path


def look_sheet(d, path):
    """The rehearsal's screens, three in a row, each with its bubble's words."""
    from PIL import Image, ImageDraw, ImageFont
    w, h, low = 960, 540, 84; n = len(d.bubbles); font = ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS/RETRO/unscii-8.ttf'), 16)
    sheet = Image.new('RGB', (3 * w + 20, -(-n // 3) * (h + low)), '#222222'); draw = ImageDraw.Draw(sheet)
    for i, b in enumerate(d.bubbles):
        x, y = i % 3 * (w + 10), i // 3 * (h + low); at = f'{d.home}/look-{i + 1:02}.png'
        if os.path.exists(at): sheet.paste(Image.open(at).convert('RGB').resize((w, h), Image.LANCZOS), (x, y))
        draw.multiline_text((x + 6, y + h + 4), f'{i + 1}. ' + '\n'.join(wrap(b[1], 56)), fill='#ffec8b', font=font)
    sheet.save(path); print('film: rehearsed,', path)


def grabber(home, env, d):
    """GRAB = True in an episode: grab.cpp records the screen instead of DRAW, for a film about DRAW's own recorder (or where its
    REC PAUSE STOP would lie over what is clicked). What it cannot know: the names of the commands beside the keys."""
    made = os.path.join(os.path.expanduser('~'), '.cache/draw-tutorial-grab'); src = os.path.join(ROOT, 'DEV/tutorial/grab.cpp'); os.makedirs(home + '/grab')
    if not os.path.exists(made) or os.path.getmtime(made) < max(os.path.getmtime(src), os.path.getmtime(os.path.join(ROOT, 'native/walk_rec.h'))):
        subprocess.run(['g++', '-std=c++17', '-O2', '-pthread', '-o', made, src, '-lX11', '-lXext', '-lXfixes', '-lXtst', '-lz'], check=True, stderr=subprocess.DEVNULL)
    g = subprocess.Popen([made, home + '/grab/film.walk', str(d.k), str(int(d.state('SCR')[0]) * d.k), str(H)], env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    if g.stdout.readline().strip() != 'ready': raise SystemExit('film: the grabber did not start')
    g.stdin.write('C 348 36 1692 1311\n'); g.stdin.flush(); return g  # (between the panels, as DRAW notes it in its DEFAULT workspace)


def main():
    if len(sys.argv) < 2: sys.exit(__doc__)
    spec = importlib.util.spec_from_file_location('episode', sys.argv[1]); ep = importlib.util.module_from_spec(spec); spec.loader.exec_module(ep)
    out = os.path.abspath(sys.argv[2] if len(sys.argv) > 2 else '.'); os.makedirs(out, exist_ok=True)
    home = tempfile.mkdtemp(prefix='draw-film-'); running = []
    draw = os.environ.get('DRAW_BIN', './DRAW.run')
    env = {k: v for k, v in os.environ.items() if k in ('PATH', 'LANG', 'LD_LIBRARY_PATH')}
    r, w = os.pipe()
    env.update(HOME=home, XDG_CONFIG_HOME=home + '/.config', XDG_DATA_HOME=home + '/.local/share', XDG_CACHE_HOME=home + '/.cache', DRAW_NO_SPLASH='1', DRAW_TODAY='03-03-2026', PULSE_SERVER='unix:/nonexistent', PIPEWIRE_REMOTE='/nonexistent', ALSA_CONFIG_PATH='/dev/null')  # (no holiday's icon in the menu bar)
    first = getattr(ep, 'first', None) or (runpy.run_path(os.environ['FILM_FIRST'])['first'] if os.environ.get('FILM_FIRST') else None)
    if first: first(home)  # (files that DRAW reads only when it starts)
    grab = getattr(ep, 'GRAB', False) or os.environ.get('FILM_GRAB')
    opts = sum((['--option', f'{k}={v}'] for k, v in {**({} if grab else OPTIONS), **getattr(ep, 'OPTIONS', {})}.items()), [])
    try:
        running.append(subprocess.Popen(['Xvfb', '-displayfd', str(w), '-screen', '0', f'{W}x{H}x24'], pass_fds=[w], env=env, stderr=subprocess.DEVNULL)); os.close(w)
        env['DISPLAY'] = ':' + os.read(r, 20).decode().strip()
        running.append(subprocess.Popen(['openbox', '--config-file', os.path.join(ROOT, 'DEV/tutorial/openbox.xml')], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)); time.sleep(.5)
        log = open(home + '/draw.log', 'w')
        env.update(FILM_BIN=os.path.abspath(draw), FILM_PALETTE=getattr(ep, 'PALETTE', lambda h: '')(home))
        own = {'executable': os.path.abspath(draw)} if getattr(ep, 'SECOND', False) else {}  # (a film in which DRAW opens another DRAW: second.sh)
        running.append(subprocess.Popen([os.path.join(ROOT, 'DEV/tutorial/second.sh') if own else draw, '--option', 'DOCK_DUMP=' + home + '/dump.txt', *opts, *getattr(ep, 'ARGS', [])], cwd=ROOT, env=env, stdout=log, stderr=log, **own))
        win = ''
        for _ in range(100):
            time.sleep(.2); win = subprocess.run(['xdotool', 'search', '--name', '^DRAW v'], env=env, capture_output=True, text=True).stdout.split()
            if win: break
        if not win: sys.exit('film: DRAW did not start')
        time.sleep(2.5); subprocess.run(['xdotool', 'windowmove', win[-1], '0', '0', 'windowsize', win[-1], str(W), str(H)], env=env, check=True); time.sleep(1.5)
        d = Film(home, env); d.ep = ep; d.cards = 0; d.move((W // 2 + 80, H // 2))
        for _ in range(120):  # (the NEW IMAGE window of a first start: a slow machine takes a while)
            if os.path.exists(d.dump + '.newimg'): break
            time.sleep(.25)
        time.sleep(.5); d.key('Escape'); time.sleep(.5)
        cards = {k: os.path.join(home, k, k + '.png') for k in ('learn', 'next') if hasattr(ep, k.upper())}
        for p in cards.values(): os.makedirs(os.path.dirname(p))
        secs = {k: card(p, k, ep.TITLE, getattr(ep, k.upper()), ep.ART, ep.COLORS) for k, p in cards.items()}
        if grab:
            d.grab = grabber(home, env, d); running.append(d.grab)
        else: d.key('ctrl+alt+w'); time.sleep(.8); d.key('Return'); time.sleep(.8)
        if 'learn' in cards: d.show(cards['learn'], secs['learn']); d.cuts[0] = (d.cuts[0][0] - 60, d.cuts[0][1])  # (from the very start)
        with d.cut():
            if 'learn' in cards: d.key('Escape'); time.sleep(.5)
            if hasattr(ep, 'before'): ep.before(d)
            time.sleep(1.8)  # (until the keys of it are gone from the picture)
        if os.environ.get('FILM_LOOK'): subprocess.run(['scrot', '-o', home + '/start.png'], env=env)
        try: ep.film(d); d.hush(); time.sleep(.6)
        finally:
            if REHEARSE: d.hush(); look_sheet(d, os.path.join(out, ep.TITLE + '.png'))
        if REHEARSE: return
        if 'next' in cards: d.show(cards['next'], secs['next'])
        end = time.time()
        if os.environ.get('FILM_LOOK'): subprocess.run(['scrot', '-o', home + '/end.png'], env=env)
        if 'next' in cards: d.key('Escape'); time.sleep(.5)
        if d.grab: d.grab.stdin.close(); d.grab.wait(120)
        else: d.key('ctrl+alt+w')
        time.sleep(1.5); d.cuts.append((end, end + 600))
        walks = home + '/grab' if d.grab else os.path.join(home, '.local/share/DRAW/WALKTHROUGHS'); size = -1
        for _ in range(60):  # (a slow machine writes it for a while: until its size stays)
            got = [f for f in os.listdir(walks) if f.endswith('.walk')] if os.path.isdir(walks) else []
            old, size = size, sum(os.path.getsize(os.path.join(walks, f)) for f in got)
            if got and size == old: break
            time.sleep(.7)
        if len(got) != 1: sys.exit(f'film: {len(got)} recordings in {walks}')
        walk = os.path.join(out, ep.TITLE + '.walk'); shutil.copy(os.path.join(walks, got[0]), walk)
    finally:
        for p in reversed(running):
            p.terminate()
            try: p.wait(5)
            except subprocess.TimeoutExpired: p.kill()
        if os.environ.get('FILM_KEEP'): print('film: the profile is', home)
        elif REHEARSE: shutil.rmtree(home, ignore_errors=True)
    at = bubbles_into(walk, d)
    env.pop('DISPLAY'); t = time.time(); sound = ep.sound(d, at, os.path.join(home, 'sound.wav')) if hasattr(ep, 'sound') else getattr(ep, 'SOUND', '')  # (sound(): it makes one that fits the film, see mix())
    p = subprocess.run([draw, walk, '--option', 'WALK_VIDEO_SIZE=2', '--option', 'WALK_VIDEO_STILL=0', '--option', 'WALK_VIDEO_FADE=2', *(['--option', f'WALK_PLACE={ep.KEYS_AT}'] if hasattr(ep, 'KEYS_AT') else []), '--export-walkthrough', os.path.join(out, ep.TITLE + '.mp4'),
                        *(['--walkthrough-sound', os.path.join(ROOT, sound)] if sound else [])], cwd=ROOT, env=env, capture_output=True, text=True)
    print((p.stdout + p.stderr).strip()); print(f'film: the video took {time.time() - t:.0f} s')
    if not os.environ.get('FILM_KEEP'): shutil.rmtree(home, ignore_errors=True)
    sys.exit(p.returncode)


if __name__ == '__main__': main()
