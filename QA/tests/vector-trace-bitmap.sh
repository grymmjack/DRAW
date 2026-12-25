#!/bin/bash
# =============================================================================
# vector-trace-bitmap.sh - QA test: the TRACE BITMAP dialog (GUI/TRACE-BITMAP, native/vector_smooth.h)
#   1. COLORS: the counts it shows are the layer it makes; one undo step; ESC makes nothing
#   2. OUTLINE: AUTO THRESHOLD, INVERT; PIXELS: the pixels' own edges
#   3. a selection limits it; the last values and presets come back
#   4. ALL VISIBLE: above every layer, from a vector layer too
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_ANTIALIAS=FALSE TEXTMODE_PANEL=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: trace bitmap ==="
TF="$VX_DUMP.trace"; rm -f "$TF"
OLD_XDG="${XDG_DATA_HOME-__unset__}"; mkdir -p "$VX/data/DRAW"; export XDG_DATA_HOME="$VX/data" DRAW_DATA_DIR="$VX/data/DRAW"
tl() { grep -m1 "^$1 " "$TF" 2>/dev/null | cut -d' ' -f2-; }
tv() { sed -n "s/^TRBV $1=//p" "$TF" | head -1; }
rest() { local i; wait_real 0.5 "the change"; for i in $(seq 1 40); do wait_real 0.25 "the trace"; [[ "$(tl TRB | cut -d' ' -f6)" == 0 ]] && return; done; fail "the trace does not end"; }
topen() { local i; vx_cmd "Trace Bitmap"; for i in $(seq 1 30); do [[ "$(tl TRB)" == 1* ]] && break; wait_real 0.25 "the dialog"; done; rest; }
tshut() { local i; for i in $(seq 1 30); do [[ "$(tl TRB)" == 0 ]] && break; wait_real 0.25 "closing"; done; vx_settle; }
bx() { read -r BX BY BW BH <<< "$(grep -m1 "^CFXB $1 " "$TF" | cut -d' ' -f3-)"; [[ -n "$BX" ]] || fail "no $1 in the dialog"; }
bc() { bx "$1"; click $(( BX + BW * ${2:-50} / 100 )) $(( BY + BH / 2 )); rest; } # ID [percent across]
num() { bx "n_$1"; click $(( BX + BW / 3 )) $(( BY + BH / 2 )); key ctrl+a; type_text "$2"; key Tab; rest; w "$(tv $1)" "$2" "$1 typed"; }
box() { vx_obj $1 | cut -d' ' -f5-8; }
magick -size 96x64 xc:white +antialias -fill '#203040' -draw 'circle 30,32 30,12' -fill '#d02020' -draw 'rectangle 60,10 85,50' -fill '#203040' -draw 'point 90,60' "PNG32:$VX/a.png"

info "--- 1. colors ---"
vx_relaunch "$VX/a.png"; key v; wait_for 0.3 "Move"
topen; screenshot "vector-trace-bitmap-a"; w "$(tv MODE) $(tl TRB | cut -d' ' -f2,4)" "COLORS 3 3" "three colors, three shapes"; info "$(tl TRBS)"
num COLORS 2; w "$(tl TRB | cut -d' ' -f2)" 2 "cut down to two"; num COLORS 8; N="$(tl TRB | cut -d' ' -f2)"
bx PREVIEW; snap_region $BX $BY $BW $BH fine; P0="$SNAP_RESULT"; bc FINE 5; bx PREVIEW; snap_region $BX $BY $BW $BH coarse; assert_regions_differ "$P0" "$SNAP_RESULT" "fine, then the pixels"; bc FINE 5
bc UX_GB; screenshot "vector-trace-bitmap-ground"; bx UX_GW; bx UX_GM; bc UX_GT; w "$(tl TRB | cut -d' ' -f6)" 0 "another ground traces nothing again"
bc c_STACK 80; w "$(tv STACK)" 0 "cut-out"; bc c_STACK 20; w "$(tv STACK)" 1 "layered"
bx PREVIEW; drag $(( BX + BW / 2 )) $(( BY + BH / 2 )) $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.4 "the line"; S1="$(tl TRB | cut -d' ' -f5)"; (( S1 > 60 && S1 < 95 )) && pass "the line moves: $S1 %" || fail "the line is at $S1 %"
# (yellow, with a handle, as in the effect windows - Rick, 2026-12-25: it could not be seen)
bx PREVIEW; snap_region $(( BX + BW * 3 / 4 - 8 )) $BY 16 $BH "trace-line"; YL=$(magick "$SNAP_RESULT" -fill black +opaque '#ffc800' -threshold 1% -format '%[fx:int(mean*1000)]' info:); (( YL > 20 )) && pass "the line is yellow ($YL / 1000)" || fail "no yellow line ($YL / 1000)"
bc OK; tshut; w "$(vx_objs)" "$N" "the layer has them"; info "$(grep '^VECO ' "$VX_DUMP" | cut -d' ' -f4-11 | tr '\n' '|')"; w "$(box 1)" "0 0 96 64" "white under it all"
screenshot "vector-trace-bitmap-b"; undo; w "$(vx_objs)" 0 "one undo"
topen; key Escape; tshut; w "$(vx_objs)" 0 "ESC makes nothing"

info "--- 2. outline, pixels ---"
topen; bc c_MODE 10; w "$(tv MODE) $(tl TRB | cut -d' ' -f2)" "OUTLINE 1" "one shape"
bc AUTO; A="$(tv LIGHT)"; (( A > 15 && A < 99 )) && pass "auto threshold: $A" || fail "auto threshold: $A"
num LIGHT 20; key Return; tshut; w "$(box 1 | awk '{printf "%.0f %.0f %.0f %.0f", $1, $2, $3, $4}')" "10 12 51 53" "darker than 20 %: the disc alone, its speck left out"
undo; topen; w "$(tv MODE) $(tv LIGHT)" "OUTLINE 20" "the last values"; bc INVERT 8; w "$(tv INVERT)" -1 "inverted"
bc RESET; w "$(tv MODE) $(tv LIGHT) $(tv INVERT) $(tv SOURCE)" "COLORS 50 0 LAYER" "RESET: the defaults"
bc c_MODE 60; w "$(tv MODE) $(tl TRB | cut -d' ' -f2,4)" "EXACT 4 3" "pixels: four areas, three colors"; screenshot "vector-trace-bitmap-c"
bc c_MODE 90; w "$(tv MODE) $(tl TRB | cut -d' ' -f2,4)" "ART 4 3" "pixel art: as many"; screenshot "vector-trace-bitmap-d"; N="$(tl TRB | cut -d' ' -f3)"; bc SHARP 5; M="$(tl TRB | cut -d' ' -f3)"; (( M > N )) && pass "the box rounded: $N, then $M nodes" || fail "square corners: $N, without $M nodes"
bc c_MODE 60; key Escape; tshut

info "--- 3. a selection, presets ---"
k m; at 55 0; X1=$AX; Y1=$AY; at 95 63; drag $X1 $Y1 $AX $AY; vx_settle
topen; bx INSIDE; bx PRESET; w "$(tv INSIDE) $(tl TRB | cut -d' ' -f2)" "-1 3" "only what is selected: white, red, the speck"
bc INSIDE 8; w "$(tv INSIDE)" 0 "all of it"; bc INSIDE 8
[[ -f "$DRAW_DATA_DIR/TRACE-PRESETS/LOGO.uxp" ]] && pass "the presets are there" || fail "no presets"
w "$(tl TRBP)" PIXELS "the preset the values are"; bc PRESET; key Up; key Up; key Up; key Return; rest; w "$(tl TRBP) $(tv MODE) $(tv SPECK)" "LOGO OUTLINE 4" "a preset"; bc OK; tshut; w "$(box 1)" "60 10 86 51" "the red box"

info "--- 4. all visible, from the vector layer ---"
k ctrl+d; topen; w "$(tv SOURCE)" ALL "a vector layer: all that is visible"; bc c_MODE 35; w "$(tl TRB | cut -d' ' -f1)" 1 "still open"; key Return; tshut; (( $(vx_objs) >= 3 )) && pass "$(vx_objs) shapes" || fail "$(vx_objs) shapes"
assert_no_crash
[[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"; unset DRAW_DATA_DIR
vx_done
