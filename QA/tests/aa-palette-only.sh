#!/bin/bash
# =============================================================================
# aa-palette-only.sh - QA test: what anti-aliasing draws, and PALETTE ONLY (PLANS/AA-EVERYWHERE.md
#   step 1; Rick 2026-12-27: exactly 2x, 3x, ... stays crisp; in-between colors from the palette)
#   1. a brush stroke, a line, the eraser: off = no new color, on = in-between ones, PALETTE ONLY =
#      none that is not in the palette and no half see-through pixel
#   2. 2x stays crisp with it on; half size mixes, with PALETTE ONLY only palette colors
#   (The switch and its menu: aa-switch.sh.)
# Dump: AASW shown tools palette counts warp-hard clone-smooth wand vector text pixel-perfect
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE WARP_HARD_PIXELS=TRUE CLONE_SMOOTH=FALSE WAND_ANTIALIAS=FALSE VECTOR_ANTIALIAS=FALSE SNAP_ALL=FALSE DEFAULT_BRUSH_SHAPE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== what anti-aliasing draws ==="
DOC="$VX/doc.draw"
magick -size 160x100 xc:none -fill '#0000A3' -draw 'rectangle 0,0 79,99' -type TrueColorAlpha "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
sw() { vx_settle; sed -n 's/^AASW //p' "$DK_DUMP"; }
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; [[ -n "${AA_KEEP:-}" ]] && cp "$VX/$1.png" "$AA_KEEP/"; info "$1: $(off "$1") (not the palette's, colors)"; }
dr() { local x y; vn_at $1 $2; mouse_down $AX $AY 1; for i in 1 2 3 4 5 6; do vn_at $(( $1 + ($3 - $1) * i / 6 )) $(( $2 + ($4 - $2) * i / 6 )); hover $AX $AY; sleep 0.06; done; mouse_up 1; wait_for 0.5 "drawn"; vx_settle; }
undo() { key ctrl+z; wait_for 0.5 "undo"; vx_settle; }
# off NAME: how many different colors of NAME.png are not in the palette, or half see-through
cat > "$VX/off.py" <<'PY'
import sys, re
exec(open(sys.argv[1]).read().split("h8 =")[0])
pal = {tuple(map(int, l.split()[:3])) for l in open(sys.argv[3], encoding="latin-1") if re.match(r"\s*\d+\s+\d+\s+\d+", l)}
c = {v for r in png(sys.argv[2]) for v in r}
print(sum(1 for v in c if 0 < v[3] < 255 or (v[3] == 255 and v[:3] not in pal)), len(c))
PY
off() { python3 "$VX/off.py" "$VX/px.py" "$VX/$1.png" "$DRAW_ROOT/ASSETS/PALETTES/ANSI32 (32).GPL" 2>&1 | tail -1; }
hard() { w "$(off "$1" | cut -d' ' -f1)" 0 "$2: colors that are not the palette's"; }
soft() { local n; n="$(off "$1" | cut -d' ' -f1)"; [[ "$n" =~ ^[0-9]+$ ]] && (( n > 0 )) && pass "$2: $n in-between colors" || fail "$2: no in-between color ('$n')"; }

info "--- 1. strokes ---"
st() { key b; wait_for 0.4 "brush"; key bracketright; key bracketright; dr 20 20 140 45; key bracketleft; key bracketleft; key l; wait_for 0.4 "line"; dr 20 80 140 60; snap "$1"; undo; undo; }
st s0; hard s0 "off"
vx_cmd "toggle anti-aliasing"; st s1; soft s1 "on"
magick "$VX/s1.png" -crop 160x45+0+55 +repage "PNG32:$VX/s1l.png"; soft s1l "... the 1 px line by itself"
vx_cmd "palette only"; w "$(sw | cut -d' ' -f4)" 1 "PALETTE ONLY counts"
st s2; hard s2 "PALETTE ONLY"; screenshot "aa-switch-strokes"
key e; wait_for 0.4 "eraser"; dr 20 30 70 70; snap er; hard er "PALETTE ONLY, eraser"; undo

info "--- 2. scaling ---"
# a slanted shape in two colors, half the size and twice
magick -size 160x100 xc:none +antialias -fill '#C20000' -draw 'polygon 11,11 41,17 35,41 13,33' -fill '#4CFF4D' -draw 'polygon 17,17 29,19 23,31' -type TrueColorAlpha "$VX/q.png"
vx_run mq "$VX/q.png" --export "$DOC"; vx_relaunch "$DOC"
vx_cmd "toggle anti-aliasing"; vx_cmd "palette only"; w "$(sw | cut -d' ' -f2,3)" "1 1" "both on"
snap q0; hard q0 "the shape"
sc() { key m; wait_for 0.4 "marquee"; dr 9 9 44 44; key $1; wait_for 1.0 "$1"; key Return; wait_for 0.6 "put down"; vx_settle; snap $2; screenshot "aa-switch-$2"; undo; undo; key ctrl+d; wait_for 0.4 "no selection"; }
sc Prior x2p; hard x2p "2x, PALETTE ONLY"
sc Next h2p; hard h2p "half, PALETTE ONLY"
vx_cmd "palette only"; w "$(sw | cut -d' ' -f2,3)" "1 0" "PALETTE ONLY off"
sc Prior x2; hard x2 "2x stays crisp"
w "$(vx_count "$VX/x2.png" C20000FF)" "$(( 4 * $(vx_count "$VX/q0.png" C20000FF) ))" "... four pixels for each one"
sc Next h2; soft h2 "half"
# Edit > Transform > Scale: the corner handle pulled to exactly 2x (36 px wide -> 72), then to 1.5x
tf() { key m; wait_for 0.4 "marquee"; dr 9 9 44 44; vx_cmd "transform scale"; dr 44 44 $1 $1; wait_for 0.8 "let go"; key Return; wait_for 0.8 "applied"; vx_settle; snap $2; screenshot "aa-switch-$2"; undo; key ctrl+d; wait_for 0.4 "no selection"; }
tf 80 t2; hard t2 "Transform to exactly 2x: crisp"
w "$(vx_count "$VX/t2.png" C20000FF)" "$(( 4 * $(vx_count "$VX/q0.png" C20000FF) ))" "... four pixels for each one"
tf 62 t15; soft t15 "Transform to 1.5x"

vx_done
