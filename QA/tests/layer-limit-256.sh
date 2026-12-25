#!/bin/bash
# =============================================================================
# layer-limit-256.sh - QA test: a picture may have 256 layers, of any kind (NUM_LAYERS' default;
#   CLAY_MAX, TOOLS/CODE-LAYER-RUN: vector, 3D, RIP, teletext, shader and code layers stopped at 64)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== 256 layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
is "$(sed -n 's/^NUM_LAYERS=\([0-9]*\).*/\1/p' "$DRAW_ROOT/DRAW.cfg.default")" 256 "the shipped config"
is "$("$DRAW_BIN" --options-list 2>/dev/null | awk '$1=="NUM_LAYERS"{print $3}')" 256 "--options-list"
# 80 vector layers, a 4 x 4 square each: all drawn, all kept in the .draw
A=(); for i in $(seq 0 79); do
    echo "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"160\" height=\"100\"><rect x=\"$(( i % 16 * 10 ))\" y=\"$(( i / 16 * 10 ))\" width=\"4\" height=\"4\" fill=\"#00aa00\"/></svg>" > "$VX/m$i.svg"
    A+=(--vector-svg "$VX/m$i.svg")
done
vx_run m --new vga "${A[@]}" --option NUM_LAYERS=256 --export "$VX/m.draw" --export "$VX/m.png"; is "$(vx_rc m)" 0 "80 vector layers"
n() { magick "$1" -alpha on -fill black +opaque '#00AA00' -fill white -opaque '#00AA00' -alpha off -format '%[fx:round(mean*w*h)]' info:; }
is "$(n "$VX/m.png")" 1280 "every one is drawn (80 x 16 pixels)"
vx_run r "$VX/m.draw" --option NUM_LAYERS=256 --export-set DRAW=1 --export "$VX/r.svg" --export "$VX/r.png"; is "$(vx_rc r)" 0 "opened again"
is "$(grep -c 'draw:layer=' "$VX/r.svg")" 80 "still 80 vector layers"
is "$(n "$VX/r.png")" 1280 "the same picture"
vx_done
