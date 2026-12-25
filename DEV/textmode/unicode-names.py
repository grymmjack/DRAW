#!/usr/bin/env python3
"""ASSETS/FONTS/UNIFONT/unicode-names.txt: the Unicode name of every character a TEXTMODE layer can show
(TOOLS/TM-USED, TXU_name$): "2588 FULL BLOCK" a line, for the pages of unifont-pages.py and CP437.
Needs a Python with Unicode 16 or later (3.14+): python3 DEV/textmode/unicode-names.py"""
import os, re, unicodedata
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, 'unifont-pages.py'), encoding='utf-8').read()
pages = [int(x, 16) for x in re.search(r'PAGES = \[(.*?)\]', src, re.S).group(1).replace('\n', '').split(',')]
assert int(unicodedata.unidata_version.split('.')[0]) >= 16, 'this Python knows Unicode ' + unicodedata.unidata_version
cps = {(p << 8) + i for p in pages for i in range(256)} | {ord(bytes([i]).decode('cp437')) for i in range(128, 256)}
cps |= {0x263A,0x263B,0x2665,0x2666,0x2663,0x2660,0x2022,0x25D8,0x25CB,0x25D9,0x2642,0x2640,0x266A,0x266B,0x263C,0x25BA,0x25C4,
        0x2195,0x203C,0xB6,0xA7,0x25AC,0x21A8,0x2191,0x2193,0x2192,0x2190,0x221F,0x2194,0x25B2,0x25BC,0x2302}
out = ['%04X %s' % (c, unicodedata.name(chr(c))) for c in sorted(cps) if unicodedata.name(chr(c), '')]
open(os.path.join(here, '../../ASSETS/FONTS/UNIFONT/unicode-names.txt'), 'w', encoding='ascii', newline='\n').write('\n'.join(out) + '\n')
print(len(out), 'names')
