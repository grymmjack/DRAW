#!/bin/bash
# =============================================================================
# aa-move-brush.sh - QA test: ANIM > Move Brush turning the brush with anti-aliasing
#   (native/xf_soft.h, PLANS/AA-EVERYWHERE.md step 3): off = the brush's own pixels, on = soft
#   edges in the same color, a quarter turn stays exact
# Dump: MVB / MVBV, ANIMP + ANIMPM + ANIMPL (as in anim-move-3d.sh)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/move-lib.sh"
vn_helpers
info "=== Move Brush with anti-aliasing ==="
DOC="$VX/doc.draw"
vx_run mk "$M3_DIR/sheet.png" --export "$DOC"; vx_relaunch "$DOC"
m3_key KP_0; m3_read
snap() { key ctrl+s; wait_real 1.2 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
# frame F of NAME: solid bar pixels, half see-through ones, pixels in another color
fr() { magick "$VX/$1.png" -crop 32x32+$(( ($2 - 1) * 32 ))+0 +repage -depth 8 RGBA:- | python3 -c "
import sys; b = sys.stdin.buffer.read(); p = [b[i:i+4] for i in range(0, len(b), 4)]
print(sum(q[3] == 255 for q in p), sum(0 < q[3] < 255 for q in p), sum(q[3] > 40 and any(abs(q[k] - c) > 3 for k, c in enumerate((192, 64, 64))) for q in p))"; }
if [[ "$A_COUNT" != 6 || -z "${PX:-}" ]]; then
    fail "the sheet: $A_COUNT frames, pane '${PX:-}'"
else
    m3_key m; m3_read
    mouse_down "$(m3_px 12)" "$(m3_py 14)"; hover "$(m3_px 16)" "$(m3_py 16)"; sleep 0.2; hover "$(m3_px 19)" "$(m3_py 17)"; sleep 0.3
    mouse_up; wait_for 0.6 "marquee"
    m3_key ctrl+b; m3_key ctrl+shift+n
    for t in off on; do
        m3_start; m3_set 4 3 90 V_TZ; m3_key Return; m3_read; snap "$t"; screenshot "aa-move-brush-$t"
        A="$(fr $t 1)"; B="$(fr $t 3)"; C="$(fr $t 6)"; read -r F H X <<< "$B"
        w "$A / $C" "32 0 0 / 32 0 0" "$t: straight and turned 90: the bar's own 32 pixels"
        if [[ $t == off ]]; then (( F > 25 && H == 0 && X == 0 )) && pass "off: turned 36, solid pixels ($B)" || fail "off: turned 36: $B"
        else (( F > 10 && H > 8 && X == 0 )) && pass "on: turned 36, soft edges in the bar's color ($B)" || fail "on: turned 36: $B"; fi
        m3_undo; vx_cmd "toggle anti-aliasing"
    done
fi
vx_done
