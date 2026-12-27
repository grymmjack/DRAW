#!/bin/bash
# =============================================================================
# effect-film.sh - QA test: the FILM shader (ASSETS/SHADERS/FILTER/FILM) as a live effect and as
#   EFFECTS > FILM GRAIN: every frame its own grain, STAY IN PALETTE, the six looks as styles, a style
#   with the old GRAIN; in the window the shipped looks as presets, a value with a decimal, OK
# Dump: FXWV NAME=value, FXWP preset (<dump>.fxw)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== the film effect ==="
python3 - "$VX/in.png" <<'P'
import sys, zlib, struct
w, h = 160, 30; raw = b"".join(b"\0" + bytes((112, 112, 112, 255)) * w for y in range(h))
c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw)) + c(b"IEND", b""))
P
vx_run f "$VX/in.png" --export "$VX/flat.draw"
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/flat.draw" "$VX/pic.draw" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,40,30,0,0,4,1,12,0,0).hex())")" || fail "no pic.draw"
ONLY=(); for n in COLORGR WASHOUT TINTAMT FLICKER JITTER JUMPS WARP OFFSET DUST HAIRS SCRATCHES; do ONLY+=(--effect-set "$n=0"); done
printf '# A DRAW style\n[GRAIN]\n@ON=1\n@MIX=100\nAMOUNT=40\nSIZE=1\n' > "$VX/old.lfx"
vx_run g "$VX/pic.draw" --effect FILM "${ONLY[@]}" --export "$VX/g.png" & vx_run g2 "$VX/pic.draw" --effect FILM "${ONLY[@]}" --export "$VX/g2.png" &
vx_run z "$VX/pic.draw" --effect FILM "${ONLY[@]}" --effect-set GRAIN=0 --export "$VX/z.png" & vx_run p "$VX/pic.draw" --effect FILM --effect-set GRAIN=100 --effect-set PALONLY=1 --export "$VX/p.png" & wait
python3 - "$VX" > "$VX/say" <<'P'
import sys, zlib, struct
def rd(f):
    b = open(f, "rb").read(); p = 8; d = b""
    while p < len(b):
        n = struct.unpack(">I", b[p:p+4])[0]; t = b[p+4:p+8]
        if t == b"IHDR": w, h, bd, ct = struct.unpack(">IIBB", b[p+8:p+18])
        if t == b"IDAT": d += b[p+8:p+8+n]
        p += 12 + n
    bpp = {2: 3, 6: 4}[ct]; r = zlib.decompress(d); o = []; prev = bytearray(w * bpp); s = w * bpp + 1
    for y in range(h):
        ft = r[y*s]; l = bytearray(r[y*s+1:(y+1)*s])
        for i in range(len(l)):
            a = l[i-bpp] if i >= bpp else 0; u = prev[i]; c = prev[i-bpp] if i >= bpp else 0
            pa = a + u - c; q = a if abs(pa-a) <= abs(pa-u) and abs(pa-a) <= abs(pa-c) else u if abs(pa-u) <= abs(pa-c) else c
            l[i] = (l[i] + (0, a, u, (a+u)//2, q)[ft]) & 255
        o.append([tuple(l[x*bpp:x*bpp+3]) for x in range(w)]); prev = l
    return o
V = sys.argv[1]; g = rd(V + "/g.png"); cell = lambda p, f: [r[f*40:f*40+40] for r in p]
v = [px[0] for r in g for px in r]; m = sum(v) / len(v)
print("EVEN", int(all(max(px) - min(px) == 0 for r in g for px in r)))
print("MEAN", int(abs(m - 112) < 4)); print("SPREAD", int((sum((x - m) ** 2 for x in v) / len(v)) ** .5 > 5))
print("FRAMES", int(cell(g, 0) != cell(g, 1) != cell(g, 2))); print("SAME", int(g == rd(V + "/g2.png")))
print("ZERO", int(all(px == (112, 112, 112) for r in rd(V + "/z.png") for px in r)))
print("COLORS", len({px for r in rd(V + "/p.png") for px in r}))
P
y() { [[ "$(sed -n "s/^$1 //p" "$VX/say")" == 1 ]] && pass "$2" || fail "$2: $(tr '\n' ' ' < "$VX/say")"; }
y SPREAD "grain on a flat gray"; y EVEN "COLOR GRAIN 0: gray grain"; y MEAN "it is as bright as before"; y FRAMES "every frame has its own"; y SAME "the same picture every time"; y ZERO "all at 0: not a pixel changes"
C="$(sed -n 's/^COLORS //p' "$VX/say")"; (( C >= 2 && C <= 32 )) && pass "STAY IN PALETTE: $C colors" || fail "STAY IN PALETTE: $C colors"
i=0; for n in "35 MM" "SUPER 8" "HOME MOVIE 1970" "SILENT 1910" "DRIVE-IN" "ONLY GRAIN"; do i=$((i + 1)); vx_run s$i "$VX/pic.draw" --effect "FILM $n" --export "$VX/s$i.png" & done
mkdir -p "$VX/home/old/.local/share/DRAW/EFFECTS/STYLES"; cp "$VX/old.lfx" "$VX/home/old/.local/share/DRAW/EFFECTS/STYLES/OLDGRAIN.lfx"; vx_run old "$VX/pic.draw" --effect OLDGRAIN --export "$VX/old.png" & wait
N="$(for i in 1 2 3 4 5 6; do [[ "$(vx_rc s$i)" == 0 ]] && cksum < "$VX/s$i.png"; done | sort -u | wc -l)"; [[ "$N" -eq 6 ]] && pass "six looks, six pictures" || fail "$N different pictures of the six looks: $(vx_said s1)"
[[ "$(vx_rc old)" == 0 && "$(vx_colors "$VX/old.png")" != "$(vx_colors "$VX/in.png")" ]] && pass "a style with the old GRAIN" || fail "the old GRAIN: rc $(vx_rc old) $(vx_said old)"
info "--- the window ---"
DRAW_EXTRA_ARGS="$VX/in.png"; fx_own_data; DRAW_EXTRA_ARGS=""; key ctrl+0; wait_for 0.6 "fit"
vx_settle; snap_region $(vx_xy 60 8) 60 40 "film-before"; OWN="$SNAP_RESULT"
fx_open "Film Grain" FILM-GRAIN; screenshot "film-window"; fx_shot PREVIEW "plain"; A="$SNAP_RESULT"
fx_click PRESET; screenshot "film-presets"; key Down; key Return; wait_for 0.5 "picked"; fx_idle; screenshot "film-preset"
P="$(sed -n 's/^FXWP //p' <<< "$FX")"; [[ -n "$P" && "$(fx_v WASHOUT)$(fx_v JITTER)$(fx_v DUST)" != 000 ]] && pass "a shipped look as a preset: $P (JITTER $(fx_v JITTER), DUST $(fx_v DUST))" || fail "preset '$P': $(grep ^FXWV <<< "$FX" | tr '\n' ' ')"
fx_shot PREVIEW "look"; assert_regions_differ "$A" "$SNAP_RESULT" "the preview shows it"
fx_reset; fx_type JITTER 1.5; fx_is "$(fx_v JITTER)" 1.5 "JITTER takes a decimal"
fx_click OK; fx_closed; vx_settle; screenshot "film-done"; snap_region $(vx_xy 60 8) 60 40 "film-after"; assert_regions_differ "$OWN" "$SNAP_RESULT" "OK: on the layer"
assert_no_crash; fx_own_data_end
vx_done
