#!/bin/bash
# =============================================================================
# utf8-ansi.sh - QA test: ANSI for terminals of today (INPUT/ANS-PARSE ANS_to_utf8$): a TEXTMODE
#   layer as .utf8ans - every CP437 character as its Unicode one, bright colours as 90 - 107, a reset
#   and a line feed a row, no SAUCE - and the same cells when it is opened again
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== UTF-8 ANSI ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
# a page: every character DOS art can hold, 16 colours on 16 (iCE), a full row
python3 - "$VX" <<'PY'
import sys
rows = [bytes([c for c in range(256)][i * 80:i * 80 + 80]).ljust(80, b' ') for i in range(4)]
cells = b''
for r, row in enumerate(rows):
    for c, ch in enumerate(row): cells += bytes([ch, 7])
for bg in range(16):
    for c in range(80): cells += bytes([65 + c % 26, (bg << 4) | (c % 16)])
cells += b'\xdb\x0c' * 80
sauce = b'\x1aSAUCE00' + b' ' * 83 + (0).to_bytes(4, 'little') + bytes([5, 40]) + b'\0' * 8 + bytes([0, 1]) + b'\0' * 22
open(sys.argv[1] + '/in.bin', 'wb').write(cells + sauce)
PY
vx_run a "$VX/in.bin" --export "$VX/a.utf8ans" --export "$VX/a.bin" --export "$VX/a.png"; is "$(vx_rc a)" 0 "it goes out"
python3 - "$VX" > "$VX/check.txt" <<'PY'
import re, sys
raw = open(sys.argv[1] + '/a.utf8ans', 'rb').read(); t = raw.decode('utf-8'); L = t.split('\n')
print('sauce' if b'SAUCE' in raw else 'no sauce'); print(len(L) - 1, 'lines')
plain = [re.sub(r'\x1b\[[0-9;]*m', '', l) for l in L[:-1]]; print('widest', max(map(len, plain)))
print('resets' if all(l.endswith('\x1b[0m') for l in L[:-1] if '\x1b' in l) else 'a line without a reset')
want = " ☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼"; print('symbols' if plain[0].startswith(want) else 'other: ' + plain[0][:32])
print('half blocks' if '█▄▌▐▀' in ''.join(plain) else 'no half blocks'); print('bright' if '\x1b[0;97;104m' in t or ';104m' in t else 'no 104')
print('controls' if re.search(r'[\x00-\x09\x0b-\x1a\x1c-\x1f]', t) else 'no controls')
PY
mapfile -t G < "$VX/check.txt"
is "${G[0]}" "no sauce" "no record"; is "${G[1]}" "21 lines" "a line feed a row"; is "${G[2]}" "widest 80" "80 columns"; is "${G[3]}" resets "every row resets"
is "${G[4]}" symbols "1 - 31 are symbols"; is "${G[5]}" "half blocks" "blocks"; is "${G[6]}" bright "bright backgrounds"; is "${G[7]}" "no controls" "nothing a terminal acts on"
vx_run b "$VX/a.utf8ans" --export "$VX/b.png"; is "$(vx_rc b)" 0 "opened again"
d="$(compare -metric AE "$VX/a.png" "$VX/b.png" null: 2>&1)"; [[ "${d%% *}" == 0 ]] && pass "it looks the same" || fail "it looks different: $d pixels ($(identify -format '%wx%h ' "$VX/a.png" "$VX/b.png"))"
vx_done
