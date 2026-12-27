#!/bin/bash
# =============================================================================
# marquee-keeps-brush-in.sh - QA test: the custom brush never paints outside a selection (Rick 2026-12-27: "when i draw
#   a marquee i can paint inside it but also outside it, that should not be possible?")
#   as it is, flipped, in FG, along a line, sprayed, cut at the marquee's corner, through the wand's mask;
#   with nothing selected anywhere. The other tools: marquee-keeps-paint-in.sh. native/stamp_clip.h has a
#   unit test (DEV/stamp/unit.cpp: soft masks, erasing, a locked layer, a layer with an apron).
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_RADIUS=12 RETOUCH_FEATHER=0 ANTIALIAS=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a marquee keeps the custom brush inside ==="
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
snap o
info "--- the custom brush ---"
key m; wait_for 0.4 "marquee"; dr 4 4 13 13; key ctrl+b; wait_for 0.6 "captured"; box
key b; wait_for 0.4 "brush"; dr 30 45 130 55; kept cb "custom brush"
key Home; wait_for 0.4 "flipped"; dr 30 45 130 55; kept cbf "custom brush, flipped"
key F9; wait_for 0.4 "recolored"; dr 30 45 130 55; kept cbr "custom brush, in FG"; key F9; wait_for 0.4 "its own colors"
dr 47 29 48 30; snap edge; w "$(vx_px "$VX/edge.png" 49,31 50,31 51,33)" "20A040FF 4060F0FF 4060F0FF" "a stamp over the marquee's corner is cut at its edge"; key ctrl+z; wait_for 0.5 "undo"; vx_settle
key l; wait_for 0.4 "line"; dr 30 20 130 80; kept cbl "custom brush along a line"
key k; wait_for 0.4 "spray"; dr 48 45 112 55; kept cbs "custom brush sprayed"
vx_cmd "clear custom brush"
info "--- a mask: the wand's ---"
key m; wait_for 0.4 "marquee"; dr 4 4 13 13; key ctrl+b; wait_for 0.6 "captured"; key ctrl+d; wait_for 0.4 "none"
key w; wait_for 0.4 "wand"; vn_at 8 8; click $AX $AY; wait_for 0.6 "picked"; BOX="4,4 13,13"
key b; wait_for 0.4 "brush"; key F9; wait_for 0.4 "in FG"; dr 2 9 40 9; kept cbw "custom brush through the wand's mask"
key ctrl+d; wait_for 0.4 "none"; BOX="0,0 0,0"; dr 60 9 90 9; snap free; w "$(vx_px "$VX/free.png" 60,9 90,9 | tr ' ' '\n' | grep -vc 20A040FF)" "2" "nothing selected: it paints anywhere"
vx_done
