#!/bin/bash
# =============================================================================
# true-pixel-shape-views.sh - QA test: View > TRUE PIXEL SHAPE beside the canvas (OUTPUT/PIXEL-VIEW)
# A C=128 sheet (pixels 15:32) of 4 frames of 160 x 75: one frame is square on screen.
#   1. SHIFT draws a square in frame 1; the Preview window shows it square
#   2. the full-screen preview (Num .) shows the frame and the square so
#   3. the lightbox's frame too, and drawing in it: a dot is on the pixel under the pointer, SHIFT is square
# Dump: PVW visible x y w h zoom% | ANIMFS open step frame playing zoom% x y w h | ANIMLBP .. .. (frame x y w h)
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TRUE_PIXEL_SHAPE=TRUE ONION_SKIN=0 PREVIEW_VISIBLE=1 PREVIEW_FOLLOW=0 PREVIEW_ZOOM=1 PREVIEW_MODE=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== true pixel shape: Preview, full screen, lightbox ==="
line() { grep -m1 "^$1 " "$VX_DUMP" | tr -d '\r'; }
ratio() { awk -v w="$1" -v h="$2" 'BEGIN {d = (h > 0 ? w / h : 0); exit !(w > 8 && d > .93 && d < 1.075)}' && pass "$3: $1 x $2" || { fail "$3: '$1 x $2' is not square"; screenshot "true-pixel-views-fail"; }; }
mark() { # X Y W H TEXT: the yellow square inside that box of the window
    local w h; snap_region "$1" "$2" "$3" "$4" "tpv" >/dev/null
    read -r w h <<< "$(magick "$SNAP_RESULT" -alpha off -fuzz 25% -fill black +opaque '#ffff55' -fill white -opaque '#ffff55' -trim -format '%w %h' info: 2>/dev/null)"
    ratio "${w:-0}" "${h:-0}" "$5"; }
vx_run v --new "C=128 80 COLUMNS" --new-set FRAMES=4 --new-set WIDTH=160 --new-set HEIGHT=75 --export "$VX/v.draw"; DOC="$VX/v.draw"
vx_relaunch "$DOC"; dk_settle
info "$(line CANVAS) | $(line PXS) | $(line PXV) | $(line ANIM) | $(line PVW)"
[[ "$(line PXV)" == "PXV -1 1000 2133"* ]] && pass "on from the start" || fail "off: $(line PXV)"
key shift+r; wait_for 0.4 "filled rectangle"; read -r X Y <<< "$(vx_xy 30 20)"; read -r X2 Y2 <<< "$(vx_xy 120 30)"; shift_drag "$X" "$Y" "$X2" "$Y2"; wait_for 0.6 "a square"; vx_settle
screenshot "true-pixel-views-sheet"
read -r RX RY RW RH _ <<< "$(line CANVR | cut -d' ' -f2-)"; mark "$RX" "$RY" $(( RW / 4 )) "$RH" "the square on the canvas"
read -r _ _ PX PY PW PH _ <<< "$(line PVW)"; mark $(( PX + 2 )) $(( PY + 12 )) $(( PW - 4 )) $(( PH - 14 )) "in the Preview window"
key KP_Decimal; wait_for 0.6 "full screen"; key space; wait_for 0.3 "paused"; key Home; wait_for 0.4 "frame 1"
read -r _ O _ _ _ _ FX FY FW FH _ <<< "$(line ANIMFS)"; [[ "$O" == -1 ]] && pass "full screen" || fail "no full screen: $(line ANIMFS)"
ratio "${FW:-0}" "${FH:-0}" "its frame"; mark "$FX" "$FY" "$FW" "$FH" "the square in it"; screenshot "true-pixel-views-full"
key Escape; wait_for 0.5 "closed"; vx_settle
key KP_0; wait_for 0.8 "lightbox"; vx_settle; screenshot "true-pixel-views-lightbox"
read -r _ _ _ _ _ _ _ _ F LX LY LW LH _ <<< "$(line ANIMLBP)"; [[ "$F" == 1 ]] || fail "the middle pane is '$F', not frame 1"
ratio "$LW" "$LH" "its pane"; mark "$LX" "$LY" "$LW" "$LH" "the square in it"
at() { awk -v x="$1" -v y="$2" -v a="$LX" -v b="$LY" -v w="$LW" -v h="$LH" 'BEGIN {printf "%d %d\n", a + (x + .5) * w / 160, b + (y + .5) * h / 75}'; }
key ctrl+z; wait_for 0.5 "undone"; read -r X Y <<< "$(at 90 10)"; read -r X2 Y2 <<< "$(at 140 14)"; shift_drag "$X" "$Y" "$X2" "$Y2"; wait_for 0.6 "a square"; vx_settle
mark "$LX" "$LY" "$LW" "$LH" "SHIFT in the lightbox"
key b; wait_for 0.4 "brush"; read -r X Y <<< "$(at 20 60)"; click "$X" "$Y"; wait_for 0.5 "a dot"
key ctrl+s; wait_real 1.2 "saved"; vx_run s "$DOC" --export "$VX/s.png"; read -r P Q R <<< "$(vx_px "$VX/s.png" 20,60 20,57 90,10)"
[[ "$P" == FFFF55FF && "$Q" != "$P" ]] && pass "a dot is on the pixel under the pointer" || fail "20,60 is $P, 20,57 is $Q"
[[ "$R" == FFFF55FF ]] && pass "the square starts there too" || fail "90,10 is $R"
assert_no_crash; vx_done
