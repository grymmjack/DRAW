#!/bin/bash
# =============================================================================
# mouse-half-pixel.sh - QA test: _MOUSEX / _MOUSEY have a fraction ([macOS] half pixels on a Retina
# screen), and QB64's \ and an INTEGER round it: the pointer on the right half of a pixel drew on the
# next one (2026-12-24). MOUSE_px% (INPUT/MOUSE.BM) rounds down.
#   1. no routine of DRAW's divides or keeps a raw _MOUSEX / _MOUSEY
#   2. a one pixel brush at DRAW's scale 1 lands under the pointer for eight columns in a row
#      ([macOS] the pointer on the half pixel each time: the rounding was off on every other one)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== the pointer on half a pixel ==="
RAW=$(cd "$DRAW_ROOT" && grep -nE '_MOUSE[XY]\b' CFG/*.BM CORE/*.BM GUI/*.BM INPUT/*.BM OUTPUT/*.BM TOOLS/*.BM AI/*.BM _COMMON.BM DRAW.BAS 2>/dev/null \
    | grep -vE ":[0-9]+: *'" | sed "s/ '[^\"]*\$//" | grep -E '_MOUSE[XY]\b' | sed -E 's/MOUSE_px%\(_MOUSE[XY]\)//g; s/INT\(_MOUSE[XY]//g' | grep -E '_MOUSE[XY]\b' | grep -vE '_LOGINFO|ptsPerImg#|DLGM_[XR]') # (DLGM_X / RX: DOUBLEs)
[[ -z "$RAW" ]] && pass "every _MOUSEX / _MOUSEY goes through MOUSE_px%" || fail "raw: $(head -3 <<< "$RAW" | tr '\n' ' ')"

magick -size 40x24 'xc:#404040' "PNG32:$VX/w.png"
F="$VX/d.draw"; vx_run mk "$VX/w.png" --export "$F"; vx_relaunch "$F"
key b; wait_for 0.4 "brush"; vx_settle
half=0; [[ "$(uname)" == Darwin ]] && (( DISPLAY_SCALE == 2 )) && half=1
for i in 0 1 2 3 4 5 6 7; do
    read -r x y <<< "$(vx_xy $(( 4 + i * 4 )) $(( 2 + i * 2 )))"
    if (( half )); then read -r ax ay <<< "$(_abs "$x" "$y")"; driver_input_move $(( ax + 1 )) $(( ay + 1 )); sleep 0.1; driver_input_button click 1; sleep 0.5
    else click "$x" "$y"; fi
    wait_for 0.3 "dot $i"
done
key ctrl+s; wait_real 1.2 "saved"; vx_run ex "$F" --export "$VX/o.png"
GOT=$(magick "$VX/o.png" txt: | grep -v '^#' | grep -vi '#404040' | sed 's/:.*//' | tr '\n' ' ')
# (off the Mac the harness's click moves a screen pixel in the press: at scale 1 that is one of DRAW's)
(( half == 0 && DISPLAY_SCALE == 1 )) && GOT=$(tr ' ' '\n' <<< "$GOT" | awk -F, 'NF == 2 && $1 % 4 != 1' | tr '\n' ' ')
[[ "$GOT" == "4,2 8,4 12,6 16,8 20,10 24,12 28,14 32,16 " ]] && pass "each dot under the pointer: $GOT" || fail "dots at $GOT, wanted 4,2 8,4 ... 32,16"
vx_done
