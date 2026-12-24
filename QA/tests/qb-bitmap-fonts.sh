#!/bin/bash
# =============================================================================
# qb-bitmap-fonts.sh — QA test: bitmap fonts of the QuickBASIC libraries in (TOOLS/QB-GFX
# QBG_fl_font_h% / QBG_raw_font_h% / QBG_bit_glyph$, TOOLS/QB-GFX-IO QBGX_lib_read%,
# PLANS/QB-ARCHIVE.md). Made here and read back by a decoder of its own (bf.py below):
#   1. a Future.Library font (FL35FONT\*.FNT: INTEGER width 8, INTEGER height, then 256
#      characters of that many rows, a byte a row, bit 7 on the left): 256 frames of 8 x
#      14, on = white, off = clear, every pixel
#   2. a font with no header (.FNT of 256 x 16 bytes - a VGA ROM dump): 8 x 16, every pixel
#   3. a .fnt that is neither (a header of width 9): not opened, saying so, no picture out
# Each run is its own DRAW (a CLI run exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== QuickBASIC libraries' bitmap fonts: Future.Library, headerless ==="

TC="$(mktemp -d /tmp/draw-qa-qbfnt-XXXXXX)"
mkdir -p "$TC/home"

cat > "$TC/bf.py" <<'PY'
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
rows = lambda h: bytes(((c * 37 + y * 11) ^ (c >> 1) ^ (y * 5)) & 255 for c in range(256) for y in range(h))
cmd, d = sys.argv[1], sys.argv[2]
if cmd == "make":
    open(f"{d}/oldeng.fnt", "wb").write(struct.pack("<HH", 8, 14) + rows(14))
    open(f"{d}/vga16.fnt", "wb").write(rows(16))
    open(f"{d}/wide.fnt", "wb").write(struct.pack("<HH", 9, 14) + rows(14))
    sys.exit()
h = 14 if cmd == "fl" else 16; f = rows(h); got = unpng(sys.argv[3])
want = [[f[(r * 16 + x // 8) * h + y] >> (7 - x % 8) & 1 for x in range(128)] for r in range(16) for y in range(h)]
if (len(got), len(got[0])) != (len(want), len(want[0])): print("size", len(got[0]), len(got))
else: print(sum(1 for a, b in zip(got, want) for p, q in zip(a, b) if not ((q and p[3] == 255 and min(p[:3]) >= 250) or (not q and p[3] == 0))), "True")
PY
python3 "$TC/bf.py" make "$TC"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
want() { local t=$1 r; shift; r=$(python3 "$TC/bf.py" "$@" 2>&1 | tail -1); [[ "$(rc "$t")" == 0 && "$r" == "0 True" ]] && pass "$MSG" || fail "$MSG: exit $(rc "$t"), check '$r', console: $(grep -v '^$' "$TC/$t.out" | tail -1)"; }

run fl "$TC/oldeng.fnt" --export "$TC/fl.png" &
run raw "$TC/vga16.fnt" --export "$TC/raw.png" &
run wide "$TC/wide.fnt" --export "$TC/wide.png" &
wait

MSG="a Future.Library font: 256 frames of 8 x 14, on = white, off = clear, every pixel"; want fl fl "$TC" "$TC/fl.png"
MSG="a font with no header (256 x 16 bytes): 8 x 16, every pixel"; want raw raw "$TC" "$TC/raw.png"
[[ "$(rc wide)" == 1 && ! -e "$TC/wide.png" ]] && pass "a .fnt that is no font: not opened (exit 1), no picture out" || fail "wide.fnt: exit $(rc wide), $(grep -v '^$' "$TC/wide.out" | tail -1)"
assert_no_crash
rm -rf "$TC"
