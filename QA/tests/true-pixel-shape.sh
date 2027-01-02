#!/bin/bash
# =============================================================================
# true-pixel-shape.sh - QA test: View > TRUE PIXEL SHAPE (OUTPUT/PIXEL-VIEW)
#   1. a C=128 document (15:32) opens with square pixels; the status bar's PX box shows it in its shape: as
#      wide as before, 32/15 as tall, all of it still in the view; the document's pixels stay
#   2. a click lands on the pixel under the pointer; SHIFT draws a square that is one on screen
#   3. the box again: as it was, its zoom too; the menu row switches it as well
#   4. it stays on for the next start; a document with square pixels has no box and is not stretched
#   5. an old machine's file (.ig, .vt52, .seq) opens in its shape with the setting off; the box switches that
#      document only; its .draw opens as it was saved
# Dump: PXV on across down (thousandths) x1 x2 y (the box) | CANVR x y w h | VIEW zoom%
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== true pixel shape ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "true-pixel-shape-fail"; }; }
pxv() { grep -m1 '^PXV ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f2-4; }
size() { grep -m1 '^CANVR ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f4,5; }
zoom() { grep -m1 '^VIEW ' "$VX_DUMP" | cut -d' ' -f2; }
box() { local a b y; read -r _ _ _ _ a b y <<< "$(grep -m1 '^PXV ' "$VX_DUMP" | tr -d '\r')"; (( b > a )) || { fail "no PX box"; return; }; click $(( (a + b) / 2 )) "$y"; wait_for 0.6 "the PX box"; vx_settle; }
shape_is() { local w h; read -r w h <<< "$(size)"; awk -v w="$w" -v h="$h" -v r="$1" 'BEGIN {d = h / w / r; exit !(d > .985 && d < 1.015)}' && pass "$2: $w x $h" || { fail "$2: $w x $h, wanted 1 : $1"; screenshot "true-pixel-shape-fail"; }; }
magick -size 320x240 xc:white "PNG32:$VX/p.png"
vx_run e --new "C=128 80 COLUMNS" --new-set TRUE_PIXEL_SHAPE=0 --export "$VX/e.draw"; DOC="$VX/e.draw"
vx_relaunch "$DOC"
is "$(pxv)" "0 1000 1000" "off at first"; shape_is .3125 "640 x 200, its pixels square"; Z0="$(zoom)"; W0="$(size)"
info "--- the status bar's box ---"
box; is "$(pxv)" "-1 1000 2133" "on"; shape_is .6667 "as a C=128 shows it"; screenshot "true-pixel-shape-on"
info "--- drawing on it ---"
key b; wait_for 0.4 "brush"; read -r X Y <<< "$(vx_xy 100 150)"; click "$X" "$Y"; wait_for 0.5 "a dot"
key r; wait_for 0.4 "rectangle"; read -r X Y <<< "$(vx_xy 200 40)"; read -r X2 Y2 <<< "$(vx_xy 300 50)"
shift_drag "$X" "$Y" "$X2" "$Y2"
wait_for 0.6 "a square"; vx_settle; screenshot "true-pixel-shape-square"
key ctrl+s; wait_real 1.2 "saved"; vx_run s "$DOC" --export "$VX/s.png"
is "$(magick identify -format '%wx%h' "$VX/s.png")" "640x200" "the document is what it was"
BG="$(vx_px "$VX/s.png" 5,5)"; D="$(vx_px "$VX/s.png" 100,150)"
[[ "$D" != "$BG" ]] && pass "the dot is on the pixel under the pointer" || fail "no dot at 100,150 ($D)"
is "$(vx_px "$VX/s.png" 100,140)" "$BG" "none above it"
magick "$VX/s.png" -crop 300x120+180+20 +repage "PNG32:$VX/q.png"; read -r A B C E <<< "$(vx_box "$VX/q.png" "$D")"
awk -v w=$((C - A)) -v h=$((E - B)) 'BEGIN {d = w / h / (32 / 15); exit !(w > 60 && d > .95 && d < 1.05)}' && pass "SHIFT: $((C - A)) x $((E - B)) px, square on screen" || fail "SHIFT: '$A $B $C $E' is not square on screen"
info "--- off, the menu ---"
box; is "$(pxv)" "0 1000 1000" "off"; is "$(size)" "$W0" "as it was"; is "$(zoom)" "$Z0" "its zoom"
mn_open view; mn_click 0 4012; dk_menu_shut; vx_settle; is "$(pxv)" "-1 1000 2133" "the menu row"
info "--- the next start ---"
vx_relaunch "$DOC"; is "$(pxv)" "-1 1000 2133" "still on"
vx_relaunch "$VX/p.png"; is "$(pxv)" "0 1000 1000" "a PNG is not stretched"; shape_is .75 "320 x 240"
is "$(grep -m1 '^PXV ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f5,6)" "0 -1" "no box for square pixels"
mn_open view; mn_row 0 4012; is "$R_USE" "0" "its menu row is grey"; key Escape; wait_for 0.3 "closed"
info "--- an old machine's file ---"
printf 'G#R>1,0:C>2,2:B>10,10,600,150,0:\r\n' > "$VX/m.ig"; printf '\033E\033b1\033Y%c%cX' ' ' 'h' > "$VX/m.vt52"; printf 'HELLO' > "$VX/h.seq"
vx_relaunch "$DOC"; box; is "$(pxv)" "0 1000 1000" "the setting: off"
vx_relaunch "$VX/m.ig"; is "$(pxv)" "-1 1000 2400" "an .ig of 640 x 200 opens as the ST shows it"; screenshot "true-pixel-shape-igs"
is "$(grep -m1 '^NEWDOC ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f7-)" "4 |ATARI-ST-MED (4).GPL" "its palette: the ST's four"
box; is "$(pxv)" "0 1000 1000" "its box: square"; box; is "$(pxv)" "-1 1000 2400" "and back"
vx_relaunch "$VX/m.vt52"; is "$(pxv)" "-1 1000 2400" "a .vt52 of 80 columns"; screenshot "true-pixel-shape-vt52"
vx_relaunch "$VX/h.seq"; is "$(pxv)" "-1 1000 1067" "a C=64's .seq"
vx_run i "$VX/m.ig" --export "$VX/i.draw"; vx_relaunch "$VX/i.draw"; is "$(pxv)" "-1 1000 2400" "its .draw"
vx_relaunch "$VX/p.png"; is "$(pxv)" "0 1000 1000" "a PNG after it: square"
assert_no_crash; vx_done
