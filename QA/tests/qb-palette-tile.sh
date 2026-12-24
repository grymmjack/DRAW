#!/bin/bash
# =============================================================================
# qb-palette-tile.sh — QA test: palettes and PAINT tiles for QuickBASIC (TOOLS/QB-GFX-IO,
# PLANS/QB-HERITAGE.md stage 3), read by a decoder of its own.
#   1. --export .pal: 768 bytes, 6-bit red green blue; .pal.bas: the same in DATA lines
#   2. --export .tile.bas: an 8 x 6 picture as SCREEN 9 (four planes) and SCREEN 2 tile
#      strings, a 4 wide one for SCREEN 1
#   3. too wide / too high for a tile: refused with the size it may have, no file
#   4. a DOS .pal (768 bytes, 6-bit) as a Swatches set: its colours at 8 bits
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt SWATCHES_VISIBLE=1 SWATCHES_SET=QA/fixtures/vga-dac.pal SWATCHES_X=-1 SWATCHES_Y=-1 SWATCHES_W=0 SWATCHES_H=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== QuickBASIC palettes and PAINT tiles ==="

TC="$(mktemp -d /tmp/draw-qa-qbpal-XXXXXX)"
cat > "$TC/p.py" <<'PY'
import sys, zlib, struct, re
def png(path, rows, pal):
    ck = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + ck(b"IHDR", struct.pack(">IIBBBBB", len(rows[0]), len(rows), 8, 3, 0, 0, 0))
        + ck(b"PLTE", bytes(c for p in pal for c in p)) + ck(b"IDAT", zlib.compress(b"".join(b"\0" + bytes(r) for r in rows))) + ck(b"IEND", b""))
six = lambda v: (v * 63 + 127) // 255
P16 = [((i * 53) % 256, (i * 91 + 7) % 256, (255 - i * 16)) for i in range(16)]
P40 = [((i * 37) % 256, (i * 101 + 3) % 256, (i * 6)) for i in range(40)]
t8 = [[(x * 3 + y * 5 + x * y) % 16 for x in range(8)] for y in range(6)]; t2 = [[(x * y + x // 3) & 1 for x in range(8)] for y in range(6)]
t4 = [[(x + y * 3) % 4 for x in range(4)] for y in range(7)]; CGA = [(0, 0, 0), (85, 255, 255), (255, 85, 255), (255, 255, 255)]
def data(path, label):  # the numbers of the DATA lines under a label
    s = open(path, newline="").read().replace("\r\n", "\n"); i = s.index("\n" + label + ":"); o = []
    for ln in s[i+1:].split("\n")[1:]:
        if not ln.startswith("DATA "): break
        o += [int(v) for v in ln[5:].split(",")]
    return o
cmd, d = sys.argv[1:3]
if cmd == "make":
    png(f"{d}/a16.png", t8, P16); png(f"{d}/a40.png", [[(x + y) % 40 for x in range(40)] for y in range(8)], P40)
    png(f"{d}/t2.png", t2, [(0, 0, 0), (255, 255, 255)]); png(f"{d}/t4.png", t4, CGA); png(f"{d}/wide.png", [[(x + y) % 16 for x in range(12)] for y in range(6)], P16)
elif cmd == "pal":
    want = [six(c) for p in P40 for c in p]; b = open(f"{d}/o.pal", "rb").read(); t = data(f"{d}/o.pal.bas", "artPal")
    near = lambda a, b: max(abs(x - y) for x, y in zip(a, b)) <= 1
    print(len(b), near(b, want), not any(b[120:]), len(t), t == list(b))
elif cmd == "tile":
    k = sys.argv[3]; got = data(f"{d}/{k}.tile.bas", "artTile")
    if k == "s9": want = [sum(((r[x] >> p) & 1) << (7 - x) for x in range(8)) for r in t8 for p in range(4)]
    elif k == "s2": want = [sum(r[x] << (7 - x) for x in range(8)) for r in t2]
    else: want = [sum(r[x] << (6 - 2 * x) for x in range(4)) for r in t4]
    print("same" if got == want else f"got {got[:12]} want {want[:12]}")
PY
python3 "$TC/p.py" make "$TC"
run() { local t=$1; shift; mkdir -p "$TC/home/$t"; ( cd "$DRAW_ROOT"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/c" APPDATA="$TC/home/$t/c" XDG_DATA_HOME="$TC/home/$t/d" DRAW_DATA_DIR="$TC/home/$t/d/DRAW" XDG_CACHE_HOME="$TC/home/$t/k" LOCALAPPDATA="$TC/home/$t/k" \
        timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }

run pal "$TC/a40.png" --export "$TC/o.pal" --export "$TC/o.pal.bas" &
run s9 "$TC/a16.png" --export "$TC/s9.tile.bas" &
run s2 "$TC/t2.png" --export "$TC/s2.tile.bas" --export-set SCREEN=2 &
wait
run s1 "$TC/t4.png" --export "$TC/s1.tile.bas" --export-set SCREEN=1 &
run wide "$TC/wide.png" --export "$TC/wide.tile.bas" &
wait
R=$(python3 "$TC/p.py" pal "$TC" 2>&1 | tail -1)
[[ "$(rc pal)" == 0 && "$R" == "768 True True 768 True" ]] && pass ".pal: 768 bytes, 6-bit, and .pal.bas the same in DATA lines" || fail "palette: exit $(rc pal), '$R', $(tail -1 "$TC/pal.out")"
for t in "s9:SCREEN 9 tile, four planes a row" "s2:SCREEN 2 tile, a bit a pixel" "s1:SCREEN 1 tile, 4 wide"; do
    k=${t%%:*}; R=$(python3 "$TC/p.py" tile "$TC" $k 2>&1 | tail -1)
    [[ "$(rc $k)" == 0 && "$R" == same ]] && pass "${t#*:}: every byte" || fail "${t#*:}: exit $(rc $k), $R, $(tail -1 "$TC/$k.out")"
done
[[ "$(rc wide)" != 0 && ! -e "$TC/wide.tile.bas" ]] && grep -qE "tile is 8 pixels wide|select the tile" "$TC/wide.out" && pass "12 wide: refused, no file" || fail "wide: exit $(rc wide), $(tail -1 "$TC/wide.out")"
# entry 11 of the fixture is 30, 11, 61 as the VGA takes them = 121, 44, 247
dk_settle
C=$(grep '^SWATC ' "$DK_DUMP" | awk 'NR==11 {print $8}')
[[ "${C^^}" == *792CF7* ]] && pass "a DOS .pal in Swatches: 6-bit levels as 8-bit colours" || fail "Swatches: cell 11 is '$C', $(grep -m1 '^SWAT ' "$DK_DUMP")"
assert_no_crash
rm -rf "$TC"
