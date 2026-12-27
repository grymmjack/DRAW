#!/bin/bash
# =============================================================================
# aa-sweep.sh - QA test: every drawing tool with anti-aliasing off, on and PALETTE ONLY
#   (PLANS/AA-EVERYWHERE.md step 7; Rick 2026-12-27: "when that AA button is on in toolbox,
#   EVERYTHING gets AA, if it's off nope"). A page of 4 x 4 cells of 80 x 50 px, each tool in its own:
#   off = only palette colors there, on = in-between ones, PALETTE ONLY = only palette colors again.
#   Each time every cell has something drawn in it.
#   (Fill, arrows, a click: aa-drawing. Effects: aa-effects, aa-effects-2. Scaling, eraser: aa-palette-only.)
# AA_SWEEP_MODES="off" draws only those pages; AA_SWEEP_KEEP=DIR keeps the pictures (to compare "off" with another build's).
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE DEFAULT_BRUSH_SHAPE=0 DEFAULT_BRUSH_SIZE=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== every tool: anti-aliasing off, on, palette only ==="
DOC="$VX/doc.draw"
magick -size 320x200 xc:black -fill '#C20000' -draw 'rectangle 4,104 75,145' -type TrueColorAlpha "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; cp "$DOC" "$VX/clean.draw"
cat > "$VX/sw.py" <<'PY'
import sys, re
exec(open(sys.argv[1]).read().split("h8 =")[0])
pal = {tuple(map(int, l.split()[:3])) for l in open(sys.argv[2], encoding="latin-1") if re.match(r"\s*\d+\s+\d+\s+\d+", l)}
a, b = png(sys.argv[3]), png(sys.argv[4])
for i in range(16): # cell: pixels changed, of them not in a palette color (clear is fine: the eraser)
    x, y = i % 4 * 80, i // 4 * 50; ch = [b[q][p] for q in range(y, y + 50) for p in range(x, x + 80) if a[q][p] != b[q][p]]
    print(len(ch), sum(1 for v in ch if v[3] and (v[:3] not in pal or v[3] < 255)))
PY
at() { X0=$(( $1 % 4 * 80 )); Y0=$(( $1 / 4 * 50 )); }
dr() { local i; vn_at $(( X0 + $1 )) $(( Y0 + $2 )); mouse_down $AX $AY 1; for i in 1 2 3 4 5; do vn_at $(( X0 + $1 + ($3 - $1) * i / 5 )) $(( Y0 + $2 + ($4 - $2) * i / 5 )); hover $AX $AY; sleep 0.04; done; mouse_up 1; wait_for 0.5 "drawn"; }
cl() { vn_at $(( X0 + $1 )) $(( Y0 + $2 )); click $AX $AY; wait_real 0.45 "click"; }
t() { park_mouse; key "$1"; wait_for 0.4 "$2"; }
big() { local i; for i in 1 2 3 4; do key bracketright; done; }
small() { local i; for i in 1 2 3 4; do key bracketleft; done; }
# S picks the smart shape of last time, a second one within 0.6 s the next (100 POLYGON 101 PIE 102
# ROUNDED 103 TAB 104 PILL 105 PAC-MAN 106 3D ...)
ss() { local i; draw_focus; park_mouse; for i in 1 2 3 4 5 6 7 8 9 10 11; do
        raw_key down s; sleep 0.08; raw_key up s; [[ $i -gt 1 ]] && { sleep 0.15; raw_key down s; sleep 0.08; raw_key up s; }
        wait_real 0.75 "smart shape"; vx_settle; [[ "$(grep -m1 '^PAINT ' "$DK_DUMP" | cut -d' ' -f3)" == "$1" ]] && return 0; done; fail "no smart shape $1"; }
NAMES=("round brush" "1 px line" "ellipse" "filled ellipse" "polygon" "filled polygon" "bezier" "spray" "eraser" "smart polygon" "pie" "rounded rect" "pill" "pac-man" "3D cube" "square brush")
page() { # draws all of it, the picture -> $VX/$1.png
    # (the file was made with the square brush, the default: \ makes it round)
    at 15; t b brush; big; dr 10 10 68 38; t backslash round; at 0; dr 10 10 68 38; small
    at 1; t l line; dr 6 8 74 41
    at 2; t c ellipse; dr 8 6 70 42; at 3; t shift+c "filled ellipse"; dr 8 6 70 42
    at 4; t p polygon; cl 8 8; cl 70 16; cl 30 42; key Return; wait_for 0.6 "closed"
    at 5; t shift+p "filled polygon"; cl 8 8; cl 70 16; cl 30 42; key Return; wait_for 0.6 "closed"
    at 6; t q bezier; cl 8 40; cl 40 8; cl 70 36; key Return; wait_for 0.8 "curve"
    at 7; t k spray; key bracketright; dr 30 24 50 26; key bracketleft; big; big; at 8; t e eraser; dr 14 12 64 38; small; small
    at 9; ss 100; dr 40 25 52 40; at 10; ss 101; dr 40 25 52 40; at 11; ss 102; dr 10 6 70 44
    at 12; ss 104; dr 6 8 74 38; at 13; ss 105; dr 40 25 52 40; at 14; ss 106; dr 14 10 56 40
    vx_settle; key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; screenshot "aa-sweep-$1"
    [[ -n "${AA_SWEEP_KEEP:-}" ]] && cp "$VX/$1.png" "$AA_SWEEP_KEEP/"
}
vx_run p0 "$DOC" --export "$VX/p0.png"
for mode in ${AA_SWEEP_MODES:-off on palette}; do
    cp "$VX/clean.draw" "$DOC"; vx_relaunch "$DOC"
    [[ $mode == on || $mode == palette ]] && vx_cmd "toggle anti-aliasing"
    [[ $mode == palette ]] && vx_cmd "palette only"
    info "--- $mode: $(grep -m1 '^AASW' "$DK_DUMP") ---"
    page $mode
    mapfile -t R < <(python3 "$VX/sw.py" "$VX/px.py" "$DRAW_ROOT/ASSETS/PALETTES/ANSI32 (32).GPL" "$VX/p0.png" "$VX/$mode.png" 2>&1)
    for i in "${!NAMES[@]}"; do
        read -r N O <<< "${R[$i]}"
        if ! [[ "$N" =~ ^[0-9]+$ ]] || (( N < 20 )); then fail "$mode, ${NAMES[$i]}: hardly anything drawn ($N)"
        elif [[ $mode == on ]]; then (( O > 3 )) && pass "$mode, ${NAMES[$i]}: $O of $N pixels in between" || fail "$mode, ${NAMES[$i]}: hard ($O of $N)"
        else (( O == 0 )) && pass "$mode, ${NAMES[$i]}: palette colors only ($N pixels)" || fail "$mode, ${NAMES[$i]}: $O of $N pixels not in the palette"; fi
    done
done
vx_done
