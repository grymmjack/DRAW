#!/usr/bin/env python3
"""Checks SAMPLES/CODE-LAYERS/BALLDROP outside DRAW:  balldrop-check.py PROGRAM WORKDIR
PROGRAM = BALLDROP.draw.bas built as it is. Prints PASS / FAIL lines; exit 1 on a FAIL.
Used by QA/tests/balldrop-sample.sh."""
import hashlib, os, pathlib, re, struct, subprocess, sys, wave
from concurrent.futures import ThreadPoolExecutor
D = pathlib.Path(__file__).resolve().parents[2] / 'SAMPLES' / 'CODE-LAYERS'
BIN, WORK = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2]); bad = 0
def say(ok, t):
    global bad; bad += not ok; print(('PASS ' if ok else 'FAIL ') + t)
def draw(name, *a):
    o = f'{WORK}/{name}.png'; pathlib.Path(o).unlink(missing_ok=True)
    env = {k: v for k, v in os.environ.items() if not k.startswith('DRAW_')}
    r = subprocess.run([BIN, o, '320', '200', *a], capture_output=True, text=True, timeout=60, env=env)
    return r.returncode, r.stdout.strip(), (open(o, 'rb').read() if os.path.exists(o) else b'')
h = re.sub(r'<!--.*?-->', '', (D / 'BALLDROP.html').read_text(), flags=re.S); src = (D / 'BALLDROP.draw.bas').read_text()

# 1. the form's values and the program's defaults are the same
form, ends = {}, []
for m in re.finditer(r'<input ([^>]*)>', h):
    a = m[1]; n = re.search(r'name="(\w+)"', a)[1]; v = re.search(r'value="([^"]*)"', a)
    if 'type="checkbox"' in a: form[n] = '-1' if ' checked' in a else '0'; ends += [(n, x) for x in ('0', '-1') if n != 'WAVON']
    else: form[n] = v[1].replace('&quot;', '"')
    if 'min=' in a: ends += [(n, re.search(rf'\b{e}="([^"]*)"', a)[1]) for e in ('min', 'max')]
for m in re.finditer(r'<select ([^>]*)>(.*?)</select>', h, re.S):
    n = re.search(r'name="(\w+)"', m[1])[1]; form[n] = '|'.join(re.findall(r'value="([^"]*)" selected', m[2]))
    ends += [(n, v) for v in re.findall(r'value="([^"]*)"', m[2])]
for m in re.finditer(r'<textarea name="(\w+)"', h): form[m[1]] = ''
prog = {m[1]: m[2].strip('"') for m in re.finditer(r'(?:DRAW_NUM#|DRAW_IN\$|FormText\$)\("(\w+)", ("[^"]*"|-?[\d.]+)\)', src)}
prog.pop('FRAME', None)  # (DRAW's own)
for i in range(1, 5):
    prog.update({f'H{i}{k}': str(v) for k, v in dict(ON=0, KIND='WILLOW', AT=i * 2, EVERY=0, X=i * 20, Y=30, SIZE=50, INK='GOLD').items()})
def same(a, b):
    try: return a == b or float(a) == float(b)
    except (TypeError, ValueError): return False
off = [f'{k}: form {form.get(k)} program {prog.get(k)}' for k in sorted(set(form) | set(prog)) if not same(form.get(k), prog.get(k))]
say(not off, f'the form and the program agree on {len(form)} values' + ''.join('; ' + x for x in off))

# DRAW hands a program CLAY_VAR_MAX values at most, some 60 of them its own (128 once lost a third of this form's)
R = D.parents[1]; room = int(re.search(r'CLAY_VAR_MAX = (\d+)', (R / 'TOOLS/CODE-LAYER-RUN.BI').read_text())[1]) - 60
big = max((len(set(re.findall(r'\bname="(\w+)"', f.read_text(errors='replace')))), f.name) for d in ('SAMPLES/CODE-LAYERS', 'ASSETS/EFFECTS') for f in (R / d).rglob('*.html'))
say(big[0] <= room, f'the largest form ({big[1]}, {big[0]} values) fits in what DRAW hands over ({room})')

# 2. every control at its ends, every choice: a picture and no error
ends += [(n, '') for n in ('MESSAGE', 'YEAR', 'WORDS', 'ROUTINE')]
def one(j):
    i, (n, v) = j; c = 50 if n in ('ROUTINE', 'DRONEINK', 'DANCES', 'DETAIL', 'FLAP', 'DANCESPEED', 'DRONESIZE', 'DRONELEN', 'YEAR', 'ENDING') else 6
    a = [f'{n}={v}'] + ([] if n == 'CLOCK' else [f'CLOCK={c}']) + ([n[:2] + 'ON=-1'] if re.match(r'H\d', n) else [])
    rc, t, p = draw(f'e{i}', *a); pathlib.Path(f'{WORK}/e{i}.png').unlink(missing_ok=True)
    return None if rc == 0 and p else f'{a} {t}'
with ThreadPoolExecutor(4) as x: r = [e for e in x.map(one, enumerate(ends)) if e]
say(not r, f'{len(ends)} settings each draw a picture' + ''.join('; ' + e for e in r[:5]))

# 3. the same CLOCK is the same picture, another is not
a, b, c = draw('a', 'CLOCK=7'), draw('b', 'CLOCK=7'), draw('c', 'CLOCK=7.1')
say(a[2] == b[2] != b'' and a[2] != c[2], 'the same CLOCK draws the same picture, the next one another')

# 4. mistakes are named, with their line
for v, want in ((['SHOW=SCRIPT', 'SCRIPT=AT 0 PEONY\\nAT 1 PEONI'], 'SHOW LINE 2: WHAT IS PEONI?'), (['SHOW=SCRIPT', 'SCRIPT=AT 1 TO 3 STAR'], 'SHOW LINE 1: AT n TO m NEEDS EVERY s'),
                (['ROUTINE=LOGO BLORP'], 'ROUTINE: WHAT IS BLORP?'), (['LOGOFILE=/nowhere/x.svg'], 'LOGO FILE NOT FOUND: /nowhere/x.svg')):
    rc, t, p = draw('err', *v); say(rc == 1 and want in t and not p, f'"{want}"' + ('' if want in t else f' but got "{t}"'))

# 5. the shows and the logo files that ship; an SVG with groups, classes, arcs, a gradient
for f in sorted((D / 'BALLDROP-SHOWS').glob('*.show')):
    rc, t, p = draw('show', 'SHOW=SCRIPT', f'SHOWFILE={f}', 'CLOCK=9.5'); say(rc == 0 and bool(p), f'{f.name} {t}')
svg = f'{WORK}/t.svg'
open(svg, 'w').write('''<svg viewBox="0 0 100 100"><defs><linearGradient id="g"><stop stop-color="#00f"/></linearGradient></defs><style>.r{fill:#F00}</style><rect width="100" height="100" fill="#222"/>
<path class="r" d="M10 30a20 20 0 0140 0 20,20 0 01 40 0q0 30-40 60Q10 60 10 30z"/><g transform="translate(50 50) rotate(45)"><circle r="8" fill="url(#g)"/></g></svg>''')
A = ['PART=FIREWORKS', 'SHOW=SCRIPT', 'ENDING=NONE', 'CLOCK=.6', 'PAL=TRUE', f'LOGOFILE={svg}']
rc, t, p = draw('svg', *A, 'SCRIPT=AT 0 LOGO X 50 Y 45 SIZE 80'); say(rc == 0 and len(p) > 2000, f'an SVG becomes a shell {t}')
rc, t, _ = draw('svg3', *A, 'SCRIPT=AT 0 SHAPE 3'); say('SHAPE IS 1 TO 2' in t, 'it has two shapes: the background is left out')
open(svg, 'w').write('<svg><text>HI</text></svg>'); rc, t, _ = draw('svg4', f'LOGOFILE={svg}'); say('NO SHAPES IN THE LOGO' in t, 'an SVG with only text says so')

# 6. the soundtrack: the booms are where the shells open
w = f'{WORK}/t.wav'; quiet = [f'{k}=0' for k in 'RATE PRERATE SALVO FINALERATE WORDSEVERY VWHISTLE VCROWD VMUSIC VTICK VBELL VCRACKLE'.split()]
r = subprocess.run([BIN, '--wav', w, '-1', '12', 'ENDING=NONE', *quiet, 'H1ON=-1', 'H1KIND=PEONY', 'H1AT=2', 'H2ON=-1', 'H2AT=5.5', 'H3ON=-1', 'H3KIND=RING', 'H3AT=9'], capture_output=True, text=True, timeout=60)
f = wave.open(w); s = struct.unpack(f'<{f.getnframes() * 2}h', f.readframes(f.getnframes()))[::2]; n = f.getframerate() // 100
lv = [max(map(abs, s[i:i + n])) for i in range(0, len(s) - n, n)]; at = []; last = -99
for i in range(2, len(lv)):
    if lv[i] > 1500 and lv[i] > 4 * lv[i - 2] and i - last > 60: at.append(i / 100 - 1); last = i
say(len(at) == 3 and all(abs(x - y) < .03 for x, y in zip(at, (2, 5.5, 9))), f'booms at {at}, the shells open at 2, 5.5 and 9')
sys.exit(bad > 0)
