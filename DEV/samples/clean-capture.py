#!/usr/bin/env python3
"""IGS pictures captured off a BBS, without the board around them:
   python3 DEV/samples/clean-capture.py FOLDER_OR_FILE [OUT]      OUT: SAMPLES/IGS/GUARDIAN (not in git)
In SyncTERM: Alt+C, CAPTURE WITH ANSI, open the picture, Alt+C to stop. Such a file also has the board's menu before
the picture and its [Hit a key] after it. Kept: everything between the board's "(Q)uit: N" and its "[Hit a key]" - a command can go on in a line
without G# (the line before ends with _), and a picture can print plain text. Without those two: first G# to last.
The captures stay as they are. A file with no G# line, or that seems cut off, is named."""
import pathlib, re, sys
src = pathlib.Path(sys.argv[1]); base = src if src.is_dir() else src.parent
out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path(__file__).resolve().parents[2] / "SAMPLES/IGS/GUARDIAN"
for f in sorted(src.rglob("*")) if src.is_dir() else [src]:
    if not f.is_file() or f.suffix.lower() not in (".ig", ".igs", ".cap", ".log", ".txt", ".ans"): continue
    b = f.read_bytes(); at = [m.start() for m in re.finditer(rb"(?m)^(?:\x1b[HE])*G#", b)]
    if not at: print("NO IGS IN IT", f); continue
    ask = list(re.finditer(rb"\(Q\)uit:[^\r\n]*[\r\n]+", b[:at[0]])); start = ask[-1].end() if ask else at[0]
    hit = b.find(b"[Hit a key]", at[-1])
    if hit >= 0: end = hit
    else:
        end = b.find(b"\n", at[-1]) + 1
        while end and re.search(rb"_\r?\n$", b[:end]): end = b.find(b"\n", end) + 1
    cut = end <= 0; c = b[start:] if cut else b[start:end].rstrip(b"\r\n") + b"\r\n"
    o = out / f.relative_to(base).with_suffix(".IG"); o.parent.mkdir(parents=True, exist_ok=True); o.write_bytes(c)
    print(f"{len(b):7} -> {len(c):6}  {len(at):4} lines  {o.name}{'   NO END OF LINE: stopped too early?' if cut else ''}")
