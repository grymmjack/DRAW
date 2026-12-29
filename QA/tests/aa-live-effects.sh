#!/bin/bash
# =============================================================================
# aa-live-effects.sh - QA test: live effects and shader layers follow the anti-aliasing switch
#   (Rick 2026-12-29: "if antialias is on ... the code and live effects do not AA"; TOOLS/SHADER, native/shader_pass.h)
#   1. AA off: hard pixels, on: soft ones, the same area; what an effect does not move stays as it was
#   2. STROKE and the shadows soften their own edges; a straight side stays crisp and as wide
#   3. PALETTE ONLY: no color that is not in the palette or was not there; a picture saved hard opens hard
#   4. a shader layer; an effect that is about colors only has no box
#   5. in the program: the AA box in the panel, the AA button on a layer with effects, undo
# Dump: AASW ...; AAL slot:S0|1; LPPV I_ANTIALIAS=...
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
vx_same() { magick compare -metric AE "$1" "$2" null: 2>&1 | cut -d" " -f1; } # how many pixels differ
info "=== anti-aliasing: live effects and shader layers ==="
magick -size 64x48 xc:none -fill '#FF0000' -draw 'rectangle 20,12 43,31' -type TrueColorAlpha "PNG32:$VX/in.png"
AAON=(--option ANTIALIAS=TRUE) AAOFF=(--option ANTIALIAS=FALSE) PALO=(--option AA_PALETTE_ONLY=TRUE)
st() { # FILE -> colors (alpha counted), how many pixels are see-through but not clear, opaque pixels' worth
    magick "$1" -depth 8 rgba:- | python3 -c '
import sys; d = sys.stdin.buffer.read(); p = [d[i:i+4] for i in range(0, len(d), 4)]
print(len(set(q if q[3] else b"" for q in p)), sum(0 < q[3] < 255 for q in p), round(sum(q[3] for q in p) / 255))'; }
info "--- 1. moved edges ---"
for e in SWIRL WAVE RIPPLE; do
    vx_run off "${AAOFF[@]}" "$VX/in.png" --effect $e --export "$VX/off-$e.png" --export "$VX/off-$e.draw" & vx_run on "${AAON[@]}" "$VX/in.png" --effect $e --export "$VX/on-$e.png" & vx_run zero "${AAON[@]}" "$VX/in.png" --effect $e --effect-set ANTIALIAS=0 --export "$VX/zero-$e.png" & wait
    read -r c0 s0 a0 <<< "$(st "$VX/off-$e.png")"; read -r c1 s1 a1 <<< "$(st "$VX/on-$e.png")"
    (( c0 == 2 && s0 == 0 )) && pass "$e, AA off: hard ($c0 colors)" || fail "$e, AA off: $c0 colors, $s0 soft pixels"
    (( s1 > 8 && a1 > a0 * 9 / 10 && a1 < a0 * 11 / 10 )) && pass "$e, AA on: $s1 soft pixels, its size $a1 of $a0" || fail "$e, AA on: $c1 colors, $s1 soft, size $a1 of $a0"
    w "$(vx_same "$VX/off-$e.png" "$VX/zero-$e.png")" 0 "$e: the effect's own ANTIALIAS=0 is the hard picture"
done
vx_run far "${AAON[@]}" "$VX/in.png" --effect SWIRL --effect-set SIZE=10 --export "$VX/far.png"
w "$(vx_px "$VX/far.png" 20,12 43,31 19,12 21,20)" "FF0000FF FF0000FF 00000000 FF0000FF" "what the swirl does not reach is untouched"
info "--- 2. a line and shadows round it ---"
vx_run s0 "${AAOFF[@]}" "$VX/in.png" --effect STROKE --effect-set SIZE=4 --effect-set COLOR=#00FF00 --export "$VX/s0.png" & vx_run s1 "${AAON[@]}" "$VX/in.png" --effect STROKE --effect-set SIZE=4 --effect-set COLOR=#00FF00 --export "$VX/s1.png" & vx_run d1 "${AAON[@]}" "$VX/in.png" --effect "DROP SHADOW" --effect-set SOFT=0 --effect-set ANGLE=300 --effect-set DISTANCE=5 --effect-set OPACITY=100 --export "$VX/d1.png" & vx_run l1 "${AAON[@]}" "$VX/in.png" --effect "LONG SHADOW" --effect-set ANGLE=300 --export "$VX/l1.png" & wait
w "$(vx_px "$VX/s1.png" 16,20 15,20 30,8 30,7 47,20 48,20)" "00FF00FF 00000000 00FF00FF 00000000 00FF00FF 00000000" "STROKE 4: straight sides 4 wide, crisp"
read -r c0 s0 a0 <<< "$(st "$VX/s0.png")"; read -r c1 s1 a1 <<< "$(st "$VX/s1.png")"
(( s0 == 0 && s1 >= 8 )) && pass "its corners: $s1 soft pixels (off: none)" || fail "corners: $s0 / $s1 soft"
(( $(st "$VX/d1.png" | cut -d' ' -f2) > 10 && $(st "$VX/l1.png" | cut -d' ' -f2) > 10 )) && pass "DROP SHADOW and LONG SHADOW at an angle: soft" || fail "shadows: $(st "$VX/d1.png") / $(st "$VX/l1.png")"
info "--- 3. PALETTE ONLY, and a file ---"
vx_run p1 "${AAON[@]}" "${PALO[@]}" "$VX/in.png" --effect SWIRL --export "$VX/p1.png" & vx_run o1 "${AAON[@]}" "$VX/off-SWIRL.draw" --export "$VX/o1.png" & vx_run i1 "${AAON[@]}" "$VX/in.png" --effect INVERT --effect-set ANTIALIAS=1 --export "$VX/i1.png" & wait
read -r c1 s1 a1 <<< "$(st "$VX/p1.png")"; (( c1 <= 3 && s1 == 0 )) && [[ "$(vx_same "$VX/p1.png" "$VX/off-SWIRL.png")" != 0 ]] && pass "PALETTE ONLY: $c1 colors (red, clear and the palette's nearest red), and rounder than the hard one" || fail "PALETTE ONLY: $c1 colors, $s1 soft"
w "$(vx_same "$VX/o1.png" "$VX/off-SWIRL.png")" 0 "saved with it off, opened with it on: as it was"
[[ "$(vx_rc i1)" != 0 ]] && pass "INVERT has no such box" || fail "INVERT took ANTIALIAS"
info "--- 4. a shader layer ---"
vx_run r0 "${VX_NEW[@]}" "${AAOFF[@]}" --shader RAYS --export "$VX/r0.png" & vx_run r1 "${VX_NEW[@]}" "${AAON[@]}" --shader RAYS --export "$VX/r1.png" & vx_run r2 "${VX_NEW[@]}" "${AAON[@]}" "${PALO[@]}" --shader RAYS --export "$VX/r2.png" & wait
read -r c0 _ <<< "$(st "$VX/r0.png")"; read -r c1 _ <<< "$(st "$VX/r1.png")"
(( c0 == 2 && c1 > 8 )) && pass "RAYS: $c0 colors hard, $c1 soft" || fail "RAYS: $c0 / $c1 colors"
info "PALETTE ONLY: $(st "$VX/r2.png")"
info "--- 5. in the program ---"
sw() { vx_settle; sed -n 's/^AASW //p' "$VX_DUMP" | cut -d' ' -f$1; }
bx() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BH" ]]; }
DRAW_EXTRA_ARGS="$VX/in.png --effect INVERT --effect SWIRL"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; dk_park
snap_region $(vx_xy 12 6) 160 120 "hard"; HARD="$SNAP_RESULT"
bx I_ANTIALIAS && { click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.8 "AA"; dk_park; vx_settle; snap_region $(vx_xy 12 6) 160 120 "soft"; SOFT="$SNAP_RESULT"; assert_regions_differ "$HARD" "$SOFT" "the AA box: soft"; screenshot "aa-live-box"; } || fail "no AA box in the panel"
key ctrl+z; wait_for 0.6 "undo"; dk_park; vx_settle; snap_region $(vx_xy 12 6) 160 120 "undone"; assert_regions_same "$HARD" "$SNAP_RESULT" "undo: hard again"
vx_cmd "toggle anti-aliasing"; w "$(sw 1)" 1 "the AA button"; dk_park; vx_settle; snap_region $(vx_xy 12 6) 160 120 "button"; assert_regions_same "$SOFT" "$SNAP_RESULT" "... softens the layer's effects too"
vx_cmd "toggle anti-aliasing"; dk_park; vx_settle; snap_region $(vx_xy 12 6) 160 120 "button-off"; assert_regions_same "$HARD" "$SNAP_RESULT" "and off again"
assert_no_crash
vx_done
