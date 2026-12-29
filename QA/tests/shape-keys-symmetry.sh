#!/bin/bash
# =============================================================================
# shape-keys-symmetry.sh - QA test (2026-12-29, found while checking the video manual): Backspace takes back the last
#   point of a curve being made (it filled the layer); A D W S while a 3D die is dragged move its light (A took another
#   tool and the die was lost); a filled polygon is mirrored by the symmetry like the other shapes.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== curve, die and polygon keys ==="
DOC="$VX/doc.draw"
magick -size 160x100 xc:'#20A040' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; screenshot "shape-$1"; }
ck() { vn_at $1 $2; click $AX $AY; wait_real 0.5 "clicked"; }
# px that are not the plain green, in the part W H X Y
px() { magick "$VX/$1.png" -background '#20A040' -alpha remove -alpha off -crop "$2" +repage -fill black -opaque '#20A040' -fill white +opaque black -format '%[fx:round(mean*w*h)]' info:; }
info "--- a curve: Backspace ---"
key q; wait_for 0.4 "bezier"; ck 20 20; ck 60 20; ck 60 80
key BackSpace; wait_for 0.4 "last point gone"; vx_settle; key Return; wait_for 0.6 "curve done"; vx_settle; snap curve
A="$(px curve 60x10+10+15)"; B="$(px curve 160x60+0+35)"
[[ "$A" =~ ^[0-9]+$ ]] && (( A >= 30 && A < 200 )) && pass "the curve is there ($A px)" || fail "the curve's first part: '$A' px"
w "$B" "0" "nothing below it: the last point is gone and the layer was not filled"
key ctrl+z; wait_for 0.5 "undo"; vx_settle
info "--- a filled polygon with symmetry ---"
key F7; wait_for 0.4 "vertical symmetry"; key shift+p; wait_for 0.4 "filled polygon"
ck 20 20; ck 50 25; ck 30 60; key Return; wait_for 0.6 "closed"; vx_settle; snap poly
L="$(px poly 78x100+0+0)"; R="$(px poly 78x100+82+0)"
[[ "$L" =~ ^[0-9]+$ ]] && (( L > 300 )) && pass "the polygon is filled ($L px)" || fail "the polygon: '$L' px"
[[ "$R" =~ ^[0-9]+$ ]] && (( R > L - 40 && R < L + 40 )) && pass "and mirrored ($R px)" || fail "its mirror: '$R' px, the polygon $L"
key ctrl+z; wait_for 0.5 "undo"; vx_settle; key F8; wait_for 0.3 "symmetry off"
info "--- a die: the light keys ---"
bar() { local id x y cw; read -r _ id x y cw _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$id" ]] || { fail "no control $1 in the bar"; return; }
    click $(( x + cw / 2 )) $(( y + 7 )); wait_for 0.5 "bar $1"; vx_settle; }
key s; wait_for 0.5 "smart shapes"; vx_settle; bar 72   # KIND: the die (GUI/SEL-BAR.BI)
vn_at 40 20; mouse_down $AX $AY 1; for p in "60 35" "80 50" "95 65"; do vn_at $p; hover $AX $AY; sleep 0.1; done
for k in a d w s q; do raw_key down $k; sleep 0.2; raw_key up $k; sleep 0.15; done
vn_at 96 66; hover $AX $AY; sleep 0.2; mouse_up 1; wait_for 0.7 "die drawn"; vx_settle; snap die
D="$(px die 90x70+25+10)"; [[ "$D" =~ ^[0-9]+$ ]] && (( D > 100 )) && pass "the die is drawn ($D px)" || fail "the die is lost: '$D' px"
vx_done
