#!/usr/bin/env python3
"""IGS pictures captured off a BBS, without the board around them:
   python3 DEV/samples/clean-capture.py FOLDER_OR_FILE [OUT]      OUT: SAMPLES/IGS/GUARDIAN (not in git)
In SyncTERM: Alt+C, CAPTURE WITH ANSI, open the picture, Alt+C to stop. Such a file also has the board's menu before
the picture and its [Hit a key] after it. Kept: from the first line that starts with G# to the last, every byte.
The captures stay as they are. A file with no G# line, or that seems cut off, is named."""
import pathlib, re, sys
src = pathlib.Path(sys.argv[1]); base = src if src.is_dir() else src.parent
out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path(__file__).resolve().parents[2] / "SAMPLES/IGS/GUARDIAN"
for f in sorted(src.rglob("*")) if src.is_dir() else [src]:
    if not f.is_file() or f.suffix.lower() not in (".ig", ".igs", ".cap", ".log", ".txt", ".ans"): continue
    b = f.read_bytes(); at = [m.start() for m in re.finditer(rb"(?m)^(?:\x1b[HE])*G#", b)]
    if not at: print("NO IGS IN IT", f); continue
    end = b.find(b"\n", at[-1]); cut = end < 0; c = b[at[0]:] if cut else b[at[0]:end + 1]
    o = out / f.relative_to(base).with_suffix(".IG"); o.parent.mkdir(parents=True, exist_ok=True); o.write_bytes(c)
    print(f"{len(b):7} -> {len(c):6}  {len(at):4} lines  {o.name}{'   NO END OF LINE: stopped too early?' if cut else ''}")
