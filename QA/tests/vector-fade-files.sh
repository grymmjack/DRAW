#!/bin/bash
# =============================================================================
# vector-fade-files.sh - QA test: the fill's and the stroke's own transparency in files: SVG for
#   others and PDF look as DRAW does
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a fade of the fill's and the stroke's own, in files ==="
cat > "$VX/f.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:draw="https://github.com/grymmjack/DRAW" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#ff0000" stroke="#0000ff" stroke-width="12" draw:alpha-fill="L50 60 130 60 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF 0.5|1 #00FFFFFF 0.5" draw:alpha-stroke="L38 60 38 88 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF 0.5|1 #00FFFFFF 0.5"/>
<rect x="180" y="30" width="100" height="60" fill="#00ff00" stroke="#ff00ff" stroke-width="12" draw:alpha="L190 60 270 60 0 0 0 1 0 0 1 0 0|0 #FFFFFFFF 0.5|1 #00FFFFFF 0.5"/>
<g><rect x="60" y="120" width="60" height="50" fill="#ffff00" stroke="#000000" stroke-width="8"/></g>
</svg>
S
al() { python3 -c 'import sys; print(int(sys.argv[1][6:8], 16))' "$(vx_px "$1" $2)"; }  # a pixel's alpha
vx_run b --new vga --vector-svg "$VX/f.svg" --export "$VX/b.png"; vx_run s --new vga --vector-svg "$VX/f.svg" --export "$VX/o.svg"; vx_run p --new vga --vector-svg "$VX/f.svg" --export "$VX/o.pdf"; w "$(vx_rc s) $(vx_rc p)" "0 0" "exported as SVG and PDF"
w "$(grep -o 'mask="url' "$VX/o.svg" | wc -l) $(grep -c 'draw:' "$VX/o.svg")" "3 0" "the SVG: three masks, nothing only DRAW knows"
cmpto() { local p b=""; for p in 60,60 90,60 120,60 142,40 142,74 90,32 230,60 276,32; do read -r a0 a1 <<< "$(al "$VX/b.png" $p) $(al "$1" $p)"; (( a0 - a1 > 14 || a1 - a0 > 14 )) && b="$b $p:$a0/$a1"; done; [[ -z "$b" ]] && pass "$2 looks the same" || fail "$2:$b"; }
if command -v rsvg-convert >/dev/null; then rsvg-convert "$VX/o.svg" -o "$VX/o.png"; magick "$VX/o.png" PNG32:"$VX/o2.png"; cmpto "$VX/o2.png" "the SVG in another program"; fi
if command -v pdftocairo >/dev/null; then pdftocairo -png -transp -singlefile -scale-to-x 320 -scale-to-y 200 "$VX/o.pdf" "$VX/q"; magick "$VX/q.png" PNG32:"$VX/q2.png"; cmpto "$VX/q2.png" "the PDF in another program"; fi
assert_no_crash
vx_done
