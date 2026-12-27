#!/bin/bash
# =============================================================================
# aa-drawing.sh - QA test: drawing with anti-aliasing (PLANS/AA-EVERYWHERE.md step 3; Rick 2026-12-27)
#   1. Fill beside a soft edge: off = the edge's pixels stay as they were (a pale rim), on = as if the
#      thing had been drawn on the filled color, PALETTE ONLY = only the palette's colors; one undo step
#   2. a click with a 1 px brush = one solid pixel, a stroke is soft
#   3. a line's arrow: off = no in-between color, on = soft; inside a selection only (it went over it)
#   4. a 1 px line in the transparent color takes soft shares away
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE DEFAULT_BRUSH_SHAPE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== drawing with anti-aliasing ==="
DOC="$VX/doc.draw"
cat > "$VX/fl.py" <<'PY'
import sys, re
exec(open(sys.argv[1]).read().split("h8 =")[0])
a, b = png(sys.argv[3]), png(sys.argv[4]); W = len(a[0]); H = len(a); F = b[1][1]
if sys.argv[2] == "rim":      # soft pixels of a / those b left as they were / worst distance from "drawn on F"
    n = same = worst = 0 # (the ink is C20000 on black; the fill is FG = white)
    for y in range(H):
        for x in range(W):
            v = a[y][x][0]
            if 0 < v < 194:
                n += 1; same += a[y][x] == b[y][x]
                worst = max(worst, max(abs(F[i] * (194 - v) / 194 + (v if i == 0 else 0) - b[y][x][i]) for i in range(3)))
    print(n, same, int(worst), int(F != a[1][1]))
elif sys.argv[2] == "pal":    # colors that b has and a not, outside the palette
    pal = {tuple(map(int, l.split()[:3])) for l in open(sys.argv[5], encoding="latin-1") if re.match(r"\s*\d+\s+\d+\s+\d+", l)}
    print(len({v for r in b for v in r if v[:3] not in pal or v[3] < 255} - {v for r in a for v in r}))
else:                          # pixels changed: count, half ones (not the full color of (cx, cy)), outside the box
    x1, y1, x2, y2 = map(int, sys.argv[5:9]); ch = [(x, y) for y in range(H) for x in range(W) if a[y][x] != b[y][x]]
    cs = {b[y][x] for x, y in ch}; print(len(ch), len(cs), sum(1 for x, y in ch if not (x1 <= x <= x2 and y1 <= y <= y2)))
PY
fl() { python3 "$VX/fl.py" "$VX/px.py" "$@" 2>&1 | tail -1; }
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
aa() { vx_cmd "toggle anti-aliasing"; }
open_pic() { vx_run "m$1" "$VX/$1.png" --export "$DOC"; vx_relaunch "$DOC"; vx_run "e$1" "$DOC" --export "$VX/${1}0.png"; }
dr() { local x y; vn_at $1 $2; mouse_down $AX $AY 1; for i in 1 2 3 4 5 6; do vn_at $(( $1 + ($3 - $1) * i / 6 )) $(( $2 + ($4 - $2) * i / 6 )); hover $AX $AY; sleep 0.06; [[ $i == 4 && -n "${5:-}" ]] && { key $5; sleep 0.1; }; done; mouse_up 1; wait_for 0.5 "drawn"; vx_settle; }

info "--- 1. fill ---"
magick -size 160x100 xc:black -fill '#C20000' -draw 'circle 60,50 60,20' -draw 'line 100,95 150,10' -type TrueColorAlpha "$VX/d.png"
open_pic d
park_mouse; key f; wait_for 0.4 "fill"
c 5 90; snap f0; read -r N SAME WORST DID <<< "$(fl rim "$VX/d0.png" "$VX/f0.png")"
(( DID == 1 && N > 50 && SAME == N )) && pass "off: all $N soft pixels stay as they were" || fail "off: soft $N same $SAME filled $DID"
undo; aa
c 5 90; snap f1; read -r N SAME WORST DID <<< "$(fl rim "$VX/d0.png" "$VX/f1.png")"
(( DID == 1 && SAME < N / 10 && WORST < 50 )) && pass "on: the fill goes in under the edge (worst $WORST of 255)" || fail "on: soft $N same $SAME worst $WORST filled $DID"
screenshot "aa-drawing-fill"
undo; snap f2; w "$(fl ch "$VX/d0.png" "$VX/f2.png" 0 0 0 0 | cut -d' ' -f1)" 0 "Ctrl+Z: one step, all back"
vx_cmd "palette only"; park_mouse; key f; wait_for 0.3 "fill"; c 5 90; snap f3
w "$(fl pal "$VX/d0.png" "$VX/f3.png" "$DRAW_ROOT/ASSETS/PALETTES/ANSI32 (32).GPL")" "0" "PALETTE ONLY: new colors that are not the palette's"
undo; vx_cmd "palette only"

info "--- 2. a click, a stroke ---"
magick -size 160x100 xc:black -type TrueColorAlpha "$VX/e.png"; open_pic e; aa
park_mouse; key b; wait_for 0.4 "brush"
vn_at 40 40; AX=$(( AX + 1 )); click $AX $AY; wait_for 0.6 "click"; vx_settle; snap c1
w "$(fl ch "$VX/e0.png" "$VX/c1.png" 0 0 159 99 | cut -d' ' -f1,2)" "1 1" "a click near a pixel's edge: one solid pixel"
undo; dr 20 20 140 45; snap c2; read -r N C _ <<< "$(fl ch "$VX/e0.png" "$VX/c2.png" 0 0 159 99)"
(( N > 100 && C > 5 )) && pass "a stroke: $N pixels in $C shades" || fail "a stroke: $N pixels, $C shades"
undo

info "--- 3. a line's arrow ---"
key l; wait_for 0.4 "line"; for i in 1 2 3 4; do key bracketright; done
dr 40 30 110 60 e; snap a1; read -r N1 C1 _ <<< "$(fl ch "$VX/e0.png" "$VX/a1.png" 0 0 159 99)"; screenshot "aa-drawing-arrow"; undo
aa; dr 40 30 110 60 e; snap a0; read -r N0 C0 _ <<< "$(fl ch "$VX/e0.png" "$VX/a0.png" 0 0 159 99)"; undo
(( C0 == 1 && N0 > 200 )) && pass "off: $N0 pixels, one color" || fail "off: $N0 pixels in $C0 colors"
(( C1 > 5 && N1 > N0 )) && pass "on: soft ($C1 shades)" || fail "on: $N1 pixels in $C1 shades"
key m; wait_for 0.4 "marquee"; dr 20 10 109 90; key l; wait_for 0.4 "line"
for t in off on; do
    dr 40 30 106 60 e; snap "k$t"; read -r N C O <<< "$(fl ch "$VX/e0.png" "$VX/k$t.png" 20 10 109 90)"
    (( N > 200 && O == 0 )) && pass "$t: the arrow stays inside the selection ($N pixels)" || fail "$t: $N pixels, $O of them outside the selection"
    undo; aa
done
key ctrl+d; wait_for 0.4 "no selection"; for i in 1 2 3 4; do key bracketleft; done; vx_settle
vx_done
