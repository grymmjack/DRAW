#!/bin/bash
# =============================================================================
# qb-get-put.sh — QA test: QuickBASIC GET / PUT arrays in and out (TOOLS/QB-GFX-IO,
# PLANS/QB-HERITAGE.md stage 2). Files are written and read by a decoder of its own.
#   1. a sprite with holes --export .put: SCREEN 13 array + NAMEm.put mask + .pal, and
#      SCREEN=12 / SCREEN=1 layouts; opening them again gives every pixel and hole back
#   2. .put.bas: a program with DATA lines; opening it again gives the picture back
#   3. packed frames open as an animation sheet and go out byte for byte the same
#   4. real layouts: a fixed distance with room to spare, sprites and masks in turn,
#      a font of several widths
#   5. an array that is no picture: exit code, message, no file; > 64 K refused
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== QuickBASIC GET / PUT arrays, in and out ==="

TC="$(mktemp -d /tmp/draw-qa-qbget-XXXXXX)"
cat > "$TC/g.py" <<'PY'
import sys, zlib, struct, re
def unpng(path):  # RGBA out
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
        out.append([(tuple(ln[x*bpp:x*bpp+4]) if ct == 6 else tuple(ln[x*bpp:x*bpp+3]) + (255,) if ct == 2 else tuple(plte[ln[x]*3:ln[x]*3+3]) + (255,)) for x in range(w)]); prev = ln
    return out
def png(path, rows):  # RGBA
    ck = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + ck(b"IHDR", struct.pack(">IIBBBBB", len(rows[0]), len(rows), 8, 6, 0, 0, 0))
        + ck(b"IDAT", zlib.compress(b"".join(b"\0" + bytes(c for p in r for c in p) for r in rows))) + ck(b"IEND", b""))
up6 = lambda v: v * 4 + v // 16
near = lambda a, b: (a[3] < 128 and b[3] < 128) or ((a[3] < 128) == (b[3] < 128) and max(abs(i - j) for i, j in zip(a[:3], b[:3])) <= 3)
EGA = [(0,0,0),(0,0,170),(0,170,0),(0,170,170),(170,0,0),(170,0,170),(170,85,0),(170,170,170),(85,85,85),(85,85,255),(85,255,85),(85,255,255),(255,85,85),(255,85,255),(255,255,85),(255,255,255)]
CGA = [(0, 0, 0), (85, 255, 255), (255, 85, 255), (255, 255, 255)]
COL = [(0,0,0),(252,40,40),(40,252,80),(60,80,252),(252,220,60),(120,40,160)]
W, H = 25, 20
hole = lambda x, y: (x - 12) ** 2 + (y - 10) ** 2 > 95
def art(cols, holes=True): return [[(0,0,0,0) if holes and hole(x, y) else cols[(x // 4 + y // 3) % len(cols)] + (255,) for x in range(W)] for y in range(H)]
def enc(rows, m):  # GET's layout, from colour numbers
    w, h = len(rows[0]), len(rows)
    if m == 13: b = struct.pack("<HH", w * 8, h) + bytes(v for r in rows for v in r)
    elif m == 1:
        b = struct.pack("<HH", w * 2, h)
        for r in rows: b += bytes(sum((r[x+i] if x+i < w else 0) << (6 - 2*i) for i in range(4)) for x in range(0, w, 4))
    else:
        b = struct.pack("<HH", w, h)
        for r in rows:
            for k in range(4): b += bytes(sum((((r[x+i] >> k) & 1) if x+i < w else 0) << (7 - i) for i in range(8)) for x in range(0, w, 8))
    return b + b"\0" * (len(b) & 1)
def bsave(path, body, seg=0x5a5f): open(path, "wb").write(b"\xfd" + struct.pack("<HHH", seg, 0, len(body)) + body)
def bload(path):
    d = open(path, "rb").read(); m, s, o, n = struct.unpack("<BHHH", d[:7]); assert m == 0xfd and n == len(d) - 7, "header"; return d[7:]
def dec(b, m):
    w, h = struct.unpack("<HH", b[:4]); p = 4
    if m == 13: w //= 8; return [[b[p + y*w + x] for x in range(w)] for y in range(h)]
    if m == 1: w //= 2; rb = (w * 2 + 7) // 8; return [[(b[p + y*rb + x//4] >> (6 - 2*(x & 3))) & 3 for x in range(w)] for y in range(h)]
    rb = (w + 7) // 8; return [[sum(((b[p + (y*4+k)*rb + x//8] >> (7 - (x & 7))) & 1) << k for k in range(4)) for x in range(w)] for y in range(h)]
fr = lambda f, w=16, h=16, n=200: [[(x * 7 + y * 11 + f * 29 + x * y) % n + 1 for x in range(w)] for y in range(h)]
def bad(a, b): return "size %dx%d" % (len(a[0]), len(a)) if (len(a), len(a[0])) != (len(b), len(b[0])) else sum(1 for r, s in zip(a, b) for p, q in zip(r, s) if not near(p, q))
cmd, d = sys.argv[1:3]
if cmd == "make":
    png(f"{d}/s13.png", art(COL)); png(f"{d}/s12.png", art([EGA[i] for i in (0, 4, 10, 14, 9)])); png(f"{d}/s1.png", art(CGA)); png(f"{d}/big.png", [[COL[(x // 9) % 6] + (255,) for x in range(300)] for y in range(300)])
    bsave(f"{d}/walk.put", b"".join(enc(fr(f), 13) for f in range(3)))
    body = b""
    for f in range(4):  # 12 x 11, 16 colours, sprite then mask, 200 bytes each
        s = [[0 if (x + y + f) % 5 == 0 else (x + f) % 15 + 1 for x in range(12)] for y in range(11)]
        for r in (s, [[15 if v == 0 else 0 for v in q] for q in s]): body += enc(r, 12).ljust(200, b"\0")
    bsave(f"{d}/apes.bsv", body)
    bsave(f"{d}/font.put", b"".join(enc(fr(w, w, 8), 13) for w in (6, 3, 8, 5, 7, 4))); bsave(f"{d}/junk.dat", bytes((i * 37 + 5) & 255 for i in range(3000)))
elif cmd == "out":  # out DIR NAME MODE
    n, m = sys.argv[3], int(sys.argv[4]); b = dec(bload(f"{d}/{n}.put"), m); k = dec(bload(f"{d}/{n}m.put"), m); top = {13: 255, 12: 15, 1: 3}[m]
    try: p = open(f"{d}/{n}.pal", "rb").read(); pal = [tuple(up6(c) for c in p[i:i+3]) for i in range(0, len(p), 3)]
    except FileNotFoundError: pal = {12: EGA, 1: CGA}[m]
    got = [[(pal[v] + (255,)) if q == 0 else (0, 0, 0, 0) for v, q in zip(r, s)] for r, s in zip(b, k)]
    odd = sum(1 for r, s in zip(b, k) for v, q in zip(r, s) if q not in (0, top) or (q and v))
    print(bad(got, art({13: COL, 12: [EGA[i] for i in (0, 4, 10, 14, 9)], 1: CGA}[m])), odd)
elif cmd == "same": print(bad(unpng(sys.argv[3]), unpng(sys.argv[4])), 0)
elif cmd == "apes":
    g = unpng(f"{d}/i_apes.png"); want = [[(0, 0, 0, 0)] * 24 for _ in range(22)]
    for f in range(4):
        for y in range(11):
            for x in range(12):
                if (x + y + f) % 5: want[(f // 2) * 11 + y][(f % 2) * 12 + x] = EGA[(x + f) % 15 + 1] + (255,)
    print(bad(g, want), 0)
elif cmd == "font": g = unpng(f"{d}/i_font.png"); print(sum(1 for r in g for p in r if p[3] > 127) - 8 * (6 + 3 + 8 + 5 + 7 + 4), 0)
PY
python3 "$TC/g.py" make "$TC"

run() { local t=$1; shift; mkdir -p "$TC/home/$t"; ( cd "$DRAW_ROOT"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/c" APPDATA="$TC/home/$t/c" XDG_DATA_HOME="$TC/home/$t/d" DRAW_DATA_DIR="$TC/home/$t/d/DRAW" XDG_CACHE_HOME="$TC/home/$t/k" LOCALAPPDATA="$TC/home/$t/k" \
        timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/g.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 0" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run o13 "$TC/s13.png" --export "$TC/o13.put" --export-set LOADER=1 &
run o12 "$TC/s12.png" --export "$TC/o12.put" --export-set SCREEN=12 &
run o1 "$TC/s1.png" --export "$TC/o1.put" --export-set SCREEN=1 &
run bas "$TC/s13.png" --export "$TC/b13.put.bas" &
wait
run i13 "$TC/o13.put" --export "$TC/i13.png" &
run i12 "$TC/o12.put" --export "$TC/i12.png" &
run ibas "$TC/b13.put.bas" --export "$TC/ibas.png" &
run walk "$TC/walk.put" --export "$TC/walk2.put" &
wait
run apes "$TC/apes.bsv" --export "$TC/i_apes.png" &
run font "$TC/font.put" --export "$TC/i_font.png" &
run junk "$TC/junk.dat" --export "$TC/junk.png" &
run big "$TC/big.png" --export "$TC/big.put" &
wait
MSG="sprite with holes --export .put: SCREEN 13 array, AND mask 255, .pal"; want o13 out "$TC" o13 13
MSG="SCREEN=12: four planes a row, mask 15"; want o12 out "$TC" o12 12
MSG="SCREEN=1: two bits a pixel, mask 3"; want o1 out "$TC" o1 1
MSG="open the SCREEN 13 array: every pixel and hole back"; want i13 same "$TC" "$TC/s13.png" "$TC/i13.png"
MSG="open the 16-colour array: every pixel and hole back"; want i12 same "$TC" "$TC/s12.png" "$TC/i12.png"
MSG="open the program's DATA lines: every pixel and hole back"; want ibas same "$TC" "$TC/s13.png" "$TC/ibas.png"
[[ "$(rc walk)" == 0 ]] && cmp -s "$TC/walk.put" <(head -c 1 "$TC/walk2.put"; tail -c +2 "$TC/walk.put" | head -c 2; tail -c +4 "$TC/walk2.put") && grep -q "3 pictures 16 x 16" "$TC/walk.out" && pass "3 packed frames open as a sheet and export as the same array" \
    || fail "walk.put: exit $(rc walk), $(tail -1 "$TC/walk.out")"
MSG="sprites and masks in turn, 200 bytes apart: 4 frames with holes"; want apes apes "$TC"
MSG="a font of six widths: every glyph laid out"; want font font "$TC"
[[ "$(rc junk)" != 0 && ! -e "$TC/junk.png" ]] && grep -q "no picture GET stored" "$TC/junk.out" && pass "an array that is no picture: refused, no file" || fail "junk.dat: exit $(rc junk), $(tail -1 "$TC/junk.out")"
[[ "$(rc big)" != 0 && ! -e "$TC/big.put" ]] && grep -q "a segment holds 65,534" "$TC/big.out" && pass "more than a segment: refused with the size" || fail "big: exit $(rc big), $(tail -1 "$TC/big.out")"
grep -q 'BLOAD "o13.put", VARPTR(o13Spr(0))' "$TC/o13-load.bas" && pass "LOADER=1: a program that BLOADs the arrays" || fail "o13-load.bas: $(head -c 300 "$TC/o13-load.bas")"
assert_no_crash
rm -rf "$TC"
