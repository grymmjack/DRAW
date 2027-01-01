"""PLANET MAKER, the program of chapter 14, as far as each film has brought it: bas(n) and html(n), n = the film's number.
python3 planet.py build [NAME...] makes the programs the films start (before filming: it compiles) in ~/.cache/draw-tutorial-ux/NAME.
What a film shows is what it runs; a film's program only says where its controls are as well (NOTE, a file form.txt), and it stretches with its window."""
import hashlib, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
UX = os.path.join(ROOT, 'includes/QB64_GJ_LIB/UX')
MADE = os.path.join(os.path.expanduser('~'), '.cache/draw-tutorial-ux')
QB64PE = os.environ.get('QB64PE', os.path.expanduser('~/git/qb64pe/qb64pe'))

NOTE = '''
SUB FILM_note
    STATIC n AS LONG, was AS STRING
    DIM t AS STRING, i AS LONG, old AS LONG, f AS LONG
    n = n + 1: IF n MOD 8 THEN EXIT SUB
    old = UX_current%
    FOR i = 1 TO 6
        UX_use i
        IF UX_alive% THEN t = t + "FORM" + STR$(i) + CHR$(10) + UX_tree$ + UX_values$
    NEXT
    UX_use old
    IF t = was THEN EXIT SUB
    was = t: f = FREEFILE
    OPEN ENVIRON$("FILM_NOTE") + "~" FOR OUTPUT AS #f: PRINT #f, t: CLOSE #f
    NAME ENVIRON$("FILM_NOTE") + "~" AS ENVIRON$("FILM_NOTE")
END SUB
'''

TOP = """'$INCLUDE:'QB64_GJ_LIB/UX/UX.BI'"""
END = """'$INCLUDE:'QB64_GJ_LIB/UX/UX.BM'
'$INCLUDE:'QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'"""


def draw(n):
    """SUB draw_planet: the picture, from the form's values."""
    land = '1.6 - UX_num#("LAND") / 31' if n >= 7 else '0.1'
    ring = '''            IF ring _ANDALSO (z = 0 _ORELSE py + px / 4 > 0) THEN
                h = SQR(px * px + ((py + px / 4) * 3.6) ^ 2)
                IF h > 1.35 _ANDALSO h < 1.35 + wide THEN PSET (x, y), _RGB32(220, 180, 120)
            END IF
''' if n >= 8 else ''
    more = '    ring = UX_num#("RING"): wide = UX_num#("RINGW") / 20\n' if n >= 8 else ''
    dims = ', ring AS INTEGER, wide AS SINGLE' if n >= 8 else ''
    return f'''SUB draw_planet
    DIM i AS LONG, x AS LONG, y AS LONG, px AS SINGLE, py AS SINGLE, z AS SINGLE
    DIM h AS SINGLE, lit AS SINGLE, ok AS INTEGER, size AS SINGLE, land AS SINGLE
    DIM sea AS _UNSIGNED LONG, ground AS _UNSIGNED LONG, c AS _UNSIGNED LONG{dims}
    size = UX_num#("SIZE"): land = {land}
    sea = UX_color~&(UX_get$("SEA"), ok)
    ground = UX_color~&(UX_get$("GROUND"), ok)
{more}    _DEST pic
    CLS , _RGB32(18, 12, 24)
    RANDOMIZE USING seed
    FOR i = 1 TO UX_num#("STARS")
        PSET (RND * 159, RND * 119), _RGB32(90 + RND * 165)
    NEXT
    FOR y = 0 TO 119
        FOR x = 0 TO 159
            px = (x - 80) / size: py = (y - 60) / size: z = 1 - px * px - py * py
            IF z <= 0 THEN z = 0 ELSE z = SQR(z)
            IF z > 0 THEN
                h = SIN(px * 3 + seed * 2.1 + SIN(py * 4 + seed))
                h = h + SIN(py * 5 - seed * 1.3 + z * 2) + SIN((px + z) * 9) * SIN(py * 8) / 2
                c = sea: IF h > land THEN c = ground
                lit = INT((z * .75 - px * .63 - py * .63 + .1 * ((x + y) AND 1)) * 4) / 4
                lit = _MAX(.17, _MIN(lit, 1.1))
                PSET (x, y), _RGB32(_RED32(c) * lit, _GREEN32(c) * lit, _BLUE32(c) * lit)
            END IF
{ring}        NEXT
    NEXT
    _DEST 0
END SUB'''


def loop(n):
    r = ['DO']
    if n >= 5: r += ['    draw_planet', '    _PUTIMAGE (0, 0)-(639, 479), pic']
    else: r += ['    CLS , _RGB32(18, 12, 24)']
    r += ['    UX_frame']
    if n >= 6:
        r += ['    DO WHILE UX_poll%', '        IF UX_EVENT.kind = UX_EV_CLICK THEN', '            SELECT CASE UX_EVENT.target',
              '                CASE "ANOTHER": seed = seed + 1', '                CASE "SAVE": _SAVEIMAGE "planet.png", pic']
        if n >= 9: r += ['                CASE "KEEP": keep_planet', '                CASE "BACK": bring_back']
        r += ['            END SELECT', '        END IF', '    LOOP']
    return r + ['    _DISPLAY', '    _LIMIT 60', 'LOOP UNTIL _EXIT']


KEEP = '''SUB keep_planet
    DIM answer AS INTEGER, called AS STRING
    answer = UX_run%("name.html")
    called = UX_get$("CALLED")
    UX_free
    UX_use form
    IF answer <> UX_OK _ORELSE called = "" THEN EXIT SUB
    UX_set "PLANETNAME", called
    UX_setn "SEED", seed
    IF UX_preset_save%("planet.txt", called) = 0 THEN BEEP
END SUB

SUB bring_back
    IF UX_preset_load%("planet.txt") THEN seed = UX_num#("SEED")
END SUB'''


def bas(n, theme='', scale=0, embed=False, typo=False, wrong=''):
    """The program of film 14.n. theme / scale = the line film 10 adds; embed = film 11's; typo = a name typed wrong; wrong = a file name that is not there."""
    r = ["' PLANET.BAS", TOP, 'DIM SHARED pic AS LONG, seed AS LONG, form AS LONG' if n >= 5 else 'DIM SHARED form AS LONG', '', 'SCREEN _NEWIMAGE(960, 480, 32)', '_TITLE "PLANET MAKER"']
    if n >= 5: r += ['pic = _NEWIMAGE(160, 120, 32): seed = 7']
    if theme: r += [f'IF UX_theme%("{theme}") = 0 THEN PRINT UX_LAST_ERROR']
    if scale: r += [f'UX_set_scale {scale}']
    if embed: r += ["$EMBED:'./planet.html','planet'", "$EMBED:'./name.html','name'", 'form = UX_load_string%(_EMBEDDED$("planet"))']
    else: r += [f'form = UX_load%("{wrong or "planet.html"}")']
    r += ['IF form = 0 THEN PRINT UX_LAST_ERROR: END', 'UX_place 640, 0: UX_size 320, 480', ''] + loop(n) + ['UX_shutdown', 'SYSTEM', '']
    if n >= 5: r += draw(n).split('\n') + ['']
    if n >= 9: r += KEEP.split('\n') + ['']
    t = '\n'.join(r + END.split('\n')) + '\n'
    if embed:  # (UX_run% wants a file: the question's form goes to the folder for such things)
        t = t.replace('answer = UX_run%("name.html")', '_WRITEFILE _DIR$("TEMP") + "name.html", _EMBEDDED$("name")\n    answer = UX_run%(_DIR$("TEMP") + "name.html")')
    if typo: t = t.replace('UX_num#("STARS")', 'UX_num#("STRAS")')
    return t


def html(n, accent='#ffb43c'):
    """planet.html in film 14.n."""
    if n == 4:
        return '''<form id="PLANET" title="PLANET MAKER">
  <h1>PLANET MAKER</h1>
  <p>A new world in every window.</p>
  <button name="ANOTHER">ANOTHER PLANET</button>
</form>
'''
    tidy = n >= 7
    css = f'''  <style>
    body {{ --ux-accent: {accent}; --ux-accent-fg: #241a2c; padding: 14px; }}
    .row {{ display: flex; gap: 10px; align-items: center; margin-bottom: 12px; }}
    .row > label {{ flex: 0 0 64px; }}
    .row > input[type=range] {{ flex: 1; }}
    .row > output {{ flex: 0 0 32px; text-align: right; }}
  </style>
''' if tidy and accent else '''  <style>
    body { padding: 14px; }
    .row { display: flex; gap: 10px; align-items: center; margin-bottom: 12px; }
    .row > label { flex: 0 0 64px; }
    .row > input[type=range] { flex: 1; }
    .row > output { flex: 0 0 32px; text-align: right; }
  </style>
''' if tidy else ''
    a, b = ('<div class="row">', '</div>') if tidy else ('<p>', '</p>')
    lab = (lambda t: f'<label>{t}</label>') if tidy else (lambda t: t + ' ')
    out = (lambda t: f'<output>{{{t}}}</output>') if tidy else (lambda t: f' {{{t}}}')
    s = lambda t, lo, hi, v: f'  {a}{lab(t)}<input type="range" name="{t}" min="{lo}" max="{hi}" value="{v}">{out(t)}{b}\n'
    c = lambda t, v: f'  {a}{lab(t)}<input type="color" name="{t}" value="{v}">{b}\n'
    r = '<form id="PLANET" title="PLANET MAKER">\n' + css + '  <h1>PLANET MAKER</h1>\n' + s('SIZE', 15, 50, 36)
    if n >= 7: r += s('LAND', 0, 100, 48)
    r += s('STARS', 0, 200, 90) + c('SEA', '#2f6fb0') + c('GROUND', '#7fae4a')
    if n >= 8:
        r += f'  {a}<label>RING</label><input type="checkbox" name="RING">{b}\n'
        r += '  <div class="row" show-if="RING"><label>WIDTH</label><input type="range" name="RINGW" min="1" max="12" value="6"><output>{RINGW}</output></div>\n'
        r += '''  <div class="row"><button on-click="SEA = '#2f6fb0': GROUND = '#7fae4a': LAND = 48">EARTH</button>
    <button on-click="SEA = '#a8452c': GROUND = '#d08850': LAND = 60">MARS</button>
    <button on-click="SEA = '#8cc8e8': GROUND = '#ffffff': LAND = 70">ICE</button>
    <button action="reset">RESET</button></div>\n'''
    if n >= 6: r += f'  {a}<button name="ANOTHER">ANOTHER PLANET</button>{"" if tidy else " "}<button name="SAVE">SAVE PICTURE</button>{b}\n'
    if n >= 9:
        r += '  <div class="row"><button name="KEEP">KEEP IT ...</button><button name="BACK">BRING IT BACK</button></div>\n'
        r += '  <p show-if="PLANETNAME <> \'\'">THIS IS {PLANETNAME}</p>\n'
        r += '  <input type="hidden" name="PLANETNAME" value=""><input type="hidden" name="SEED" value="7">\n'
    return r + '</form>\n'


NAME = '''<form id="NAME" title="KEEP THIS PLANET">
  <style> form { width: 280px; padding: 12px; } .row { display: flex; gap: 8px; margin-top: 12px; } </style>
  <p>WHAT IS IT CALLED?</p>
  <input type="text" name="CALLED" value="">
  <div class="row"><button action="cancel">CANCEL</button><button action="submit" class="primary">OK</button></div>
</form>
'''

lib = lambda p: open(os.path.join(UX, p), encoding='latin-1').read()
# what the films start: NAME -> (the source, its files, the folder its includes are in: '' = the library beside it, as a user has it)
PROGS = {
    'p04': (lambda: bas(4), {'planet.html': html(4)}, ''), 'p04x': (lambda: bas(4, wrong='plant.html'), {'planet.html': html(4)}, ''),
    'p05': (lambda: bas(5), {'planet.html': html(5)}, ''), 'p06': (lambda: bas(6), {'planet.html': html(6)}, ''),
    'p07': (lambda: bas(7), {'planet.html': html(7, '')}, ''), 'p08': (lambda: bas(8), {'planet.html': html(8, '')}, ''),
    'p09': (lambda: bas(9), {'planet.html': html(9, ''), 'name.html': NAME}, ''),
    'p11x': (lambda: bas(9, typo=True), {'planet.html': html(9), 'name.html': NAME}, ''),
    'example': (lambda: lib('UX-EXAMPLE.BAS'), {}, '.'), 'slider': (lambda: lib('SAMPLES/CONTROLS/SLIDER.BAS'), {}, 'SAMPLES/CONTROLS'),
    'mine': (lambda: re.sub(r'CASE UX_EV_CHANGE: .*', 'CASE UX_EV_CHANGE: say "ENGINE AT" + STR$(UX_num#(UX_EVENT.target)) + " PERCENT"', lib('SAMPLES/CONTROLS/SLIDER.BAS')), {}, 'SAMPLES/CONTROLS'),
    'demo': (lambda: lib('SAMPLES/DEMO.BAS'), {}, 'SAMPLES'), 'viewer': (lambda: lib('SAMPLES/APP/VIEWER.BAS'), {}, 'SAMPLES/APP'),
    'sandbox': (lambda: lib('UX-SANDBOX.BAS'), {}, '.'),
}
for _t in ('light', 'c64', 'amber', 'contrast'): PROGS['p10' + _t] = ((lambda t: lambda: bas(9, theme=t))(_t), {'planet.html': html(9, ''), 'name.html': NAME}, '')
PROGS['p10big'] = (lambda: bas(9, scale=1.5), {'planet.html': html(9), 'name.html': NAME}, '')
PROGS['p11'] = (lambda: bas(9, embed=True), {'planet.html': html(9), 'name.html': NAME}, '')


def for_film(src, where):
    """The same program, for a film: absolute includes, a window that stretches, and FILM_note once a frame."""
    def inc(m):
        p = m.group(1)
        return "'$INCLUDE:'" + (os.path.join(os.path.dirname(os.path.dirname(UX)), p) if p.startswith('QB64_GJ_LIB/') else os.path.normpath(os.path.join(UX, where, p))) + "'"
    t = re.sub(r"'\$INCLUDE:'([^']+)'", inc, src)
    if '$RESIZE:ON' not in t: t = '$RESIZE:STRETCH\n' + t
    assert '_LIMIT 60' in t
    t = t.replace('_LIMIT 60', 'FILM_note: _LIMIT 60', 1); first = t.index("'$INCLUDE:", t.index('SYSTEM'))
    return t[:first] + NOTE.lstrip() + '\n' + t[first:]


def build(names):
    for n in names or PROGS:
        src, files, where = PROGS[n]; t = for_film(src(), where); d = os.path.join(MADE, n); os.makedirs(d, exist_ok=True)
        key = hashlib.sha1((t + repr(files) + str(os.path.getmtime(UX + '/UX.BM'))).encode()).hexdigest(); mark = d + '/made'
        for f, c in files.items(): open(os.path.join(d, f), 'w').write(c)
        if os.path.exists(mark) and open(mark).read() == key and os.path.exists(d + '/prog'): print(n, 'is there'); continue
        open(d + '/prog.bas', 'w', encoding='latin-1').write(t)
        p = subprocess.run([QB64PE, '-w', '-x', '-m', '-f:MaxCompilerProcesses=2', '-o', d + '/prog', d + '/prog.bas'], cwd=d, capture_output=True, text=True)
        bad = [l for l in p.stdout.split('\n') if 'nused variable' in l]
        print(n, 'exit', p.returncode, *bad)
        if p.returncode or not os.path.exists(d + '/prog'): print(p.stdout[-1500:], p.stderr[-800:]); continue
        open(mark, 'w').write(key)


def said():
    """said.json: what the commands of film 14.02 say, from a fresh clone that is built and compiled for it (some minutes)."""
    import json, shutil, time
    d = os.path.join(MADE, 'clone'); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    run = lambda *a, at: (lambda p: (p.stdout + p.stderr).replace(d, '/home/you').rstrip().split('\n'))(subprocess.run(a, cwd=at, capture_output=True, text=True))
    run('git', 'clone', '-q', '--depth', '1', 'https://github.com/grymmjack/QB64_GJ_LIB', at=d); u = d + '/QB64_GJ_LIB/UX'
    make = lambda: [l for l in run(QB64PE, '-x', '-m', '-o', u + '/ux-example', 'UX-EXAMPLE.BAS', at=u) if l.strip()]
    r = dict(missing=make()); t0 = time.time(); r['build'] = run('native/build.sh', at=u); r['seconds'] = round(time.time() - t0); r['compile'] = make(); r['there'] = os.path.exists(u + '/ux-example')
    json.dump(r, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'said.json'), 'w'), indent=1); print(json.dumps(r, indent=1))


if __name__ == '__main__':
    if sys.argv[1:2] == ['build']: build(sys.argv[2:])
    elif sys.argv[1:2] == ['said']: said()
    elif sys.argv[1:2] == ['show']: print(bas(int(sys.argv[2])), html(int(sys.argv[2])), sep='\n')
    else: sys.exit(__doc__)
