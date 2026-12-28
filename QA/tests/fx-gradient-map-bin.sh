#!/bin/bash
# =============================================================================
# fx-gradient-map-bin.sh - GRADIENT MAP > USE THE DRAWER'S GRADIENT (Rick 2026-12-27)
#   1. off: DARK and LIGHT, no strip; on: the drawer's gradient in a strip, all its colors in the
#      picture, the two colors gone; SWAP THE ENDS turns it round
#   2. OK: the layer is what the preview showed, one undo
#   3. Ctrl+F and LAST USED keep the gradient that was used when another bin is picked; the
#      window itself opens with the bin picked now
#   4. a recorded step plays the colors it holds, pixel for pixel: hard edges, a see-through
#      part (the picture stays), swapped; one recorded before all this: DARK and LIGHT
# QA-OPTIONS: BUTTONS_UNIVERSAL=TRUE TOOLBOX_BUTTONS=brush,line,rect,fill DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE WORKSPACE=default
# QA-LAUNCH: self   (a data folder and a picture of its own)
# (a short toolbox: with all its buttons the drawer's lower bins are under the window's edge)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
. "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== GRADIENT MAP with the drawer's gradient ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:60}" || { fail "$3: '${1:0:60}', wanted '$2'"; screenshot "gradmap-fail"; }; }
P="$(mktemp -d /tmp/draw-qa-gm-XXXXXX)"
magick -size 256x200 gradient:black-white -rotate 90 -resize '256x200!' PNG32:"$P/ramp.png" # dark to light, across
DRAW_EXTRA_ARGS="$P/ramp.png"; fx_own_data
# (the preview shows half the rainbow: 4 or 5 of the 16 steps counted, by ImageMagick's version; gray is 1)
hues() { magick "$1" -alpha off -colorspace HSL -channel R -separate -depth 4 -unique-colors -format '%w' info:; }
bin() { # N: bin N of the drawer clicked (3 across, 20 px apart; DRWB = the first) -> BIN = the one picked
    local x y w h; dk_settle; read -r _ x y w h <<< "$(grep -m1 '^DRWB ' "$DK_DUMP")"
    click $(( x + w / 2 + ($1 - 1) % 3 * 20 )) $(( y + h / 2 + ($1 - 1) / 3 * 20 )); wait_for 0.5 "bin $1"; dk_settle; BIN="$(grep -m1 '^GRADSEL' "$DK_DUMP" | cut -d' ' -f2)"; }
canvas_shot() { park_mouse; wait_for 0.4 "the canvas"; snap_region $(( CANVAS_CX - 240 )) $(( CANVAS_CY - 30 )) 480 60 "$1"; }

key F2; wait_for 0.5 "the gradient bins"
bin 28; is "$BIN" 28 "the drawer's rainbow picked"
fx_open "gradient map..." GRADIENT-MAP || return 0 2>/dev/null || exit 0
fx_click USEGRAD; [[ "$(fx_v USEGRAD)" == 0 ]] && fx_click USEGRAD # (once more when it was on already)
is "$(fx_v USEGRAD)" -1 "ticked"; fx_box COLORLO && fail "DARK is still there" || pass "DARK and LIGHT are gone"
fx_need STOPS && pass "the gradient's strip" || fail "no strip"
G28="$(fx_v STOPS)"; is "$(( ${#G28} >= 1536 ))" 1 "its 256 colors are the value"
screenshot "gradmap-window"; fx_shot PREVIEW "gm-on"; A="$SNAP_RESULT"; H=$(hues "$A"); (( H >= 4 )) && pass "the picture has many hues: $H" || fail "only $H hues"
fx_shot STOPS "gm-strip"; T="$SNAP_RESULT"; (( $(hues "$T") >= 5 )) && pass "so has the strip" || fail "the strip: $(hues "$T") hues"
fx_click SWAPENDS; fx_shot PREVIEW "gm-swap"; assert_regions_differ "$A" "$SNAP_RESULT" "SWAP THE ENDS turns the picture round"; fx_shot STOPS "gm-strip-swap"; assert_regions_differ "$T" "$SNAP_RESULT" "... and the strip"
fx_click SWAPENDS; fx_click USEGRAD; fx_need COLORLO && pass "off: DARK and LIGHT again" || fail "no DARK"; fx_box STOPS && fail "the strip is still there" || pass "no strip"
fx_click USEGRAD
key Escape; wait_for 0.3 "closed"; canvas_shot "gm-c0"; C0="$SNAP_RESULT"
fx_open "gradient map..." GRADIENT-MAP; [[ "$(fx_v USEGRAD)" == 0 ]] && fx_click USEGRAD; fx_click OK
canvas_shot "gm-c1"; C1="$SNAP_RESULT"; H=$(hues "$C1"); (( H >= 5 )) && pass "OK: the layer has them: $H hues" || fail "the layer: $H hues"
key ctrl+z; canvas_shot "gm-c2"; assert_regions_same "$C0" "$SNAP_RESULT" "one undo"

info "--- another bin picked"
bin 20; is "$BIN" 20 "another gradient picked"
key ctrl+f; wait_for 0.6 "the effect again"; canvas_shot "gm-c3"; assert_regions_same "$C1" "$SNAP_RESULT" "Ctrl+F: the gradient that was used"
key ctrl+z; wait_for 0.4 "undo"
fx_open "gradient map..." GRADIENT-MAP; is "$(fx_v USEGRAD)" -1 "opens with it on"
G20="$(fx_v STOPS)"; [[ "$G20" != "$G28" ]] && pass "with the gradient picked now" || fail "still the old gradient"
fx_click CANCEL; assert_no_crash
fx_own_data_end

info "--- played from a recorded step"
mkdir -p "$P/acts" "$P/home"; : > "$P/acts/.seeded"
python3 - "$P" <<'PY'
import sys
P = sys.argv[1]
g = [(255, 0, 0)] * 100 + [(0, 0, 255)] * 56 + [(i, 255, 255 - i) for i in range(100)]   # hard edges, then a blend
al = [255] * 200 + [0] * 56                                                              # see-through from 200 on
hx = "".join("%02X%02X%02X" % c for c in g); ax = "".join("%02X" % a for a in al)
def step(n, *v): return f"ACTION 1 1 {n}\nSTEP 2112 1 0 Gradient Map\n" + "".join(f"PARAM {x}\n" for x in v)
open(P + "/acts/G.dact", "w").write("SET 1 1 G\n" + step("ALL", "USEGRAD=-1", "STOPS=" + hx) + step("SWAP", "USEGRAD=-1", "SWAPENDS=-1", "STOPS=" + hx)
    + step("FAINT", "USEGRAD=-1", "STOPS=" + hx + ax) + step("OLD", "COLORLO=#000040", "COLORHI=#FFFF40", "SWAPENDS=0"))
def ppm(n, px): open(f"{P}/{n}.ppm", "wb").write(b"P6 256 1 255\n" + bytes(v for c in px for v in c))
ppm("ALL", g); ppm("SWAP", g[::-1]); ppm("FAINT", [g[i] if al[i] else (i,) * 3 for i in range(256)])
ppm("in", [(i,) * 3 for i in range(256)])
PY
magick "$P/in.ppm" PNG32:"$P/in.png"
for a in ALL SWAP FAINT OLD; do
    ( cd "$DRAW_ROOT" && HOME="$P/home" XDG_CONFIG_HOME="$P/home/c" APPDATA="$P/home/c" XDG_DATA_HOME="$P/home/d" DRAW_DATA_DIR="$P/home/d/DRAW" XDG_CACHE_HOME="$P/home/k" LOCALAPPDATA="$P/home/k" \
        timeout --foreground -k 5 60 "$DRAW_BIN" "$P/in.png" --option "ACTIONS_DIR=$P/acts" --action "G/$a" --export "$P/$a.png" </dev/null >"$P/out.txt" 2>&1 )
    [[ -f "$P/$a.png" ]] || { fail "$a: nothing written: $(tail -2 "$P/out.txt")"; continue; }
    [[ $a == OLD ]] && { is "$(magick "$P/OLD.png" -format '%[hex:p{0,0}] %[hex:p{255,0}]' info: | tr -d ' ' | sed 's/FF$//')" "000040*FFFF40*" "an older recording: DARK and LIGHT"; continue; }
    is "$(magick compare -metric AE "$P/$a.png" "$P/$a.ppm" null: 2>&1 | awk '{print $1}')" 0 "$a: pixels that differ"
done
rm -rf "$P"
