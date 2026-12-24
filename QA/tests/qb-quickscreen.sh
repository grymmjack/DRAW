#!/bin/bash
# =============================================================================
# qb-quickscreen.sh — QA test: Crescent Software's QuickScreen and Graphics QuickScreen
# files in (TOOLS/QB-GFX QBG_qs_* / QBG_gsl_*, TOOLS/QB-GFX-IO, PLANS/QB-ARCHIVE.md).
# The files are made here as the demos on ethanwiner.com have them, and read back by a
# decoder of its own (qs.py below):
#   1. a .SCR (a BSAVE file: 4 bytes, then top / left / bottom / right and the cells,
#      7, n, char, attr = n + 1 of them): a TEXTMODE layer, its page byte for byte
#      (--export .bsv); a screen smaller than 80 x 25 sits at its place
#   2. a .PSL library of three screens: three TEXTMODE layers named for them, the
#      first on top (its page goes out)
#   3. a .GSL library (Graphics QuickScreen: PCX screens + .FRM field files): both
#      pictures, each in its own colours, every pixel; the .FRM left out
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== QuickScreen .SCR / .PSL, Graphics QuickScreen .GSL ==="

TC="$(mktemp -d /tmp/draw-qa-qbqs-XXXXXX)"
mkdir -p "$TC/home" "$TC/layers"

cat > "$TC/qs.py" <<'PY'
import sys, zlib, struct, os, math
def unpng(path):  # RGBA out
    d = open(path, "rb").read(); p = 8; z = b""
    while p < len(d):
        n, t = struct.unpack(">I4s", d[p:p+8]); b = d[p+8:p+8+n]; p += 12 + n
        if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", b[:10])
        elif t == b"IDAT": z += b
    bpp = {2: 3, 6: 4}[ct]; raw = zlib.decompress(z); prev = bytearray(w * bpp); out = []; q = 0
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
        out.append([tuple(ln[x*bpp:x*bpp+bpp]) + ((255,) if bpp == 3 else ()) for x in range(w)]); prev = ln
    return out
bsave = lambda path, body: open(path, "wb").write(b"\xfd" + struct.pack("<HHH", 0x8242, 0, len(body)) + body)
def screen(t, l, b, r, seed):  # the cells, and the screen as QuickScreen packs it
    w = r - l + 1; cells = []
    for i in range((b - t + 1) * w):
        k = (i // 5 + seed) % 9
        cells.append((65 + (i * 7 + seed) % 26 if k < 4 else 196, 0x1F + seed % 3 * 16 if k < 6 else 0x30))
    o = bytes([t, l, b, r]); i = 0
    while i < len(cells):
        n = 1
        while i + n < len(cells) and cells[i + n] == cells[i] and n < 256: n += 1
        o += bytes([7, n - 1, *cells[i]]) if n > 1 or cells[i][0] == 7 else bytes(cells[i])
        i += n
    page = bytearray(b" \x07" * 2000)
    for i, c in enumerate(cells):
        y, x = t - 1 + i // w, l - 1 + i % w; page[(y * 80 + x) * 2:(y * 80 + x) * 2 + 2] = bytes(c)
    return o, bytes(page)
SCREENS = [(1, 1, 25, 80, 0), (3, 10, 12, 50, 1), (2, 2, 24, 79, 2)]
NAMES = [b"MAIN", b"HELP", b"ABOUT"]
def pcx(w, h, px, pal):  # 8-bit PCX 5 with a 256-colour palette
    o = bytearray()
    for y in range(h):
        row = px[y * w:(y + 1) * w] + ([0] if w & 1 else []); i = 0
        while i < len(row):
            n = 1
            while i + n < len(row) and row[i + n] == row[i] and n < 63: n += 1
            if n > 1 or row[i] >= 0xC0: o += bytes([0xC0 | n, row[i]])
            else: o.append(row[i])
            i += n
    hd = struct.pack("<BBBBHHHHHH", 10, 5, 1, 8, 0, 0, w - 1, h - 1, 72, 72) + bytes(48) + bytes([0, 1]) + struct.pack("<HH", w + (w & 1), 1) + bytes(58)
    return hd + bytes(o) + b"\x0c" + bytes(c for p in pal for c in p) + bytes(3 * (256 - len(pal)))
PA = [(0, 0, 0), (255, 0, 0), (0, 200, 40), (17, 34, 51)]
PB = [(0, 0, 0), (9, 9, 9), (255, 0, 0), (200, 100, 250), (5, 250, 5)]
IMGS = [(20, 10, [(x * 3 + y) % 4 for y in range(10) for x in range(20)], PA), (13, 7, [(x + y * 2) % 5 for y in range(7) for x in range(13)], PB)]
cmd, d = sys.argv[1], sys.argv[2]
if cmd == "make":
    o, page = screen(*SCREENS[0]); bsave(f"{d}/form.scr", b"\x1a\x00\x04\x19" + o); open(f"{d}/form.page", "wb").write(page)
    o, page = screen(*SCREENS[1]); bsave(f"{d}/small.scr", b"\x1a\x00\x04\x19" + o); open(f"{d}/small.page", "wb").write(page)
    packed = [screen(*s) for s in SCREENS]
    lib = struct.pack("<H", 3) + bytes(12) + b"".join(struct.pack("<HHBB", 0, len(p[0]), 0, 25) + nm.ljust(8, b"\0") for p, nm in zip(packed, NAMES))
    bsave(f"{d}/menus.psl", lib + b"".join(p[0] for p in packed)); open(f"{d}/menus.page", "wb").write(packed[0][1])
    files = [(b"ONE.PCX", pcx(*IMGS[0])), (b"ONE.FRM", b"field data" * 9), (b"TWO.PCX", pcx(*IMGS[1]))]
    at = 2 + 20 * len(files); dirs = b""; body = b""
    for nm, b in files: dirs += nm.ljust(12, b" ") + struct.pack("<ll", len(b), at + len(body)); body += b
    open(f"{d}/demo.gsl", "wb").write(struct.pack("<H", len(files)) + dirs + body)
    sys.exit()
if cmd == "page":  # the .bsv DRAW wrote = the page
    b = open(sys.argv[3], "rb").read()[7:]; w = open(sys.argv[4], "rb").read()
    print(sum(1 for i in range(0, 4000, 2) if b[i:i+2] != w[i:i+2]) if len(b) >= 4000 else f"length {len(b)}", "True"); sys.exit()
got = unpng(sys.argv[3])  # gsl: QBGX_lay_out's rows, a pixel apart, about as wide as tall
area = sum((w + 1) * (h + 1) for w, h, _, _ in IMGS); wide = max(max(w for w, *_ in IMGS), int(math.sqrt(area) * 1.2))
want = None; cx = cy = rowH = pw = 0; places = []
for w, h, px, pal in IMGS:
    if cx > 0 and cx + w > wide: cx = 0; cy += rowH + 1; rowH = 0
    places.append((cx, cy)); cx += w + 1; rowH = max(rowH, h); pw = max(pw, cx - 1)
ph = cy + rowH
want = [[None] * pw for _ in range(ph)]
for (x0, y0), (w, h, px, pal) in zip(places, IMGS):
    for y in range(h):
        for x in range(w): want[y0 + y][x0 + x] = pal[px[y * w + x]]
if (len(got), len(got[0])) != (ph, pw): print("size", len(got[0]), len(got)); sys.exit()
print(sum(1 for a, b in zip(got, want) for g, q in zip(a, b) if (q is None and g[3] != 0) or (q is not None and (g[3] != 255 or g[:3] != q))), "True")
PY
python3 "$TC/qs.py" make "$TC"

# run TAG ARGS...: DRAW in the background, exit code in $TC/TAG.rc, console in TAG.out
run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/qs.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run form "$TC/form.scr" --export "$TC/form.bsv" &
run small "$TC/small.scr" --export "$TC/small.bsv" &
run menus "$TC/menus.psl" --export "$TC/menus.bsv" &
wait
run layers "$TC/menus.psl" --export-layers "$TC/layers" &
run gsl "$TC/demo.gsl" --export "$TC/gsl.png" &
wait

MSG="a QuickScreen .SCR: a TEXTMODE page, every cell byte for byte"; want form page "$TC" "$TC/form.bsv" "$TC/form.page"
MSG="a screen smaller than 80 x 25: at its rows and columns"; want small page "$TC" "$TC/small.bsv" "$TC/small.page"
MSG="a .PSL library: its first screen on top, every cell"; want menus page "$TC" "$TC/menus.bsv" "$TC/menus.page"
L=$(cd "$TC/layers" 2>/dev/null && ls | sort | tr '\n' ' ')
[[ "$(rc layers)" == 0 && "$L" == *"ABOUT."*"HELP."*"MAIN."* ]] && pass "... its three screens: TEXTMODE layers MAIN, HELP, ABOUT" || fail "PSL layers: exit $(rc layers), files: $L"
MSG="a Graphics QuickScreen .GSL: both PCX screens in their own colours, every pixel, the .FRM left out"; want gsl gsl "$TC" "$TC/gsl.png"
assert_no_crash
rm -rf "$TC"
