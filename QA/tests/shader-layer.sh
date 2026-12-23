#!/bin/bash
# =============================================================================
# shader-layer.sh - QA test: shader layers (TOOLS/SHADER, native/shader_pass.h): a shipped shader and a
#   .frag of one's own from the command line, an input, frames in time, a mistake named by its line, the
#   last good picture kept, saved and opened again without the file; on the canvas a point dragged, the
#   numbers in the panel, one undo step, LIVE
# Dump: SHD slot name state live runs |error|; SHDP n x y name
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== shader layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "shader-fail"; }; }
cat > "$VX/two.frag" <<'F'
uniform vec3 LEFT;   //$INPUT value=#FF0000 label="LEFT"
uniform vec2 AT;     //$INPUT value=0.5,0.5 label="AT"
uniform float SPEED; //$INPUT min=0 max=10 value=0 label="SPEED"
void main() {
    gl_FragColor = vec4(vUv.x < AT.x ? LEFT : vec3(0.0, 0.0, 1.0), 1.0);
    if (vUv.y > 0.9) gl_FragColor.g = floor(uTime * SPEED);
}
F
info "--- files ---"
vx_run a "${VX_NEW[@]}" --shader "$VX/two.frag" --export "$VX/a.png" & vx_run b "${VX_NEW[@]}" --shader "$VX/two.frag" --shader-set LEFT=#00FF00 --shader-set AT_X=0.25 --export "$VX/b.png" --export "$VX/b.draw" &
vx_run p "${VX_NEW[@]}" --shader plasma --export "$VX/p.png" & wait
is "$(vx_rc a) $(vx_px "$VX/a.png" 2,40 31,40 32,40 60,40)" "0 FF0000FF FF0000FF 0000FFFF 0000FFFF" "a .frag of one's own"
is "$(vx_px "$VX/b.png" 15,40 16,40)" "00FF00FF 0000FFFF" "--shader-set"
(( $(vx_colors "$VX/p.png") >= 8 )) && pass "PLASMA has $(vx_colors "$VX/p.png") colors" || fail "PLASMA: $(vx_colors "$VX/p.png") colors ($(vx_said p))"
sed 's/vec3(0.0, 0.0, 1.0)/vec3(0.0, 0.0 1.0)/' "$VX/two.frag" > "$VX/bad.frag"
mv "$VX/two.frag" "$VX/gone.txt"
vx_run e "${VX_NEW[@]}" --shader "$VX/bad.frag" --export "$VX/e.png" & vx_run o "$VX/b.draw" --export "$VX/o.png" & wait
[[ "$(cat "$VX/e.out")" == *"line 5"* && "$(vx_rc e)" != 0 ]] && pass "a mistake: its line" || fail "a mistake: rc $(vx_rc e) '$(vx_said e)'"
is "$(vx_px "$VX/o.png" 15,40 16,40)" "00FF00FF 0000FFFF" "opened again without its file"
mv "$VX/gone.txt" "$VX/two.frag"
info "--- canvas ---"
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=160 --new-set HEIGHT=100 --shader $VX/two.frag"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; screenshot "shader-start"
is "$(grep -m1 '^SHD ' "$VX_DUMP" | cut -d' ' -f3-5)" "TWO 1 0" "drawn"; is "$(sed -n 's/^SHDP 1 //p' "$VX_DUMP")" "80 50 AT" "its point"
drag $(vx_xy 80 50) $(vx_xy 40 30); wait_for 0.6 "dragged"; vx_settle
is "$(sed -n 's/^SHDP 1 //p' "$VX_DUMP")" "4[01] 3[01] AT" "the point dragged"; screenshot "shader-dragged"
key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(sed -n 's/^SHDP 1 //p' "$VX_DUMP")" "80 50 AT" "one undo step"
is "$(sed -n 's/^LPPV SHADER=//p' "$VX_DUMP" | head -1)" "TWO" "its panel"
info "--- its file ---"
sed -i 's/void main() {/void main() { oops/' "$VX/two.frag"; wait_real 3 "saved with a mistake"; vx_settle
[[ "$(grep -m1 '^SHD ' "$VX_DUMP")" == *"|LINE "[45]:* ]] && pass "$(grep -m1 '^SHD ' "$VX_DUMP")" || fail "a mistake: $(grep -m1 '^SHD ' "$VX_DUMP")"
snap_region $(vx_xy 100 60) 20 20 "kept"; K="$SNAP_RESULT"; sed -i 's/ oops//' "$VX/two.frag"; wait_real 3 "mended"; vx_settle
[[ "$(grep -m1 '^SHD ' "$VX_DUMP")" == *"||" ]] && pass "mended" || fail "mended: $(grep -m1 '^SHD ' "$VX_DUMP")"
snap_region $(vx_xy 100 60) 20 20 "again"; assert_regions_same "$K" "$SNAP_RESULT" "the last good picture stayed"
vx_cmd "Shader: Live"; vx_settle; R0="$(grep -m1 '^SHD ' "$VX_DUMP" | cut -d' ' -f6)"; wait_real 1 "LIVE"; vx_settle; R1="$(grep -m1 '^SHD ' "$VX_DUMP" | cut -d' ' -f6)"
(( R1 > R0 )) && pass "LIVE: $R0 -> $R1 pictures" || fail "LIVE: $R0 -> $R1"
assert_no_crash
vx_done
