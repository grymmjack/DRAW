#!/usr/bin/env python3
"""Factory presets for code-layer samples: build them from a spec, render them to look at.

    DEV/code-layers/presets.py build  [ID ...]   spec -> ASSETS/PRESETS/CODE-LAYERS/<ID>/<NAME>.uxp
    DEV/code-layers/presets.py render [ID ...]   every preset of ID run by its program -> a contact sheet
    DEV/code-layers/presets.py list               the specs and how many presets each has
    DEV/code-layers/presets.py check  [ID ...]   exit 1 if a shipped preset is not what build would write

An EFFECT ('$DRAW:EFFECT, ASSETS/EFFECTS) works the same way: its presets go to
ASSETS/PRESETS/EFFECTS/<ID> (DRAW seeds <data>/EFFECTS/PRESETS/<ID> from there), ID = its form
id, else its file name (CLOUDS.draw.bas -> CLOUDS). Its spec is preset-spec/EFFECTS/<ID>.txt
(an effect may share a name with a code layer: WEAVE, GRID), named EFFECTS/<ID> on the command line. render runs it on its own test picture,
or on the spec's  INPUT path/to/picture.png  (from the repo root).

A spec is DEV/code-layers/preset-spec/<ID>.txt (ID = the form id, the presets folder DRAW
uses: <data>/CODE-LAYERS/PRESETS/<ID>, seeded from ASSETS by LAYER PROPERTIES):

    SOURCE SAMPLES/CODE-LAYERS/RINGS.draw.bas      the code layer (its form gives the defaults)
    SIZE 320 200                                   optional: the render size (else '$DRAW:SIZE, else 320 200)
    NEON TUNNEL : SHAPE=SQUARE RINGS=30 PALETTE=NEON   ; a note for the file's first line
    OLD TOWN    : STYLE="OLD TOWN" TIME=NIGHT

Shared values (themes): DEFINE a name, use it as @NAME in a preset (values after it win);
INCLUDE reads another file of DEFINEs from preset-spec/ (call it .inc: only .txt are specs):

    INCLUDE UI-THEMES.inc
    DEFINE WIN95 : LOOK=BEVEL FACE=#C0C0C0 INK=#000000
    WIN95 CANCEL : @WIN95 LABEL=CANCEL

Each preset holds EVERY value of the form (the defaults, with the spec's changed), in the order
DRAW keeps them - LAYER PROPERTIES finds "the preset the values are now" by comparing lines.
A value is written as the form holds it (a textarea's line breaks as \\n).

Needs DEV/code-layers/form-values (built from form-values.bas) and qb64pe for render.
"""
import os, re, shlex, subprocess, sys, shutil, hashlib

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
SPEC_DIR = os.path.join(ROOT, 'DEV', 'code-layers', 'preset-spec')
OUT_DIR = os.path.join(ROOT, 'ASSETS', 'PRESETS', 'CODE-LAYERS')
FX_OUT_DIR = os.path.join(ROOT, 'ASSETS', 'PRESETS', 'EFFECTS')
FORM_VALUES = os.path.join(ROOT, 'DEV', 'code-layers', 'form-values')
QB64 = os.environ.get('QB64PE', os.path.expanduser('~/git/qb64pe/qb64pe'))
WORK = os.environ.get('PRESETS_WORK', '/tmp/draw-presets')
FONT = subprocess.run(['fc-match', '-f', '%{file}', 'DejaVu Sans'], capture_output=True, text=True).stdout or 'Helvetica'


def is_effect(src):
    return re.search(r"^'\$DRAW:EFFECT\b", open(src).read(), re.M | re.I) is not None


def out_dir(src):
    return FX_OUT_DIR if is_effect(src) else OUT_DIR


SPEC_INPUT = {}  # spec id -> its INPUT picture (effects)


def read_spec(sid):
    src, size, presets, defs = None, None, [], {}

    def values(rest, where):
        vals = {}
        for tok in shlex.split(rest):
            if tok.startswith('@'):
                if tok[1:].upper() not in defs:
                    sys.exit(f'{where}: no DEFINE {tok[1:]}')
                vals.update(defs[tok[1:].upper()])
                continue
            k, eq, v = tok.partition('=')
            if not eq:
                sys.exit(f'{where}: {tok!r} is not KEY=VALUE')
            vals[k.upper()] = v
        return vals

    def read(fn):
        nonlocal src, size
        for n, ln in enumerate(open(os.path.join(SPEC_DIR, fn)), 1):
            ln = ln.rstrip('\n')
            where = f'{fn}:{n}'
            if not ln.strip() or ln.lstrip().startswith('#'):
                continue
            if ln.startswith('SOURCE '):
                src = os.path.join(ROOT, ln[7:].strip())
            elif ln.startswith('SIZE '):
                size = tuple(int(x) for x in ln[5:].split())
            elif ln.startswith('INPUT '):
                SPEC_INPUT[sid] = os.path.join(ROOT, ln[6:].strip())
            elif ln.startswith('INCLUDE '):
                read(ln[8:].strip())
            elif ln.startswith('DEFINE '):
                name, _, rest = ln[7:].partition(':')
                if ' ; ' in rest:
                    rest = rest.split(' ; ', 1)[0]
                defs[name.strip().upper()] = values(rest, where)
            else:
                note = ''
                if ' ; ' in ln:
                    ln, note = ln.split(' ; ', 1)
                name, _, rest = ln.partition(':')
                name = name.strip()
                if not name or not _:
                    sys.exit(f'{where}: want NAME : KEY=VALUE ...')
                presets.append((name, values(rest, where), note.strip()))

    read(sid + '.txt')
    if not src:
        sys.exit(f'{sid}.txt: no SOURCE line')
    return src, size, presets


def form_defaults(src):
    r = subprocess.run([FORM_VALUES, src], capture_output=True, text=True, timeout=60)
    lines = r.stdout.splitlines()
    if r.returncode or not lines or not lines[0].startswith('# FORM '):
        sys.exit(f'form-values {src}: {r.stdout.strip()} {r.stderr.strip()}')
    fid = lines[0][7:].strip()
    vals = []
    for l in lines[1:]:
        if '=' in l:
            k, _, v = l.partition('=')
            vals.append((k, v))
    return fid, vals


def specs(args):
    if args:
        return args
    fx = os.path.join(SPEC_DIR, 'EFFECTS')
    return sorted(f[:-4] for f in os.listdir(SPEC_DIR) if f.endswith('.txt')) + \
        (sorted('EFFECTS/' + f[:-4] for f in os.listdir(fx) if f.endswith('.txt')) if os.path.isdir(fx) else [])


def base(sid):
    """The form id of spec SID (EFFECTS/WEAVE -> WEAVE)."""
    return sid.split('/')[-1]


def expected(sid):
    """The files build writes for spec SID: {file name: text}."""
    src, _, presets = read_spec(sid)
    fid, dflt = form_defaults(src)
    if fid != base(sid):
        sys.exit(f'{sid}.txt: the form id of {src} is {fid}')
    keys = [k for k, _ in dflt]
    files = {}
    for name, vals, note in presets:
        bad = [k for k in vals if k not in keys]
        if bad:
            sys.exit(f'{sid} / {name}: no such value {bad} (the form has {keys})')
        t = f'; DRAW factory preset - {base(sid)}: {name}' + (f' - {note}' if note else '') + '\n'
        for k, v in dflt:
            t += f'{k}={vals.get(k, v)}\n'
        files[name + '.uxp'] = t
    return files


def build(ids):
    for sid in specs(ids):
        files = expected(sid)
        d = os.path.join(out_dir(read_spec(sid)[0]), base(sid))
        os.makedirs(d, exist_ok=True)
        for old in os.listdir(d):
            if old.endswith('.uxp'):
                os.remove(os.path.join(d, old))
        for fn, t in files.items():
            with open(os.path.join(d, fn), 'w') as fh:
                fh.write(t)
        print(f'{sid}: {len(files)} presets -> {os.path.relpath(d, ROOT)}')


def check(ids):
    """The shipped presets = what build would write now (a form changed since? a spec?)."""
    bad = 0
    for sid in specs(ids):
        want = expected(sid)
        d = os.path.join(out_dir(read_spec(sid)[0]), base(sid))
        have = {f: open(os.path.join(d, f)).read() for f in os.listdir(d) if f.endswith('.uxp')} if os.path.isdir(d) else {}
        diff = sorted(f for f in set(want) | set(have) if want.get(f) != have.get(f))
        if diff:
            bad += 1
            print(f'{sid}: STALE {diff[:4]}{" ..." if len(diff) > 4 else ""} - run: presets.py build {sid}')
        else:
            print(f'{sid}: {len(want)} presets, up to date')
    if not ids:
        all_ids = specs([])
        orphans = sorted(set(os.listdir(OUT_DIR)) - {i for i in all_ids if '/' not in i})
        if os.path.isdir(FX_OUT_DIR):
            orphans += sorted('EFFECTS/' + o for o in set(os.listdir(FX_OUT_DIR)) - {base(i) for i in all_ids if '/' in i})
        for o in orphans:
            bad += 1
            print(f'{o}: a presets folder with no spec in preset-spec/')
    sys.exit(1 if bad else 0)


def unesc(v):
    return v.replace('\\n', '\n')


def binary(src):
    os.makedirs(os.path.join(WORK, 'bin'), exist_ok=True)
    h = hashlib.md5(open(src, 'rb').read()).hexdigest()[:10]
    exe = os.path.join(WORK, 'bin', os.path.basename(src).split('.')[0] + '-' + h)
    if not os.path.exists(exe):
        r = subprocess.run([QB64, '-x', '-w', '-o', exe, src], capture_output=True, text=True, cwd=os.path.dirname(src), timeout=900)
        if not os.path.exists(exe):
            sys.exit(f'compile {src} failed:\n{r.stdout[-2000:]}')
    return exe


def render(ids):
    for sid in specs(ids):
        src, size, presets = read_spec(sid)
        if not size:
            m = re.search(r"^'\$DRAW:SIZE\s+(\d+)\s+(\d+)", open(src).read(), re.M)
            size = (int(m.group(1)), int(m.group(2))) if m else (320, 200)
        fid, dflt = form_defaults(src)
        exe = binary(src)
        fx = is_effect(src)
        od = os.path.join(WORK, sid)
        shutil.rmtree(od, ignore_errors=True)
        os.makedirs(od)
        tiles = []
        for i, (name, vals, _) in enumerate([('(FORM DEFAULTS)', {}, '')] + presets):
            env = {k: v for k, v in os.environ.items() if not k.startswith('DRAW_')}
            for k, v in dflt:
                env['DRAW_' + k] = unesc(vals.get(k, v))
            out = os.path.join(od, f'{i:02d}.png')
            # what DRAW itself sets (samples find DRAW's fonts by D_PN)
            env.update({'DRAW_OUTPUT': out, 'DRAW_FRAME': '0', 'DRAW_FRAMES': '1',
                        'DRAW_DO_CW': str(size[0]), 'DRAW_DO_CH': str(size[1]),
                        'DRAW_S_FQPN': src, 'DRAW_S_PN': os.path.dirname(src) + '/',
                        'DRAW_S_FN': os.path.basename(src), 'DRAW_D_PN': ROOT + '/',
                        'DRAW_D_FN': 'DRAW.run', 'DRAW_D_FQPN': os.path.join(ROOT, 'DRAW.run'),
                        'DRAW_DL_NAME': name, 'DRAW_DO_NUMLAY': '1', 'DRAW_DL_ZINDEX': '1',
                        'DRAW_DL_VIS': '1', 'DRAW_DL_OPAC': '1', 'DRAW_DO_ZOOM': '1'})
            if fx:  # an effect: its INPUT (else its own test picture), the full run
                env['DRAW_PREVIEW'] = '0'
                for k in ('DRAW_DO_CW', 'DRAW_DO_CH'):
                    del env[k]
                if sid in SPEC_INPUT:
                    env['DRAW_INPUT'] = SPEC_INPUT[sid]
            try:
                subprocess.run([exe, out, str(size[0]), str(size[1])], env=env, cwd=os.path.dirname(src),
                               capture_output=True, timeout=60)
            except subprocess.TimeoutExpired:
                print(f'  {name}: timed out')
            if os.path.exists(out):
                tiles += ['-label', name, out]
            else:
                print(f'  {name}: no picture')
        sheet = os.path.join(WORK, sid + '-sheet.png')
        os.makedirs(os.path.dirname(sheet), exist_ok=True)
        subprocess.run(['montage', '-background', '#202020', '-fill', 'white', '-font', FONT, '-pointsize', '11',
                        *tiles, '-geometry', '+4+4', '-tile', '4x', sheet], check=True)
        print(f'{sid}: {len(presets)} presets -> {sheet}')


def lst():
    for sid in specs([]):
        _, _, p = read_spec(sid)
        print(f'{sid}: {len(p)}')


if __name__ == '__main__':
    if len(sys.argv) < 2 or sys.argv[1] not in ('build', 'render', 'list', 'check'):
        sys.exit(__doc__)
    {'build': build, 'render': render, 'check': check, 'list': lambda a: lst()}[sys.argv[1]](sys.argv[2:])
