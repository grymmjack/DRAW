#!/bin/bash
# =============================================================================
# palette-from-image.sh - QA test: Palette > CREATE FROM IMAGE... (PALETTE_LOADER_create_from_image_dialog)
#   1. the window counts the picture's colors and shows the ones it takes; slider, box, wheel, RESET
#   2. CREATE writes <data>/PALETTES/CREATED/<picture> <n>.gpl with those colors and keeps MAX COLORS
#   3. a layer moved past the canvas edge and an invisible one: only what is seen counts
#   4. CANCEL writes nothing
#   5. a photo: DOWNSAMPLE IMAGE and SAMPLE RECT come on by themselves, each changes what is sampled; the
#      colors stand for the whole picture, not its top left corner (Rick 2026-12-27: "too naieve")
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PALETTE_CREATE_MAX_COLORS=32
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Create palette from image ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
PF="$DRAW_ROOT/QA/.dock-dump.txt.palimg"; PD="$(mktemp -d /tmp/draw-qa-pal-XXXXXX)"
# 40 columns of 8 px, each its own color; the lower half red
python3 - "$PD/strip.ppm" <<'P'
import sys
row=b''.join(bytes((i*6, 255-i*5, (i*37)%256))*8 for i in range(40))
open(sys.argv[1],'wb').write(b'P6 320 200 255\n'+row*100+bytes((255,0,0))*320*100)
P
magick "$PD/strip.ppm" "PNG32:$PD/strip.png"
pfi() { grep -m1 '^PFI ' "$PF" 2>/dev/null | cut -d' ' -f2-; } # open max shown in-all
pbox() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^PFIB $1 " "$PF")"; [[ -n "$BX" ]] || fail "no $1 in the window"; }
popen() { local i; rm -f "$PF"; park_mouse; key question; wait_for 0.6 "command palette"; type_text "Create Palette from Image"; wait_for 0.4 "filtered"; key Return
    for i in $(seq 1 20); do wait_real 0.15 "the window"; [[ "$(pfi)" == 1* ]] && return; done; fail "the window did not open"; }
pclick() { pbox "$1"; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "$1"; }
DRAW_EXTRA_ARGS="$PD/strip.png"; fx_own_data
GD="$DRAW_DATA_DIR/PALETTES/CREATED"

info "--- 1. what it takes ---"
popen; screenshot "palette-from-image"
fx_is "$(pfi)" "1 32 32 41 1 1 41" "32 of the 41 colors, no sampling: few colors"
pbox N_MAX; click $(( BX + 8 )) $(( BY + BH / 2 )); key ctrl+a; type_text "2*4"; key Tab; wait_for 0.4 "typed a sum"; fx_is "$(pfi)" "1 8 8 41 1 1 41" "2*4 typed: 8"
pbox S_MAX; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "wheel"; [[ "$(pfi)" == "1 7 7 41 "* || "$(pfi)" == "1 9 9 41 "* ]] && pass "the wheel: one step ($(pfi))" || fail "wheel: $(pfi)"
pbox S_MAX; click $(( BX + BW - 3 )) $(( BY + BH / 2 )); wait_for 0.4 "the slider's end"; read -r _ m n _ <<< "$(pfi)"; (( m > 240 && n == 41 )) && pass "$m at most: all 41" || fail "slider's end: $(pfi)"
screenshot "palette-from-image-all"
pclick RESET; fx_is "$(pfi)" "1 32 32 41 1 1 41" "RESET: 32"

info "--- 2. created ---"
pbox N_MAX; click $(( BX + 8 )) $(( BY + BH / 2 )); key ctrl+a; type_text 12; key Return Return; wait_for 1.0 "created"
fx_is "$(pfi)" 0 "Enter in the box: closed"
F="$GD/strip 12.gpl"; [[ -f "$F" ]] && pass "strip 12.gpl" || fail "no strip 12.gpl: $(command ls "$GD" 2>&1 | head -3)"
fx_is "$(grep -c ' Color ' "$F" 2>/dev/null)" 12 "twelve colors in it"
grep -q "^255 0 0 " "$F" && pass "the red of the lower half is one of them" || fail "no red: $(grep Color "$F" | head -3)"

info "--- 3. what is seen ---"
canvas_focus v; drag "$CANVAS_CX" "$CANVAS_CY" $(( CANVAS_CX - 40 )) "$CANVAS_CY"; wait_for 0.5 "the layer moved left"
popen; read -r _ m n a _ <<< "$(pfi)"; fx_is "$m" 12 "MAX COLORS kept"; (( a < 41 && a > 20 )) && pass "$a colors: those moved off the canvas do not count" || fail "moved: $(pfi)"

info "--- 4. cancel ---"
N0="$(command ls "$GD" | wc -l)"; key Escape; wait_for 0.6 "closed"; fx_is "$(pfi)|$(command ls "$GD" | wc -l)" "0|$N0" "ESC: nothing written"
assert_no_crash

info "--- 5. a photo ---"
# tan above, dark below, a small blue place at the bottom right; noise on all of it
magick -size 800x600 xc:'#1a1620' -fill '#b09a80' -draw 'rectangle 0,0 799,150' -fill '#2846d8' -draw 'rectangle 720,500 799,599' -seed 5 -attenuate 0.15 +noise Gaussian -depth 8 "PNG32:$PD/photo.png"
DRAW_EXTRA_ARGS="$PD/photo.png"; fx_again; popen; screenshot "palette-from-image-photo"
read -r _ m n a d q l <<< "$(pfi)"; fx_is "$d $q" "2 8" "800 px: half the size, squares of 8"; (( l < 2000 && a > 2000 )) && pass "$a colors, $l sampled" || fail "sampled: $(pfi)"
pclick RECTBY_16; read -r _ _ _ _ d q l2 <<< "$(pfi)"; (( q == 16 && l2 <= l )) && pass "16: $l2" || fail "16: $(pfi)"
pclick DOWNBY_8; read -r _ _ _ _ d q l3 <<< "$(pfi)"; (( d == 8 && l3 <= l2 )) && pass "an eighth: $l3" || fail "an eighth: $(pfi)"
pclick RECT; pclick DOWN; read -r _ _ _ _ d q l4 <<< "$(pfi)"; fx_is "$d $q $l4" "1 1 $a" "both off: every color"
pclick RECTBY_2; read -r _ _ _ _ d q _ <<< "$(pfi)"; fx_is "$d $q" "1 1" "the buttons wait for the tick"
pclick RESET; read -r _ _ _ _ d q _ <<< "$(pfi)"; fx_is "$d $q" "2 8" "RESET: as it opened"
pbox N_MAX; click $(( BX + 8 )) $(( BY + BH / 2 )); key ctrl+a; type_text 3; key Return Return; wait_for 1.0 "created"
F="$GD/photo 3.gpl"; K="$(grep ' Color ' "$F" 2>/dev/null | tr -d '\r' | awk '{ if ($3 > 150) b++; else if ($1 > 130) t++; else if ($1 < 60) d++ } END { print t + 0, d + 0, b + 0 }')"
fx_is "$K" "1 1 1" "three colors: tan, dark and the small blue place"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
[[ "$PD" == /tmp/draw-qa-pal-* ]] && rm -rf "$PD"
info "=== done ==="
