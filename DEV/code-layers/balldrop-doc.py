#!/usr/bin/env python3
"""The EVERY CONTROL tables of SAMPLES/CODE-LAYERS/BALLDROP.md, made from BALLDROP.html
(label, name, default, range, hint).   balldrop-doc.py [--check]   exit 1 if out of date"""
import html, pathlib, re, sys
D = pathlib.Path(__file__).resolve().parents[2] / 'SAMPLES' / 'CODE-LAYERS'
h = re.sub(r'<!--.*?-->', '', (D / 'BALLDROP.html').read_text(), flags=re.S)
A = lambda t, n: (re.search(rf'\b{n}="([^"]*)"', t) or [0, ''])[1]
esc = lambda s: html.unescape(s).replace('|', '\\|')
def sentence(t):  # the hints are in capitals: back to a sentence, the words that are names kept
    t = re.sub(r'(^|[.:?] )([a-z])', lambda m: m[1] + m[2].upper(), t.lower())
    return re.sub(r'\b(svg|qb64pe|vga|x-sheet|clock|trace|text|outline|\.wav|\.show|ctrl|fps)\b', lambda m: m[1].upper() if m[1][0] != '.' else m[1], t)
out = []; heroes = False; label = status = ''
for m in re.finditer(r'<tab label="([^"]*)"|<summary>([^<]*)</summary>|(<div class="row[^>]*>)|<label[^>]*>(?!<)([^<]*)</label>|<label class="check">(<input[^>]*>) ?([^<]*)</label>|<p class="hint">([^<]*)</p>|(<input [^>]*>)|(<textarea [^>]*>)|<select ([^>]*)>(.*?)</select>', h, re.S):
    tab, summ, row, lab, chk, chkl, hint, inp, area, sa, opts = m.groups()
    if tab: out += ['', f'### {tab}']; head = tab
    if tab or summ:
        heroes = bool(summ and re.match(r'HERO [234]', summ)); label = ''
        if not heroes:
            if summ: out += ['', '**' + summ.replace('HERO 1', 'HERO 1** (and HERO 2, 3, 4: `H2...`, `H3...`, `H4...`)' ) + ('' if 'HERO' in summ else '**')]
            out += ['', '| Control | Name | Starts at | | |', '|---------|------|-----------|-|-|']
    if heroes: continue
    if row: status = A(row, 'status'); label = ''
    if lab: label = lab
    if hint: label = hint
    t = chk or inp or area
    if not t and sa is None: continue
    n = A(t or sa, 'name'); ty = A(t, 'type') if t else 'select'
    if sa is not None:
        o = re.findall(r'<option value="([^"]*)"( selected)?>([^<]*)', opts); many = 'multiple' in sa
        val = 'all' if many else next(v for v, s, _ in o if s); rng = ' '.join(f'`{v}`' for v, _, _ in o); key = not many
    elif area: val, rng, key, status = '', '', False, A(t, 'status')
    elif ty == 'checkbox': val, rng, key, label = 'on' if ' checked' in t else 'off', '', True, chkl
    elif ty in ('range', 'number'): val, rng, key = A(t, 'value'), f"{A(t, 'min')} to {A(t, 'max')}", n != 'SEED'
    else: val, rng, key = A(t, 'value'), '', False
    out.append(f"| {esc(label or n)}{' ◆' if key else ''} | `{n}` | {('`' + esc(val) + '`') if val else ''} | {rng} | {sentence(esc(status))} |")
EMPTY = '| Control | Name | Starts at | | |\n|---------|------|-----------|-|-|\n\n'
f = D / 'BALLDROP.md'; s = f.read_text(); a = s.index('-->\n', s.index('<!-- CONTROLS')) + 4; b = s.index('<!-- END CONTROLS -->')
new = s[:a] + ('\n'.join(out) + '\n\n').replace(EMPTY, '') + s[b:]
if '--check' in sys.argv: sys.exit(0 if new == s else 'BALLDROP.md: run DEV/code-layers/balldrop-doc.py')
f.write_text(new)
