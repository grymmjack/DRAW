#!/usr/bin/env python3
"""IGS art (Atari ST, Instant Graphics and Sound) into SAMPLES/IGS:
   python3 DEV/samples/fetch-igs.py [FOLDER WITH THE ARCHIVES]     fetches what is missing, unpacks, writes the files
IGNITE01/ the first all-IGS artpack (2024); CLASSIC/ what came with the IGS programs, 1988 - 2025.
Other people's art: never committed (.gitignore), see SAMPLES/IGS/README.md. IG214.ARC needs unar."""
import hashlib, io, pathlib, re, shutil, subprocess, sys, tempfile, time, urllib.request, zipfile
OUT = pathlib.Path(__file__).resolve().parents[2] / "SAMPLES/IGS"
HERE = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else None
B = "https://breakintochat.com/files/graphics/igs/"
L = [("https://mistigris.org/packs/", "IGNITE01.ZIP", "IGNITE01")] + [(B, n, "CLASSIC") for n in (
    "IG101.zip IG210.zip IG211.zip IG212.zip IG214.ARC IG215.ZIP IG216.ZIP IG217.ZIP IG218D11.ZIP IG219D12.ZIP IG220D13.ZIP IG221D14.ZIP IGS_PRO6.ZIP IGX2220.ZIP IGSED25.ZIP").split()]
IG = re.compile(r"\.(igs?|ig[012])$", re.I); seen, n = set(), 0

def members(name, b):
    if name.upper().endswith(".ZIP"):
        z = zipfile.ZipFile(io.BytesIO(b))
        return [(i.filename, z.read(i)) for i in z.infolist() if not i.is_dir() and i.file_size < 1 << 20]
    if not shutil.which("unar"): print("no unar:", name, "is left out"); return []
    with tempfile.TemporaryDirectory() as t:
        p = pathlib.Path(t); (p / name).write_bytes(b)
        subprocess.run(["unar", "-q", "-o", t, str(p / name)], check=True)
        return [(str(f), f.read_bytes()) for f in sorted(p.rglob("*")) if f.is_file() and not f.is_symlink()]

for url, name, to in L:
    f = HERE and HERE / name
    if f and f.exists(): b = f.read_bytes()
    else:
        time.sleep(.5); b = urllib.request.urlopen(urllib.request.Request(url + name, headers={"User-Agent": "sample-art-fetch/1.0"}), timeout=90).read()
    for path, d in members(name, b):
        base = path.replace("\\", "/").split("/")[-1].upper(); h = hashlib.md5(d).digest()
        if "__MACOSX" in path or not IG.search(base) or h in seen: continue
        seen.add(h); o = OUT / to / base; o.parent.mkdir(parents=True, exist_ok=True)
        if o.exists() and o.read_bytes() != d: o = o.with_name(re.sub(r"(?=\.[^.]+$)", "-" + re.sub(r"\W|ZIP|ARC|IGS?_?", "", name.upper())[:4], base)) # (another version of it)
        o.write_bytes(d); n += 1
print(n, "files in", OUT)
