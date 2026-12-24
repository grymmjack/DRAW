#!/bin/bash
# =============================================================================
# qb-bsave.sh — QA test: QuickBASIC BSAVE files in and out (TOOLS/QB-GFX, QB-GFX-IO,
# PLANS/QB-HERITAGE.md stage 1). The files are written and read by a decoder of its own
# (qb.py below, from the hardware's memory layout), not by DRAW's.
#   1. --export .bsv: 320x200 = SCREEN 13 + its .pal, 640x480 = SCREEN 12 plane files,
#      --export-set SCREEN=7 on 320x200, SCREEN=1 (fixed colours, by nearest)
#   2. opening them (any name: the bytes decide): SCREEN 13, planar from one of the four
#      files, SCREEN 1, SCREEN 2, a lone plane = SCREEN 11 - every pixel right
#   3. a text page in -> TEXTMODE layer -> .bsv out: byte for byte the same page
#   4. LOADER=1 writes NAME-load.bas; an existing .bas of the user's is kept, and so is
#      a .pal that is another kind of file (the export says so)
#   5. too many colours / a size no SCREEN has: refused with the reason, no file
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== QuickBASIC BSAVE: SCREEN pictures and text pages, in and out ==="

TC="$(mktemp -d /tmp/draw-qa-qbsave-XXXXXX)"
mkdir -p "$TC/home"

cat > "$TC/qb.py" <<'PY'
import sys, zlib, struct
def png(path, rows, pal):
    def ck(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    h, w = len(rows), len(rows[0])
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + ck(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 3, 0, 0, 0))
        + ck(b"PLTE", bytes(c for p in pal for c in p)) + ck(b"IDAT", zlib.compress(b"".join(b"\0" + bytes(r) for r in rows))) + ck(b"IEND", b""))
def unpng(path):  # 8-bit RGB / RGBA / palette, every filter
    d = open(path, "rb").read(); p = 8; z = b""; plte = b""
    while p < len(d):
        n, t = struct.unpack(">I4s", d[p:p+8]); b = d[p+8:p+8+n]; p += 12 + n
        if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", b[:10])
        elif t == b"PLTE": plte = b
        elif t == b"IDAT": z += b
    bpp = {2: 3, 6: 4, 3: 1}[ct]; raw = zlib.decompress(z); prev = bytearray(w * bpp); out = []; q = 0
    for y in range(h):
        f = raw[q]; ln = bytearray(raw[q+1:q+1+w*bpp]); q += 1 + w * bpp
        for i in range(len(ln)):
            a = ln[i-bpp] if i >= bpp else 0; b = prev[i]; c = prev[i-bpp] if i >= bpp else 0
            if f == 1: ln[i] = (ln[i] + a) & 255
            elif f == 2: ln[i] = (ln[i] + b) & 255
            elif f == 3: ln[i] = (ln[i] + (a + b) // 2) & 255
            elif f == 4:
                e = a + b - c; pa, pb, pc = abs(e-a), abs(e-b), abs(e-c)
                ln[i] = (ln[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out.append([tuple(ln[x*bpp:x*bpp+3]) if ct != 3 else tuple(plte[ln[x]*3:ln[x]*3+3]) for x in range(w)]); prev = ln
    return out
def bsave(path, seg, body): open(path, "wb").write(b"\xfd" + struct.pack("<HHH", seg, 0, len(body) & 65535) + body)
def bload(path, seg):
    d = open(path, "rb").read(); m, s, o, n = struct.unpack("<BHHH", d[:7])
    assert (m, s, o, n) == (0xfd, seg, 0, len(d) - 7), f"header {m:x} {s:x} {o} {n} for {len(d)} bytes"
    return d[7:]
up6 = lambda v: v * 4 + v // 16                       # a DAC level as 8 bits
near = lambda a, b: max(abs(i - j) for i, j in zip(a, b)) <= 3
pal16 = [(up6(i * 4), up6(63 - i * 4), up6((i * 23) % 64)) for i in range(16)]
pal256 = [(up6(i % 64), up6((i * 5) % 64), up6((255 - i) // 4)) for i in range(256)]
pix = lambda w, h, n: [[((x // 5) * 3 + (y // 4) * 7 + (x * y) // 97) % n for x in range(w)] for y in range(h)]
CGA = [(0, 0, 0), (85, 255, 255), (255, 85, 255), (255, 255, 255)]
def planes(rows): return [bytes(sum(((r[x+b] >> k) & 1) << (7 - b) for b in range(8)) for r in rows for x in range(0, len(r), 8)) for k in range(4)]
def cga(rows, bits):
    m = bytearray(16384); per = 8 // bits
    for y, r in enumerate(rows):
        for x, v in enumerate(r): m[(y & 1) * 8192 + (y >> 1) * 80 + x // per] |= v << (8 - bits - (x % per) * bits)
    return bytes(m)
def uncga(m): return [[(m[(y & 1) * 8192 + (y >> 1) * 80 + x // 4] >> (6 - (x % 4) * 2)) & 3 for x in range(320)] for y in range(200)]
def text():
    m = bytearray()
    for y in range(25):
        for x in range(80): m += bytes([[32, 65 + (x + y) % 26, 176 + (x * 3 + y) % 48][(x + y) % 3], ((x // 5 + y) % 8) * 16 + (x + y * 3) % 16])
    return bytes(m)
cmd, d = sys.argv[1:3]
if cmd == "make":
    png(f"{d}/p13.png", pix(320, 200, 256), pal256); png(f"{d}/p12.png", pix(640, 480, 16), pal16)
    png(f"{d}/p7.png", pix(320, 200, 16), pal16); png(f"{d}/p1.png", pix(320, 200, 4), [CGA[i] for i in (3, 1, 0, 2)])
    png(f"{d}/p0.png", pix(320, 200, 4), [(170, 85, 0), (0, 0, 0), (170, 0, 0), (0, 170, 0)])
    png(f"{d}/ega13.png", pix(320, 200, 4), [(0, 0, 0), (0, 0, 170), (85, 255, 85), (255, 0, 0)])
    png(f"{d}/odd.png", pix(100, 70, 16), pal16)
    bsave(f"{d}/pic.dat", 0xa000, bytes(v for r in pix(320, 200, 256) for v in r))
    open(f"{d}/pic.pal", "wb").write(bytes(v // 4 for p in pal256 for v in p))
    for n, b in zip(("blu", "grn", "red", "int"), planes(pix(640, 350, 16))): bsave(f"{d}/ega.{n}", 0xa000, b)
    bsave(f"{d}/cga1.pic", 0xb800, cga(pix(320, 200, 4), 2)); bsave(f"{d}/cga2.pic", 0xb800, cga([[1 if (x // 9 + y // 7) % 2 else 0 for x in range(640)] for y in range(200)], 1))
    bsave(f"{d}/mono.p11", 0xa000, planes([[(x // 20 + y // 16) % 2 for x in range(640)] for y in range(480)])[0]); bsave(f"{d}/page.scr", 0xb800, text())
elif cmd == "out":    # out DIR KIND: DRAW's file(s) against the picture they came from
    k = sys.argv[3]
    if k == "13":
        b = bload(f"{d}/o13.bsv", 0xa000); p = open(f"{d}/o13.pal", "rb").read(); assert len(b) == 64000 and len(p) == 768 and max(p) < 64
        want = [pal256[v] for r in pix(320, 200, 256) for v in r]; got = [tuple(up6(c) for c in p[v*3:v*3+3]) for v in b]
    elif k in ("12", "7"):
        w, h = (640, 480) if k == "12" else (320, 200); pl = [bload(f"{d}/o{k}.{e}", 0xa000) for e in ("blu", "grn", "red", "int")]; p = open(f"{d}/o{k}.pal", "rb").read()
        assert all(len(x) == w * h // 8 for x in pl)
        got = [sum(((pl[j][i >> 3] >> (7 - (i & 7))) & 1) << j for j in range(4)) for i in range(w * h)]
        got = [tuple(up6(c) for c in p[v*3:v*3+3]) for v in got]; want = [pal16[v] for r in pix(w, h, 16) for v in r]
    else:
        got = [CGA[v] for r in uncga(bload(f"{d}/o1.bsv", 0xb800)) for v in r]; src = [CGA[i] for i in (3, 1, 0, 2)]; want = [src[v] for r in pix(320, 200, 4) for v in r]
    print(sum(1 for a, b in zip(got, want) if not near(a, b)), len(got) == len(want))
elif cmd == "in":     # in DIR KIND: the PNG DRAW made of a BSAVE file
    k = sys.argv[3]; got = unpng(f"{d}/i_{k}.png")
    EGA = [(0,0,0),(0,0,170),(0,170,0),(0,170,170),(170,0,0),(170,0,170),(170,85,0),(170,170,170),(85,85,85),(85,85,255),(85,255,85),(85,255,255),(255,85,85),(255,85,255),(255,255,85),(255,255,255)]
    want = {"pic": lambda: [[pal256[v] for v in r] for r in pix(320, 200, 256)], "ega": lambda: [[EGA[v] for v in r] for r in pix(640, 350, 16)],
        "cga1": lambda: [[CGA[v] for v in r] for r in pix(320, 200, 4)], "cga2": lambda: [[(255,)*3 if (x // 9 + y // 7) % 2 else (0,)*3 for x in range(640)] for y in range(200)],
        "mono": lambda: [[(255,)*3 if (x // 20 + y // 16) % 2 else (0,)*3 for x in range(640)] for y in range(480)]}[k]()
    if (len(got), len(got[0])) != (len(want), len(want[0])): print("size", len(got[0]), len(got))
    else: print(sum(1 for a, b in zip(got, want) for p, q in zip(a, b) if not near(p, q)), "True")
elif cmd == "cga0":   # painted in dim green / red / brown: the numbers of COLOR 0, 0
    got = uncga(bload(f"{d}/o0.bsv", 0xb800)); want = [[(3, 0, 2, 1)[v] for v in r] for r in pix(320, 200, 4)]
    print(sum(1 for a, b in zip(got, want) for p, q in zip(a, b) if p != q), "True")
elif cmd == "page": print("same" if bload(f"{d}/opage.bsv", 0xb800) == text() else "different")
PY
python3 "$TC/qb.py" make "$TC"

# run TAG ARGS...: DRAW in the background, exit code in $TC/TAG.rc, console in TAG.out
run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/qb.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

echo "my own notes" > "$TC/o13-load.bas"; echo "JASC-PAL" > "$TC/mine.pal"
run o13 "$TC/p13.png" --export "$TC/o13.bsv" --export-set LOADER=1 &
run o12 "$TC/p12.png" --export "$TC/o12.bsv" --export-set LOADER=1 &
run o7 "$TC/p7.png" --export "$TC/o7.bsv" --export-set SCREEN=7 &
run o1 "$TC/p1.png" --export "$TC/o1.bsv" --export-set SCREEN=1 &
wait
run pic "$TC/pic.dat" --export "$TC/i_pic.png" &
run ega "$TC/ega.red" --export "$TC/i_ega.png" &
run cga1 "$TC/cga1.pic" --export "$TC/i_cga1.png" &
run cga2 "$TC/cga2.pic" --export "$TC/i_cga2.png" &
wait
run mono "$TC/mono.p11" --export "$TC/i_mono.png" &
run page "$TC/page.scr" --export "$TC/opage.bsv" &
run many "$TC/p13.png" --export "$TC/many.bsv" --export-set SCREEN=7 &
run o0 "$TC/p0.png" --export "$TC/o0.bsv" --export-set SCREEN=1 --export-set LOADER=1 &
run odd "$TC/odd.png" --export "$TC/odd.bsv" &
run vga "$TC/ega13.png" --palette "$DRAW_ROOT/ASSETS/PALETTES/VGA REAL (256).GPL" --export "$TC/vga.bsv" &
run mine "$TC/p13.png" --export "$TC/mine.bsv" &
wait

MSG="320x200 --export .bsv: SCREEN 13 memory + a 6-bit .pal, every pixel"; want o13 out "$TC" 13
MSG="640x480 --export .bsv: four SCREEN 12 plane files + .pal, every pixel"; want o12 out "$TC" 12
MSG="--export-set SCREEN=7: four SCREEN 7 plane files, every pixel"; want o7 out "$TC" 7
MSG="--export-set SCREEN=1: CGA memory, colours by nearest, every pixel"; want o1 out "$TC" 1
MSG="SCREEN=1 of a green / red / brown picture: CGA palette 0's numbers"; want o0 cga0 "$TC"
grep -q '^COLOR 0, 0' "$TC/o0-load.bas" && pass "its loader sets COLOR 0, 0" || fail "o0-load.bas: $(tr '\r\n' ' |' < "$TC/o0-load.bas" | head -c 200)"
MSG="open a SCREEN 13 BSAVE file named .dat with its .pal: every pixel"; want pic in "$TC" pic
MSG="open one plane file (.red): the four make the SCREEN 9 picture"; want ega in "$TC" ega
MSG="open a CGA file: SCREEN 1, every pixel"; want cga1 in "$TC" cga1
MSG="open a CGA file of 1-bit art: SCREEN 2, every pixel"; want cga2 in "$TC" cga2
MSG="open a lone 640x480 plane: SCREEN 11, every pixel"; want mono in "$TC" mono
R=$(python3 "$TC/qb.py" page "$TC" 2>&1 | tail -1)
[[ "$(rc page)" == 0 && "$R" == same ]] && pass "a text page opens as TEXTMODE and exports the same 4,000 bytes" || fail "text page: exit $(rc page), '$R', console: $(tail -1 "$TC/page.out")"
[[ "$(cat "$TC/o13-load.bas")" == "my own notes" ]] && grep -q 'BLOAD "o12.int", 0' "$TC/o12-load.bas" && pass "LOADER=1 writes o12-load.bas; an existing .bas of the user's is kept" || fail "loader: $(head -c 80 "$TC/o13-load.bas")"
[[ "$(rc many)" != 0 && ! -e "$TC/many.blu" ]] && grep -q "256 colors, SCREEN 7 shows 16" "$TC/many.out" && pass "too many colours: refused with the counts" || fail "too many colours: exit $(rc many), $(tail -1 "$TC/many.out")"
[[ "$(rc odd)" != 0 && ! -e "$TC/odd.bsv" ]] && grep -q "no SCREEN mode is 100 x 70" "$TC/odd.out" && pass "a size no SCREEN has: refused" || fail "odd size: exit $(rc odd), $(tail -1 "$TC/odd.out")"
[[ "$(rc mine)" != 0 && "$(cat "$TC/mine.pal")" == "JASC-PAL" && ! -e "$TC/mine.bsv" ]] && pass "a .pal of another kind in the way: kept, export refused" || fail "mine.pal: exit $(rc mine), $(tail -1 "$TC/mine.out")"
G=$(grep -c -E '^ *[0-9]+ +[0-9]+ +[0-9]+' "$DRAW_ROOT/ASSETS/PALETTES/VGA REAL (256).GPL")
V=$(python3 - "$TC/vga.bsv" <<'P'
import sys
print(sorted(set(open(sys.argv[1], "rb").read()[7:])))
P
)
[[ "$(rc vga)" == 0 && "$G" == 256 && -s "$TC/vga.bsv" && ! -e "$TC/vga.pal" ]] && [[ "$V" == "[0, 1, 10, 40]" ]] && pass "the VGA REAL palette is SCREEN 13's own: colours 0 1 10 40, no .pal needed" || fail "VGA REAL: $G colors, uses $V, .pal: $([[ -e "$TC/vga.pal" ]] && echo yes || echo no), exit $(rc vga), $(tail -1 "$TC/vga.out")"
assert_no_crash
rm -rf "$TC"
