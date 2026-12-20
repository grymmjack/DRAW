#!/bin/bash
# =============================================================================
# palette-golden-colors.sh — QA test: Palette > Generate Golden Ratio Colors
# from FG (action 2037, PALETTE_LOADER_create_golden; QB64_GJ_LIB
# CLR_golden_colors).
#
#   - steps the FG to a color with a hue (Previous FG Color), runs the command from
#     the command palette
#   - a "Golden RRGGBB.gpl" lands in the user's PALETTES/CREATED folder: 4 colors
#     named Main / Accent / Complementary / Contrast, Main = the FG in its name
#   - the colors match the formula worked out here independently (HSB: accent
#     hue - 137.5, complementary saturation x 0.382 + brightness 38.2% nearer
#     full, contrast brightness x 0.382), within 1 per channel
#   - Generate OKLCh Ramp (same save + switch helper) still works
#
# Palettes go to a scratch XDG_DATA_HOME (QA sandboxes only the config folder).
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Palette: Golden Ratio Colors from FG ==="

GC_DIR="/tmp/draw-qa-golden-$$"
mkdir -p "$GC_DIR/data"
GC_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$GC_DIR/data"
# (DRAW_DATA_DIR too: XDG_DATA_HOME moves the data folder on Linux only - Windows read %APPDATA%
# and the presets never reached the scratch folder, thinkpad 2026-12-16)
export DRAW_DATA_DIR="$(native_path "$GC_DIR/data/DRAW")"
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"

palette_run() { key question; wait_for 0.4 "palette"; type_text "$1"; wait_for 0.3 "filter"; key Return; wait_for 0.8 "$1"; }
GC_CREATED="$GC_DIR/data/DRAW/PALETTES/CREATED"

# DRAW starts on white (ANSI32's last chip), which makes every color white /
# gray: one chip back is a color with a hue. Generating switches to the new
# palette, so the FG is stepped before that.
gc_is_gray() { python3 -I -c "import sys; h=sys.argv[1]; r,g,b=(int(h[i:i+2],16) for i in (0,2,4)); sys.exit(0 if max(r,g,b)-min(r,g,b) < 40 else 1)" "$1"; }
palette_run "previous fg color"
palette_run "golden ratio colors"
GC_FILES=( "$GC_CREATED"/Golden\ *.gpl )
GC_HEX=$(basename "${GC_FILES[0]}" .gpl); GC_HEX=${GC_HEX#Golden }
if [[ -f "${GC_FILES[0]}" ]]; then
    pass "the command wrote $(basename "${GC_FILES[0]}")"
else
    fail "no Golden *.gpl in $GC_CREATED: $(ls -R "$GC_DIR/data" 2>/dev/null | tr '\n' ' ')"
fi

GC_CHECK=$(python3 -I - "${GC_FILES[0]}" <<'EOF'
import colorsys, re, sys
p = sys.argv[1]
lines = open(p).read().splitlines()
hexname = re.search(r'Golden ([0-9A-F]{6})\.gpl$', p).group(1)
ent = [l.split(None, 3) for l in lines if re.match(r'^\d+ \d+ \d+ ', l)]
names = [e[3] for e in ent]
if names != ['Main', 'Accent', 'Complementary', 'Contrast']:
    print('names', names); sys.exit()
phi = (1 + 5 ** .5) / 2; g = 1 - 1 / phi
r, gg, b = (int(hexname[i:i + 2], 16) / 255 for i in (0, 2, 4))
h, s, v = colorsys.rgb_to_hsv(r, gg, b)
want = [(h, s, v), (h - (360 - 360 / phi) / 360, s, v), (h, s * g, v + (1 - v) * g), (h, s, v * g)]
for (wh, ws, wv), e in zip(want, ent):
    w = [round(c * 255) for c in colorsys.hsv_to_rgb(wh % 1, ws, wv)]
    got = [int(x) for x in e[:3]]
    if max(abs(a - c) for a, c in zip(w, got)) > 1:
        print('color', e[3], got, 'want', w); sys.exit()
print('ok #' + hexname + ' ' + ' '.join('%02X%02X%02X' % tuple(int(x) for x in e[:3]) for e in ent))
EOF
)
gc_is_gray "$GC_HEX" && fail "the FG is gray (#$GC_HEX): pick another chip"
[[ "$GC_CHECK" == ok* ]] && pass "4 colors, named, by the formula: ${GC_CHECK#ok }" || fail "palette contents: $GC_CHECK"


# The OKLCh ramp shares the rescan / switch (PALETTE_LOADER_switch_to_file); so
# does the pigment mix, which needs an opaque BG (QA starts on a clear one)
palette_run "generate oklch ramp"
ls "$GC_CREATED"/Ramp\ *.gpl >/dev/null 2>&1 \
    && pass "the OKLCh ramp still writes its palette" \
    || fail "ramp / mix: $(ls "$GC_CREATED" | tr '\n' ' ')"
assert_no_crash

draw_quit; draw_settle
if [[ "$GC_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$GC_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$GC_DIR"
info "=== Palette: Golden Ratio Colors: done ==="
