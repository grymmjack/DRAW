#!/bin/bash
# =============================================================================
# fx-noise-random.sh - ADD NOISE is random pixel by pixel (Rick 2026-12-27: "the noise algorithm has
# a bug when monochrome ... it should be the pixel size though, not bands of 3px height"): recorded
# steps played on a grey picture and saved. The picture moved by a few pixels must not be like
# itself. PIXEL SIZE 4 = whole blocks of 4 x 4; the same SEED the same picture, another one another.
# The textures take their numbers from the same place (native/noise_hash.h, unit test
# DEV/noise/unit.cpp): TEXTURE NOISE is checked too. Then the window itself, for its look.
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE WORKSPACE=default
# =============================================================================
. "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== ADD NOISE: no bands ==="
fx_open "add noise..." ADD-NOISE && { fx_reset; fx_type AMT 60; [[ "$(fx_v MONOON)" == 0 ]] && fx_click MONOON; screenshot "noise-window"; key Escape; wait_for 0.4 "closed"; }
P="$(mktemp -d /tmp/draw-qa-nz-XXXXXX)"
mkdir -p "$P/acts" "$P/home"; : > "$P/acts/.seeded"
magick -size 200x160 xc:'gray(128)' PNG32:"$P/in.png"
python3 - "$P" <<'PY'
import sys
def step(n, i, name, *v): return f"ACTION 1 1 {n}\nSTEP {i} 1 0 {name}\n" + "".join(f"PARAM {x}\n" for x in v)
def noise(n, mono, px, seed): return step(n, 2160, "Add Noise", "AMT=60", f"NPIX={px}", "ANANGLE=0", f"ANSEEDP={seed}", f"MONOON={mono}")
open(sys.argv[1] + "/acts/N.dact", "w").write("SET 1 1 N\n" + noise("MONO", -1, 1, 0) + noise("AGAIN", -1, 1, 0) + noise("SEED", -1, 1, 7) + noise("BIG", -1, 4, 0)
    + noise("COLOR", 0, 1, 0) + step("TEX", 2277, "Texture Noise", "P1=60", "P2=100", "TXSEED=0"))
PY
run() { ( cd "$DRAW_ROOT" && HOME="$P/home" XDG_CONFIG_HOME="$P/home/c" APPDATA="$P/home/c" XDG_DATA_HOME="$P/home/d" DRAW_DATA_DIR="$P/home/d/DRAW" XDG_CACHE_HOME="$P/home/k" LOCALAPPDATA="$P/home/k" \
    timeout --foreground -k 5 60 "$DRAW_BIN" "$P/in.png" --option "ACTIONS_DIR=$P/acts" --action "N/$1" --export "$P/$1.png" </dev/null >"$P/out.txt" 2>&1 ); }
for a in MONO AGAIN SEED BIG COLOR TEX; do run $a; [[ -f "$P/$a.png" ]] && magick "$P/$a.png" -alpha off -depth 8 rgb:"$P/$a.rgb" || fail "$a: nothing written: $(tail -2 "$P/out.txt")"; done
python3 - "$P" > "$P/res" <<'PY'
import sys
P = sys.argv[1]; W, H = 200, 160
def rd(n): return open(f"{P}/{n}.rgb", "rb").read()
def like(b, frm=1):   # the strongest likeness to itself moved by up to 16 px, in %
    m = sum(b) / len(b); v = [c - m for c in b]; q = sum(c * c for c in v) / len(v) or 1; best = 0
    for dy in range(17):
        for dx in range(-16, 17):
            if (dy == 0 and dx <= 0) or (abs(dx) < frm and dy < frm): continue
            c = n = 0
            for y in range(0, H - dy, 2):
                r = v[y * W + 16:y * W + W - 16]; t = v[(y + dy) * W + 16 + dx:(y + dy) * W + W - 16 + dx]
                c += sum(i * j for i, j in zip(r, t)); n += len(r)
            best = max(best, abs(c / n / q))
    return int(best * 100)
mono = rd("MONO")
print("GRAY", int(mono[0::3] == mono[1::3] == mono[2::3]), len(set(mono)))
print("MONO", like(mono[0::3])); print("TEX", like(rd("TEX")[0::3]), len(set(rd("TEX")[0::3])))
print("COLOR", max(like(rd("COLOR")[k::3]) for k in range(3)))
big = rd("BIG")[0::3]
print("BIG", int(all(big[y * W + x] == big[y // 4 * 4 * W + x // 4 * 4] for y in range(H) for x in range(W))), like(big[0::1], 4))
print("SAME", int(mono == rd("AGAIN")), int(mono == rd("SEED")))
PY
v() { awk -v k="$1" -v n="$2" '$1 == k {print $(n + 1)}' "$P/res"; }
small() { [[ -n "$1" ]] && (( $1 < $2 )) && pass "$3 (likeness to itself moved: $1%)" || fail "$3: likeness $1%"; }
[[ "$(v GRAY 1)" == 1 ]] && (( $(v GRAY 2) > 100 )) && pass "MONOCHROME: grays only, $(v GRAY 2) of them" || fail "MONOCHROME: $(grep GRAY "$P/res")"
small "$(v MONO 1)" 12 "MONOCHROME does not repeat"
small "$(v COLOR 1)" 12 "nor does a colour's channel"
[[ "$(v BIG 1)" == 1 ]] && pass "PIXEL SIZE 4: blocks of 4 x 4" || fail "PIXEL SIZE 4: not whole blocks"
small "$(v BIG 2)" 25 "and the blocks do not repeat"
small "$(v TEX 1)" 25 "TEXTURE NOISE neither"
(( $(v TEX 2) > 50 )) && pass "it has $(v TEX 2) grays" || fail "TEXTURE NOISE: $(v TEX 2) grays"
[[ "$(v SAME 1) $(v SAME 2)" == "1 0" ]] && pass "the same SEED = the same noise, another = another" || fail "seeds: $(grep SAME "$P/res")"
assert_no_crash
rm -rf "$P"
