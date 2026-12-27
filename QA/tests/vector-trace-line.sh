#!/bin/bash
# =============================================================================
# vector-trace-line.sh - QA test: TRACE BITMAP's line between source and trace is whole at every zoom
#   (Rick 2026-12-27: "trace bitmap line is jagged - zooming out a few steps makes it come back solid")
#   a big picture (shown smaller than it is), then every step of the wheel out and in
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE TEXTMODE_PANEL=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; vn_helpers
info "=== trace bitmap: the line ==="
TF="$VX_DUMP.trace"; rm -f "$TF"
bx() { read -r BX BY BW BH <<< "$(grep -m1 "^CFXB $1 " "$TF" | cut -d' ' -f3-)"; [[ -n "$BX" ]] || fail "no $1 in the dialog"; }
magick -size 810x1080 gradient:'#102040-#c08040' "PNG32:$VX/big.png"
vx_relaunch "$VX/big.png"
vx_cmd "Trace Bitmap"; for i in $(seq 1 60); do grep -q '^TRB 1 ' "$TF" 2>/dev/null && [[ "$(grep -m1 '^TRB ' "$TF" | cut -d' ' -f7)" == 0 ]] && break; wait_real 0.25 "the trace"; done
whole() { # WHAT: the yellow in the preview: rows with none between its first and its last
    bx PREVIEW; dk_park; snap_region $(( BX + 2 )) $(( BY + 2 )) $(( BW - 4 )) $(( BH - 4 )) "tl-$2"
    local r; r=$(magick "$SNAP_RESULT" -fill black -fuzz 3% +opaque '#ffc800' -fill white -opaque '#ffc800' -colorspace Gray -scale 1x\! -threshold 0 txt:- | awk -F'[,:]' 'NR > 1 { y = $2; if ($0 ~ /#FFFFFF|white|gray\(255\)/) { if (n && y > l + 1) gap += y - l - 1; l = y; n++ } } END { print n + 0, gap + 0 }')
    read -r N G <<< "$r"; (( N > 60 && G == 0 )) && pass "$1: one line, $N px high" || { fail "$1: $N rows of line, $G missing"; screenshot "trace-line-$2"; }
}
whole "as it opens" 0
bx PREVIEW; X=$(( BX + BW * 3 / 4 )); Y=$(( BY + BH / 3 ))
for i in 1 2 3 4 5; do scroll_down "$X" "$Y"; wait_for 0.4 "out"; whole "out $i" "out$i"; done
for i in 1 2 3 4 5 6 7; do scroll_up "$X" "$Y"; wait_for 0.4 "in"; done; whole "in again" in
key Escape; wait_for 0.6 "closed"; assert_no_crash; vx_done
