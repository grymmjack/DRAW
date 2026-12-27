#!/bin/bash
# =============================================================================
# marquee-keeps-paint-in.sh - QA test: nothing paints outside a selection (Rick 2026-12-27: "when i draw
#   a marquee i can paint inside it but also outside it, that should not be possible?")
#   every painting tool drawn right across a box marquee: something changes inside, nothing outside.
#   (The custom brush: marquee-keeps-brush-in.sh.) A new painting tool gets a line here.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_RADIUS=12 RETOUCH_FEATHER=0 ANTIALIAS=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a marquee keeps paint inside ==="
DOC="$VX/doc.draw"
magick -size 160x100 xc:'#20A040' -fill '#4060F0' -draw 'rectangle 4,4 13,13' -fill '#208040' -draw 'rectangle 56,40 59,60' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
dr() { local x y; vn_at $1 $2; mouse_down $AX $AY ${5:-1}; for i in 1 2 3 4 5 6; do vn_at $(( $1 + ($3 - $1) * i / 6 )) $(( $2 + ($4 - $2) * i / 6 )); hover $AX $AY; sleep 0.06; done; mouse_up ${5:-1}; wait_for 0.5 "drawn"; vx_settle; }
# how many px differ (compare -metric AE gives a part of 1 for one px: ImageMagick 7.1.2)
ae() { magick \( "$1" -background magenta -alpha remove -alpha off \) \( "$2" -background magenta -alpha remove -alpha off \) -compose difference -composite -separate -evaluate-sequence max -threshold 0 -format '%[fx:round(mean*w*h)]' info: 2>&1; }
BOX="50,30 109,69"
# kept NAME TEXT: against o.png, outside $BOX nothing changed and inside something did
kept() { local a b; snap "$1"; screenshot "keep-$1"
    for f in o "$1"; do magick "$VX/$f.png" -alpha set -channel RGBA -fill black -draw "rectangle $BOX" "$VX/$f-out.png"; done
    a="$(ae "$VX/o-out.png" "$VX/$1-out.png")"; b="$(ae "$VX/o.png" "$VX/$1.png")"
    w "$a" "0" "$2: px changed outside the marquee"; [[ "$b" =~ ^[0-9]+$ ]] && (( b > 0 )) && pass "$2: $b px changed" || fail "$2: nothing drawn inside ('$b')"
    key ctrl+z; wait_for 0.5 "undo"; vx_settle; }
box() { key m; wait_for 0.4 "marquee"; dr 50 30 109 69; }
snap o; box
info "--- the paint tools ---"
key b; wait_for 0.4 "brush"; dr 30 45 130 55; kept brush "brush"
key d; wait_for 0.4 "dot"; dr 80 50 81 50; kept dot "dot"
key l; wait_for 0.4 "line"; dr 30 20 130 80; kept line "line"
key shift+r; wait_for 0.4 "filled rectangle"; dr 30 20 80 80; kept rect "filled rectangle"
key shift+c; wait_for 0.4 "filled ellipse"; dr 30 20 130 80; kept ell "filled ellipse"
key k; wait_for 0.4 "spray"; dr 48 45 112 55; kept spray "spray"
key e; wait_for 0.4 "eraser"; dr 30 45 130 55; kept erase "eraser"
key f; wait_for 0.4 "fill"; vn_at 80 50; click $AX $AY; wait_for 0.5 "filled"; vx_settle; kept fill "fill"
vx_cmd "Retouch: Pixelate"; vx_settle; dr 40 48 120 52; kept pixelate "a retouch tool"
vx_done
