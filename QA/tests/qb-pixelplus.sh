#!/bin/bash
# =============================================================================
# qb-pixelplus.sh — QA test: PIXELplus 256 files in (Chris Chadwick's SCREEN 13 editor,
# 1997; TOOLS/QB-GFX QBG_design$ / QBG_is_gradient%, TOOLS/QB-GFX-IO, PLANS/QB-ARCHIVE.md).
# The files are made here, in PIXELplus's folders, and the pictures worked out by a
# decoder of its own (pp.py below):
#   1. a screen design (SCREENS/NAME.DES): its images from IMAGES/NAME.PUT (masked
#      AND + OR, PSET, PRESET, XOR, partly off the screen, an image the file lacks),
#      its palette PALETTES/NAME.APF - every pixel. Lower-case folders and upper-case
#      ones (a DOS copy) both work
#   2. a design whose images file is not there: refused with the reason, no file
#   3. a gradient style (GRADS/GRADIENT.nnn): 100 x 100 in colours 0 - 7
#   4. PIXELplus's own .DAT (a 0 where BSAVE writes &HFD): its GET arrays open; a .dat
#      whose length is not its header's is not taken for one
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== PIXELplus 256: screen designs, gradient styles, its own .DAT ==="

TC="$(mktemp -d /tmp/draw-qa-qbpp-XXXXXX)"
mkdir -p "$TC/home"

cat > "$TC/pp.py" <<'PY'
import sys, zlib, struct, os
def unpng(path):  # RGB out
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
up6 = lambda v: v * 4 + v // 16
near = lambda a, b: max(abs(i - j) for i, j in zip(a, b)) <= 3
bsave = lambda path, body, magic=0xFD: open(path, "wb").write(bytes([magic]) + struct.pack("<HHH", 0x7A7C, 4, len(body)) + body)
# two images: a ball and its mask (colour 255 where the ball is not), then a bar
ball = [[(20 + (x * y) % 200) if (x - 5) ** 2 + (y - 5) ** 2 <= 20 else 0 for x in range(11)] for y in range(11)]
mask = [[0 if v else 255 for v in r] for r in ball]
bar = [[(x * 13 + y * 41) % 256 for x in range(16)] for y in range(5)]
IMGS = [ball, mask, bar]
def put13(p):  # a SCREEN 13 GET array, padded to a whole INTEGER
    b = struct.pack("<HH", len(p[0]) * 8, len(p)) + bytes(v for r in p for v in r)
    return b + b"\0" * (len(b) & 1)
# image, x, y, action (1 PSET 2 PRESET 3 OR 4 XOR 5 AND; the high byte is not looked at)
ITEMS = [(2, 40, 30, 5), (1, 40, 30, 3), (2, 46, 33, 5), (1, 46, 33, 3), (3, 100, 60, 1), (3, 104, 62, 0x104),
         (3, 120, 80, 2), (2, 314, 195, 5), (1, 314, 195, 3), (1, -4, -6, 1), (9, 150, 150, 1), (3, 60, 31, 5)]
PAL = [((i * 7) % 64, (63 - i // 4), (i * 3) % 64) for i in range(256)]
def design():
    o = [[0] * 320 for _ in range(200)]
    for k, x0, y0, a in ITEMS:
        if k > len(IMGS): continue
        p = IMGS[k - 1]
        for y in range(len(p)):
            for x in range(len(p[0])):
                X, Y = x0 + x, y0 + y
                if 0 <= X < 320 and 0 <= Y < 200:
                    s = p[y][x]; d = o[Y][X]
                    o[Y][X] = {1: s, 2: 255 - s, 3: d | s, 4: d ^ s, 5: d & s}[a & 255]
    return [[tuple(up6(c) for c in PAL[v]) for v in r] for r in o]
GRAD = [[(x // 13 + (x * y) % 3 + y // 25) % 8 for x in range(100)] for y in range(100)]
VGA8 = [(0, 0, 0), (0, 0, 170), (0, 170, 0), (0, 170, 170), (170, 0, 0), (170, 0, 170), (170, 85, 0), (170, 170, 170)]
GLYPH = [[15 if (x + y) % 3 == 0 or x == 0 else 0 for x in range(8)] for y in range(8)]
cmd, d = sys.argv[1], sys.argv[2]
if cmd == "make":
    des = b"\0" * 8 + b"".join(struct.pack("<hhhh", *it) for it in ITEMS)
    lap = b"".join(struct.pack("<l", b * 65536 + g * 256 + r) for r, g, b in PAL)
    for root, case in (("lower", str.lower), ("upper", str.upper)):
        for sub in ("images", "palettes", "screens", "grads"): os.makedirs(f"{d}/{root}/{case(sub)}", exist_ok=True)
        bsave(f"{d}/{root}/{case('images')}/{case('demo.put')}", b"".join(put13(p) for p in IMGS))
        open(f"{d}/{root}/{case('palettes')}/{case('demo.apf')}", "wb").write(lap)
        bsave(f"{d}/{root}/{case('screens')}/{case('demo.des')}", des)
    bsave(f"{d}/lower/screens/lonely.des", des)
    bsave(f"{d}/lower/grads/gradient.005", bytes(v for r in GRAD for v in r))
    bsave(f"{d}/pp256chr.dat", put13(GLYPH), 0)
    open(f"{d}/other.dat", "wb").write(b"\0" + struct.pack("<HHH", 1, 0, 500) + put13(GLYPH))
    sys.exit()
got = unpng(sys.argv[3])
want = {"des": design, "grad": lambda: [[VGA8[v] for v in r] for r in GRAD],
        "dat": lambda: [[(255, 255, 255) if v else (0, 0, 0) for v in r] for r in GLYPH]}[cmd]()
if (len(got), len(got[0])) != (len(want), len(want[0])): print("size", len(got[0]), len(got))
else: print(sum(1 for a, b in zip(got, want) for p, q in zip(a, b) if not near(p, q)), "True")
PY
python3 "$TC/pp.py" make "$TC"

# run TAG ARGS...: DRAW in the background, exit code in $TC/TAG.rc, console in TAG.out
run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/pp.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run des "$TC/lower/screens/demo.des" --export "$TC/des.png" &
run DES "$TC/upper/SCREENS/DEMO.DES" --export "$TC/DES.png" &
run lonely "$TC/lower/screens/lonely.des" --export "$TC/lonely.png" &
wait
run grad "$TC/lower/grads/gradient.005" --export "$TC/grad.png" &
run dat "$TC/pp256chr.dat" --export "$TC/dat.png" &
run other "$TC/other.dat" --export "$TC/other.png" &
wait

MSG="a screen design: its images replayed (AND / OR masks, PSET, PRESET, XOR, cut off at the edges), its .APF palette, every pixel"; want des des "$TC" "$TC/des.png"
MSG="the same from upper-case DOS folders (SCREENS, IMAGES, PALETTES)"; want DES des "$TC" "$TC/DES.png"
[[ "$(rc lonely)" != 0 && ! -e "$TC/lonely.png" ]] && grep -qi "its images" "$TC/lonely.out" && pass "a design without its images file: refused with the reason" || fail "lonely.des: exit $(rc lonely), $(grep -v '^$' "$TC/lonely.out" | tail -1)"
MSG="a gradient style: 100 x 100 in colours 0 - 7, every pixel"; want grad grad "$TC" "$TC/grad.png"
MSG="PIXELplus's own .DAT (0 for the BSAVE mark): its GET array, every pixel"; want dat dat "$TC" "$TC/dat.png"
[[ "$(rc other)" != 0 && ! -e "$TC/other.png" ]] && pass "a .dat whose length is not its header's: not read as BSAVE" || fail "other.dat: exit $(rc other), $(grep -v '^$' "$TC/other.out" | tail -1)"
assert_no_crash
rm -rf "$TC"
