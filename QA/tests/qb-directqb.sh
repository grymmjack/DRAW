#!/bin/bash
# =============================================================================
# qb-directqb.sh — QA test: DirectQB files in (Angelo Mottola's SCREEN 13 library,
# 1998-2002; TOOLS/QB-GFX QBG_dqb_*, TOOLS/QB-GFX-IO QBGX_dqb_read%, PLANS/QB-ARCHIVE.md).
# The files are made here from its manual's appendix C and read back by a decoder of its
# own (dq.py below):
#   1. a font (.FNT, 2,305 bytes): 256 frames of 8 x its height, on = white, off = clear;
#      DQB Tools 1.0's 2,048-byte fixed font too
#   2. a mouse cursor (.CUR, 64 bytes; the manual's arrow + inverting pixels): black,
#      white, clear, inverting = grey 7
#   3. a datafile ("DQBPaCk"): its image in its palette (a sound packet left out); two
#      cursors = a sheet of two frames
#   4. a datafile made with a password: refused, saying so; --export-set PASSWORD= opens it
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DirectQB: fonts, mouse cursors, datafiles ==="

TC="$(mktemp -d /tmp/draw-qa-qbdqb-XXXXXX)"
mkdir -p "$TC/home"

cat > "$TC/dq.py" <<'PY'
import sys, zlib, struct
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
up6 = lambda v: v * 4 + v // 16
CLEAR = None
same = lambda g, w: (w is CLEAR and g[3] == 0) or (w is not CLEAR and g[3] == 255 and max(abs(i - j) for i, j in zip(g[:3], w)) <= 3)
WHITE, BLACK, GREY = (255, 255, 255), (0, 0, 0), (170, 170, 170)
H = 7
def font(h):  # every character its own pattern
    rows = bytes(((c * 37 + y * 11) ^ (c >> 1)) & 255 if y < h else 0 for c in range(256) for y in range(8))
    return rows + bytes((c % 7) + 2 for c in range(256)) + bytes([h])
ARROW = bytes.fromhex("FF3FFF1FFF0FFF07FF03FF01FF007F003F007F00FF0FFFBFFFFFFFFFFFFFFFFF"
                      "00000040006000700078007C007E007F807F0070004000000000000000000000")
CUR = bytearray(ARROW); CUR[30:32] = b"\xFF\xF0"; CUR[62:64] = b"\x00\xF0"  # row 15: 4 inverting pixels on the left
CUR = bytes(CUR)
def cursor(c):
    o = []
    for y in range(16):
        sm, cm = struct.unpack("<H", c[y*2:y*2+2])[0], struct.unpack("<H", c[32+y*2:34+y*2])[0]
        o.append([(BLACK, WHITE, CLEAR, GREY)[(sm >> (15 - x) & 1) * 2 + (cm >> (15 - x) & 1)] for x in range(16)])
    return o
W, HH = 23, 9
IMG = bytes((x * 7 + y * 29) % 256 for y in range(HH) for x in range(W))
PAL = [((i * 5) % 64, (i * 3 + 7) % 64, 63 - i % 64) for i in range(256)]
def rle(b):  # DQBENC: a run, or any 255, as 255, n, byte
    o = bytearray(); i = 0
    while i < len(b):
        n = 1
        while i + n < len(b) and b[i + n] == b[i] and n < 254: n += 1
        if n > 1 or b[i] == 255: o += bytes([255, n, b[i]])
        else: o.append(b[i])
        i += n
    return bytes(o)
def pack(packets, pw=b""):
    body = b""; offs = []
    for p in packets:
        e = bytearray(rle(p))
        for i in range(len(e)):
            if pw: e[i] = (e[i] + pw[i % len(pw)]) & 255
        offs.append(1032 + len(body)); body += bytes(e)
    return b"DQBPaCk" + bytes([len(packets) - 1]) + b"".join(struct.pack("<l", o) for o in offs) + b"\0" * (1024 - 4 * len(offs)) + body
cmd, d = sys.argv[1], sys.argv[2]
if cmd == "make":
    open(f"{d}/small.fnt", "wb").write(font(H))
    open(f"{d}/old.fnt", "wb").write(font(8)[:2048])
    open(f"{d}/arrow.cur", "wb").write(CUR)
    img = b"IMG\xFE" + struct.pack("<HH", W, HH) + IMG
    pal = b"PAL\xFE" + bytes(v for c in PAL for v in c)
    open(f"{d}/game.dat", "wb").write(pack([img, b"SND\xFE" + struct.pack("<l", 300) + bytes(300), pal]))
    open(f"{d}/locked.dat", "wb").write(pack([img, pal], b"KEY"))
    open(f"{d}/curs.dat", "wb").write(pack([b"CUR\xFE" + CUR, b"CUR\xFE" + ARROW]))
    sys.exit()
got = unpng(sys.argv[3])
if cmd in ("font", "old"):
    h = H if cmd == "font" else 8; f = font(h)
    want = [[(WHITE if f[(r * 16 + x // 8) * 8 + y % h] >> (7 - x % 8) & 1 else CLEAR) for x in range(128)] for r in range(16) for y in range(h)]
elif cmd == "cur": want = cursor(CUR)
elif cmd == "img": want = [[tuple(up6(v) for v in PAL[IMG[y * W + x]]) for x in range(W)] for y in range(HH)]
elif cmd == "curs":
    a, b = cursor(CUR), cursor(ARROW)
    want = [a[y] + b[y] for y in range(16)] if len(got[0]) == 32 else a + b
if (len(got), len(got[0])) != (len(want), len(want[0])): print("size", len(got[0]), len(got))
else: print(sum(1 for a, b in zip(got, want) for p, q in zip(a, b) if not same(p, q)), "True")
PY
python3 "$TC/dq.py" make "$TC"

# run TAG ARGS...: DRAW in the background, exit code in $TC/TAG.rc, console in TAG.out
run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/dq.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run font "$TC/small.fnt" --export "$TC/font.png" &
run old "$TC/old.fnt" --export "$TC/old.png" &
run cur "$TC/arrow.cur" --export "$TC/cur.png" &
wait
run img "$TC/game.dat" --export "$TC/img.png" &
run locked "$TC/locked.dat" --export "$TC/locked.png" &
run key "$TC/locked.dat" --export-set PASSWORD=KEY --export "$TC/key.png" &
run curs "$TC/curs.dat" --export "$TC/curs.png" &
wait

MSG="a DirectQB font: 256 frames of 8 x 7, on = white, off = clear, every pixel"; want font font "$TC" "$TC/font.png"
MSG="DQB Tools 1.0's fixed 8 x 8 font (2,048 bytes, .fnt)"; want old old "$TC" "$TC/old.png"
MSG="a mouse cursor: black, white, clear, inverting = grey, every pixel"; want cur cur "$TC" "$TC/cur.png"
MSG="a datafile: its image in its own palette, the sound left out, every pixel"; want img img "$TC" "$TC/img.png"
MSG="a datafile of two cursors: a sheet of two frames"; want curs curs "$TC" "$TC/curs.png"
[[ "$(rc locked)" != 0 && ! -e "$TC/locked.png" ]] && grep -qi "password" "$TC/locked.out" && pass "a datafile made with a password: refused, saying so" || fail "locked.dat: exit $(rc locked), $(grep -v '^$' "$TC/locked.out" | tail -1)"
MSG="... and --export-set PASSWORD= opens it, every pixel"; want key img "$TC" "$TC/key.png"
assert_no_crash
rm -rf "$TC"
