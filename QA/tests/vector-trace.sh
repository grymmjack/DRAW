#!/bin/bash
# =============================================================================
# vector-trace.sh - QA test: pixels to vectors (TOOLS/VECTOR-TRACE, native/vector_trace.h)
#   1. TRACE PIXELS EXACTLY: areas grouped by color; without the source the same pixels, a
#      see-through color and a dither too; one undo step
#   2. a marquee selection limits it; a vector layer is refused
#   3. a TEXTMODE layer traced: the same pixels
#   4. TEXTMODE TO RECTANGLES: runs of blocks and backgrounds are rectangles, letters paths; the same pixels
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_ANTIALIAS=FALSE TEXTMODE_PANEL=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: pixels to vectors ==="
said() { local f; f="$(grep -m1 '^FLASH ' "$VX_DUMP" | cut -d' ' -f2-)"; [[ "$f" == *"$1"* ]] && pass "said: $f" || fail "said '$f', wanted '$1'"; }
kinds() { grep '^VECO ' "$VX_DUMP" | awk '{print $4}' | sort | uniq -c | awk '{printf "%s%s %s", (n++ ? ", " : ""), $1, $2}'; }
box() { vx_obj $1 | cut -d' ' -f5-8; }
shot() { local x1 y1; at 0 0; x1=$AX; y1=$AY; at $W $H; hover $(( AX + 40 )) $(( AY + 20 )); wait_for 0.3 "still"; snap_region $x1 $y1 $(( AX - x1 )) $(( AY - y1 )) "$1"; SHOT="$SNAP_RESULT"; }
eye() { click 9 47; wait_for 0.6 "the source layer's eye"; vx_settle; }
magick -size 64x48 xc:none +antialias -fill '#ff0000' -draw 'rectangle 4,4 23,23' -fill '#0000ff' -draw 'rectangle 10,10 15,15' -fill '#ff0000' -draw 'point 12,12' \
    -fill '#00ff0080' -draw 'rectangle 30,4 45,20' -fill '#ffffff' -draw 'line 4,40 40,28' -fill '#ff0000' -draw 'rectangle 50,30 55,40' "PNG32:$VX/a.png"
magick "$VX/a.png" \( -size 64x48 gradient:'#000000-#ffff00' -crop 14x20+0+20 +repage -ordered-dither o4x4,3 \) -geometry +48+4 -composite "PNG32:$VX/b.png"

info "--- 1. a picture ---"
W=64; H=48; vx_relaunch "$VX/a.png"; key v; wait_for 0.3 "Move"; shot a; T0="$SHOT"
vx_cmd "Trace Pixels Exactly"; vx_settle; said "TRACED: 18 SHAPES"; info "$(kinds)"
w "$(vx_obj 1 | cut -d' ' -f2) $(box 1) $(vx_obj 2 | cut -d' ' -f9)" "group 4 4 56 41 FFFF0000" "red: its three areas in a group"
eye; screenshot "vector-trace-a"; shot a-v; assert_regions_same "$T0" "$SHOT" "the same pixels without the source"
undo; undo; w "$(vx_objs)" 0 "undone"
vx_relaunch "$VX/b.png"; key v; wait_for 0.3 "Move"; shot b; T0="$SHOT"
vx_cmd "Trace Pixels Exactly"; vx_settle; info "$(kinds)"; eye; shot b-v; screenshot "vector-trace-b"; assert_regions_same "$T0" "$SHOT" "a dither: the same pixels"

info "--- 2. a selection ---"
vx_relaunch "$VX/a.png"; k m; at 0 0; X1=$AX; Y1=$AY; at 11 11; drag $X1 $Y1 $AX $AY; vx_settle
vx_cmd "Trace Pixels Exactly"; vx_settle; info "$(grep '^VECO ' "$VX_DUMP" | cut -d' ' -f4-11 | tr '\n' '|')"
w "$(vx_objs) $(box 1 | cut -d' ' -f1,2)" "2 4 4" "red and blue, only what is selected"
k ctrl+d; vx_cmd "Trace Pixels Exactly"; vx_settle; said "PICK A LAYER WITH PIXELS"

info "--- 3. TEXTMODE ---"
python3 - "$VX/t.ans" <<'P'
import sys
e = b"\x1b["
open(sys.argv[1], "wb").write(e + b"0;1;31m" + b"\xdb" * 10 + e + b"0;34m" + b"\xdc" * 5 + b"\xdf" * 5 + e + b"0;37;44m" + b" Hi there " + e + b"0m\r\n" + e + b"32m" + b"\xc4" * 8 + b"\xb0\xdd\xde" + b"\r\n")
P
W=320; H=60; vx_relaunch "$VX/t.ans"; key Escape; wait_for 0.4 "out of the text"; key v; wait_for 0.3 "Move"; vx_settle; shot t; T0="$SHOT"; screenshot "vector-trace-t0"
vx_cmd "TEXTMODE to Rectangles"; vx_settle; screenshot "vector-trace-t1"; info "$(kinds)"; info "$(grep '^VECO ' "$VX_DUMP" | cut -d' ' -f4-11 | tr '\n' '|')"
CW=$(( $(box 2 | cut -d' ' -f3) / 10 )); w "$CW" 8 "ten full blocks: one rectangle"
eye; shot t-v; assert_regions_same "$T0" "$SHOT" "the same pixels"
undo; undo; vx_relaunch "$VX/t.ans"; key Escape; wait_for 0.4 "out of the text"; vx_cmd "Trace Pixels Exactly"; vx_settle; info "$(kinds)"; key v; eye; shot t-p; assert_regions_same "$T0" "$SHOT" "traced: the same pixels"
assert_no_crash
vx_done
