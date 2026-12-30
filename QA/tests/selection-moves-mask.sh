#!/bin/bash
# =============================================================================
# selection-moves-mask.sh - QA test: a selection made of two boxes, dragged by its inside or moved with the arrow keys,
#   takes what can be painted along (2026-12-29: only the outline moved, paint still went by the old place), and one
#   Ctrl+Z brings a dragged selection back.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a moved selection takes its mask along ==="
DOC="$VX/doc.draw"
magick -size 160x100 xc:'#20A040' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
dr() { vn_at $1 $2; mouse_down $AX $AY 1; for i in 1 2 3 4 5 6; do vn_at $(( $1 + ($3 - $1) * i / 6 )) $(( $2 + ($4 - $2) * i / 6 )); hover $AX $AY; sleep 0.06; done; mouse_up 1; wait_for 0.5 "drawn"; vx_settle; }
# the box of what differs from the plain green, as X1,Y1 X2,Y2 (none = nothing)
where() { magick "$VX/$1.png" -background '#20A040' -alpha remove -alpha off -fill black -opaque '#20A040' -fill white +opaque black -format '%@' info: 2>/dev/null | awk -F'[x+]' '{ if ($1 == 0 || $1 == "" ) print "none"; else printf "%d,%d %d,%d\n", $3, $4, $3 + $1 - 1, $4 + $2 - 1 }'; }
two() { key ctrl+d; key m; wait_for 0.4 "marquee"; dr 20 20 40 30; raw_key down shift; dr 20 30 30 40; raw_key up shift; wait_for 0.3 "two boxes"; vx_settle; }
fill() { key BackSpace; wait_for 0.5 "filled"; vx_settle; snap "$1"; screenshot "sel-$1"; }
two; fill base; B="$(where base)"; info "the selection fills $B"; key ctrl+z; wait_for 0.4 "undo"
read -r a b <<< "$B"; x1=${a%,*} y1=${a#*,} x2=${b%,*} y2=${b#*,}
info "--- dragged 60 px right, 30 down ---"
two; dr 25 25 85 55; fill drag
w "$(where drag)" "$(( x1 + 60 )),$(( y1 + 30 )) $(( x2 + 60 )),$(( y2 + 30 ))" "a dragged selection fills at its new place"
key ctrl+z; wait_for 0.4 "undo the fill"; key ctrl+z; wait_for 0.5 "undo the move"; vx_settle; fill back
w "$(where back)" "$B" "Ctrl+Z puts the dragged selection back"
key ctrl+z; wait_for 0.4 "undo"
info "--- the arrow keys ---"
two; key shift+Right; key Down; wait_for 0.4 "moved"; vx_settle; fill keys
w "$(where keys)" "$(( x1 + 10 )),$(( y1 + 1 )) $(( x2 + 10 )),$(( y2 + 1 ))" "Shift+Right and Down move what is filled by 10 and 1"
key ctrl+z; wait_for 0.4 "undo"
info "--- over the edge of the canvas ---"
two; dr 25 25 5 25; fill edge
w "$(where edge)" "$(( x1 - 20 > 0 ? x1 - 20 : 0 )),$y1 $(( x2 - 20 )),$y2" "what is left on the canvas is filled, nothing else"
vx_done
