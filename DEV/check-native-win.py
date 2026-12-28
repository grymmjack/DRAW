#!/usr/bin/env python3
"""Names and types in native/*.h that compile on Linux / macOS and break on Windows.

[Windows] windows.h #defines near, far, FAR, IN, OUT, small, interface ... (a variable of that name vanishes), has
global types DOUBLE, RECT ... (ambiguous after a "using namespace"),
and long is 32 bits: 1L << 40 is not a big number there. make runs this: exit 1 on a hit.
--fix-names renames near / far (code only, comments and strings kept)."""
import re, sys
from pathlib import Path

NATIVE = Path(__file__).resolve().parent.parent / "native"
VENDORED = {"stb_truetype.h"}
# comments and literals are matched first, so a word inside one is never a hit
TOKEN = re.compile(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])+\'|'
                   r'(?P<name>\b(?:near|far|NEAR|FAR|small|hyper|interface|cdecl|pascal|PASCAL|CDECL|CONST|IN|OUT|OPTIONAL|DOUBLE|FLOAT|POINT|SIZE|RECT|ATOM)\b)|'
                   r'(?P<shift>\b1U?L\s*<<\s*(?:3[1-9]|[4-6]\d)\b)', re.S)

bad = 0
for f in sorted(NATIVE.glob("*.h")):
    if f.name in VENDORED:
        continue
    s = f.read_text(encoding="utf-8")
    if "--fix-names" in sys.argv:
        new = TOKEN.sub(lambda m: {"near": "near_", "far": "far_"}.get(m["name"], m[0]) if m["name"] else m[0], s)
        if new != s:
            f.write_text(new, encoding="utf-8")
            s = new
    for m in TOKEN.finditer(s):
        if m["name"] or m["shift"]:
            why = "windows.h has that name" if m["name"] else "long is 32 bits on Windows: use int64_t"
            print(f"native/{f.name}:{s.count(chr(10), 0, m.start()) + 1}: {m[0]} - {why}")
            bad += 1
sys.exit(1 if bad else 0)
