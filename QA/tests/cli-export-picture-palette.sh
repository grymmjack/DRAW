#!/bin/bash
# =============================================================================
# cli-export-picture-palette.sh — QA test: a picture exported to an indexed format on
# the command line keeps its own colours (OUTPUT/BATCH BATCH_adopt_picture_palette,
# Rick 2026-12-17). It used to be indexed onto whatever palette DRAW had last: half
# the pixels of a test card changed colour.
#   1. an indexed PNG (16 colours, palette in a shuffled order) --export .lbm: the
#      CMAP is the PNG's PLTE in its order, every pixel exact, "PNG's own 16 colors"
#   2. a true-colour PNG with 40 colours --export .bbm (PBM): the palette is its
#      colours in the order first met, every pixel exact
#   3. a gradient (more than 256 colours) --export .gif: a median cut - 256 colours,
#      close to the picture (RMSE)
#   4. --palette FILE still wins: the CMAP is that palette
#   5. a .draw document keeps its palette (no "palette:" line)
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== --export .lbm / .bbm / .gif from a picture: the picture's own colours ==="

TC="$(mktemp -d /tmp/draw-qa-picpal-XXXXXX)"
mkdir -p "$TC/home"

# the test pictures + a reader: stdlib only (zlib PNGs, an ILBM / PBM decoder)
cat > "$TC/pp.py" <<'PY'
import sys, zlib, struct, random
def png(path, w, h, rows, pal=None):
    def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    ct = 3 if pal else 2
    raw = b"".join(b"\0" + bytes(r) for r in rows)
    out = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, ct, 0, 0, 0))
    if pal: out += chunk(b"PLTE", bytes(c for p in pal for c in p))
    open(path, "wb").write(out + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
def ilbm(path):
    d = open(path, "rb").read(); pbm = d[8:12] == b"PBM "; p = 12; ck = {}
    while p + 8 <= len(d):
        t, n = d[p:p+4], struct.unpack(">I", d[p+4:p+8])[0]; ck.setdefault(t, d[p+8:p+8+n]); p += 8 + n + (n & 1)
    w, h = struct.unpack(">HH", ck[b"BMHD"][:4]); planes, comp = ck[b"BMHD"][8], ck[b"BMHD"][10]
    cm = ck[b"CMAP"]; pal = [tuple(cm[i:i+3]) for i in range(0, len(cm) - 2, 3)]
    body = ck[b"BODY"]; q = 0
    def row(n):
        nonlocal q
        if not comp: r = body[q:q+n]; q += n; return r
        r = bytearray()
        while len(r) < n:
            c = body[q]; q += 1
            if c < 128: r += body[q:q+c+1]; q += c + 1
            elif c > 128: r += bytes([body[q]]) * (257 - c); q += 1
        return bytes(r[:n])
    px = []
    for y in range(h):
        if pbm: px.append(list(row(w + (w & 1))[:w]))
        else:
            rb = ((w + 15) // 16) * 2; ln = [0] * w
            for pl in range(planes):
                r = row(rb)
                for x in range(w):
                    if r[x >> 3] & (128 >> (x & 7)): ln[x] |= 1 << pl
            px.append(ln)
    return px, pal
cmd = sys.argv[1]
if cmd == "make":
    d = sys.argv[2]; random.seed(7)
    pal = [(random.randrange(256), random.randrange(256), random.randrange(256)) for _ in range(16)]
    png(f"{d}/idx16.png", 64, 48, [[((x // 4) + (y // 12) * 3) % 16 for x in range(64)] for y in range(48)], pal)
    open(f"{d}/idx16.pal", "w").write(repr(pal))
    cols = [(random.randrange(256), random.randrange(256), random.randrange(256)) for _ in range(40)]
    png(f"{d}/rgb40.png", 80, 50, [[c for x in range(80) for c in cols[(x // 2 + y) % 40]] for y in range(50)])
    first = []
    for y in range(50):
        for x in range(80):
            c = cols[(x // 2 + y) % 40]
            if c not in first: first.append(c)
    open(f"{d}/rgb40.first", "w").write(repr(first))
    open(f"{d}/bw.gpl", "w").write("GIMP Palette\nName: bw\n#\n0 0 0 black\n255 255 255 white\n")
elif cmd == "check":  # check OUT.lbm SRC_KIND DIR: palette order + exact pixels
    f, kind, d = sys.argv[2:5]; px, pal = ilbm(f)
    want = eval(open(f"{d}/{kind}.pal" if kind == "idx16" else f"{d}/{kind}.first").read())
    if kind == "idx16":
        src = [[want[((x // 4) + (y // 12) * 3) % 16] for x in range(64)] for y in range(48)]
    else:  # the same draws as "make": 16 palette colours, then the 40
        random.seed(7); [random.randrange(256) for _ in range(48)]
        cols = [(random.randrange(256), random.randrange(256), random.randrange(256)) for _ in range(40)]
        src = [[cols[(x // 2 + y) % 40] for x in range(80)] for y in range(50)]
    bad = sum(1 for y, r in enumerate(src) for x, c in enumerate(r) if pal[px[y][x]] != c)
    order = pal[:len(want)] == want
    print(f"{bad} {'order' if order else 'NO-order'} {len(pal)}")
elif cmd == "cmap":  # cmap OUT.lbm: the first two palette entries
    px, pal = ilbm(sys.argv[2]); print(pal[0], pal[1])
PY
python3 "$TC/pp.py" make "$TC"
magick -size 160x120 gradient:red-blue -rotate 30 -resize 160x120! "PNG24:$TC/grad.png"

# run DRAW ARGS...: its exit code in RC, its console in $TC/out.txt
run() { ( cd "$DRAW_ROOT" && HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/out.txt" 2>&1 ); RC=$?; }

run "$TC/idx16.png" --export "$TC/idx16.lbm"
R=$(python3 "$TC/pp.py" check "$TC/idx16.lbm" idx16 "$TC" 2>&1)
(( RC == 0 )) && [[ "$R" == "0 order "* ]] && grep -q "PNG's own 16 colors" "$TC/out.txt" && pass "indexed PNG --export .lbm: the PLTE in its order, every pixel exact" \
    || fail "indexed PNG: exit $RC, check '$R', console: $(grep -m1 palette "$TC/out.txt")"

run "$TC/rgb40.png" --export "$TC/rgb40.bbm"
R=$(python3 "$TC/pp.py" check "$TC/rgb40.bbm" rgb40 "$TC" 2>&1)
(( RC == 0 )) && [[ "$R" == "0 order "* ]] && pass "40-colour PNG --export .bbm (PBM): its colours first met first, every pixel exact" \
    || fail "40-colour PNG: exit $RC, check '$R' (was: indexed onto DRAW's palette)"

run "$TC/grad.png" --export "$TC/grad.gif"
N=$(magick "$TC/grad.gif" -format %k info: 2>/dev/null)
E=$(magick compare -metric RMSE "$TC/grad.png" "$TC/grad.gif" null: 2>&1 | sed -E 's/.*\(([0-9.e-]+)\).*/\1/')
(( RC == 0 )) && (( ${N:-0} > 128 )) && awk -v e="$E" 'BEGIN{exit !(e < 0.03)}' && pass "gradient --export .gif: median cut to $N colours, RMSE $E" \
    || fail "gradient: exit $RC, $N colours, RMSE '$E'"

run "$TC/rgb40.png" --palette "$TC/bw.gpl" --export "$TC/bw.lbm"
R=$(python3 "$TC/pp.py" cmap "$TC/bw.lbm" 2>&1)
(( RC == 0 )) && [[ "$R" == "(0, 0, 0) (255, 255, 255)" ]] && ! grep -q "^palette:" "$TC/out.txt" && pass "--palette FILE still wins: the CMAP is that palette" \
    || fail "--palette: exit $RC, CMAP starts '$R'"

run "$TC/rgb40.png" --export "$TC/doc.draw"
run "$TC/doc.draw" --export "$TC/doc.lbm"
(( RC == 0 )) && [[ -s "$TC/doc.lbm" ]] && ! grep -q "palette:" "$TC/out.txt" && pass ".draw --export .lbm: the document keeps its own palette" \
    || fail ".draw: exit $RC, console: $(grep -m1 palette "$TC/out.txt")"
assert_no_crash
rm -rf "$TC"
# (no relaunch: the runner starts every test on a fresh DRAW)
