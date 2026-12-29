#!/bin/bash
# =============================================================================
# layer-effects.sh - QA test: live effects (TOOLS/LAYER-FX, GUI/LAYER-FX-PANEL): a shader on a picture
#   layer, Shift+click on the row's fx badge (on / off), mix, blend mode, order, a code effect, a style, save and open, a group; in the program the
#   panel adds, moves, switches off and deletes, the layer's own pixels stay, APPLY, MERGE DOWN, undo
# Dump: LFX slot count builds stale job sel; LFXE n kind on mix blend name |error|; LPPD 1 = a list of the form is open
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== live effects ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "fx-fail"; }; }
n() { grep -m1 '^LFX ' "$VX_DUMP" | cut -d' ' -f$1; }
names() { sed -n 's/^LFXE [0-9]* [0-9]* \([0-9]*\) [0-9]* [0-9]* \([^ ]*\) .*/\1\2/p' "$VX_DUMP" | tr '\n' ' ' | sed 's/ $//'; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BH" ]]; }
press() { box "$1" || { fail "no box for $1"; return; }; click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.6 "$1"; vx_settle; }
lane_menu() { box LANE_$1 || { fail "no lane $1"; return; }; right_click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.4 "its menu"; hover $((BX + BW / 2 + 6)) $((BY + BH / 2 + 5)); vx_settle; press $2_$1; }
python3 - "$VX/in.png" <<'P'
import sys, zlib, struct
w, h = 64, 48; raw = b"".join(b"\0" + b"".join(bytes((200, 100, 50, 255)) if 20 <= x < 40 and 10 <= y < 30 else b"\0\0\0\0" for x in range(w)) for y in range(h))
c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw)) + c(b"IEND", b""))
P
info "--- files ---"
vx_run i "$VX/in.png" --effect INVERT --export "$VX/i.png" --export "$VX/i.draw" & vx_run m "$VX/in.png" --effect INVERT --effect-set MIX=50 --export "$VX/m.png" & vx_run s "$VX/in.png" --effect STROKE --effect-set COLOR=#00FF00 --effect "DROP SHADOW" --effect-set SOFT=0 --effect-set OPACITY=100 --export "$VX/s.png" & wait
is "$(vx_rc i) $(vx_px "$VX/i.png" 25,20 5,5)" "0 379BCDFF 00000000" "INVERT"
[[ "$(vx_px "$VX/m.png" 25,20)" =~ ^(7F|80)(7F|80)(7F|80)FF$ ]] && pass "MIX 50: $(vx_px "$VX/m.png" 25,20)" || fail "MIX 50: $(vx_px "$VX/m.png" 25,20)"
is "$(vx_px "$VX/s.png" 19,20 25,20 25,33 5,5)" "00FF00FF C86432FF 000000FF 00000000" "STROKE, then DROP SHADOW: past the layer's edge"
vx_run o "$VX/i.draw" --export "$VX/o.png" & vx_run b "$VX/in.png" --effect "COLOR OVERLAY" --effect-set COLOR=#808080 --effect-set BLEND=MULTIPLY --export "$VX/b.png" & vx_run t "$VX/in.png" --effect STICKER --export "$VX/t.png" & wait
is "$(vx_px "$VX/o.png" 25,20)" "379BCDFF" "saved and opened again"; is "$(vx_px "$VX/b.png" 25,20)" "643219FF" "MULTIPLY"; is "$(vx_px "$VX/t.png" 18,20)" "FFFFFFFF" "a style"
vx_run c "$VX/in.png" --effect POSTERIZE --effect-set LEVELS=2 --export "$VX/c.png" & vx_run x "$VX/in.png" --effect NOSUCH --export "$VX/x.png" & wait
is "$(vx_px "$VX/c.png" 25,20)" "FF0000FF" "POSTERIZE"; [[ "$(vx_rc x)" != 0 && "$(cat "$VX/x.out")" == *"no such effect"* ]] && pass "no such effect: said" || fail "NOSUCH: rc $(vx_rc x) $(vx_said x)"
QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
vx_run d --option "CODE_QB64PE=$QB" "$VX/in.png" --effect DITHER --effect INVERT --export "$VX/d.png" --export "$VX/d.draw"
[[ "$(vx_rc d)" == 0 && "$(vx_px "$VX/d.png" 5,5)" == 00000000 && "$(vx_box "$VX/d.png")" == "$(vx_box "$VX/in.png")" && "$(vx_px "$VX/d.png" 24,20 25,20 26,20 27,20)" != "379BCDFF 379BCDFF 379BCDFF 379BCDFF" ]] && pass "a code effect, then a shader" || fail "DITHER: rc $(vx_rc d) $(vx_px "$VX/d.png" 24,20 25,20 26,20 27,20) $(vx_said d)"
USERPROFILE="$VX/home/q" vx_run q --option CODE_QB64PE=/nowhere/qb64pe "$VX/in.png" --effect DITHER --export "$VX/q.png"; [[ "$(vx_rc q)" != 0 && "$(cat "$VX/q.out")" == *"live effect DITHER"* ]] && pass "no compiler: said" || fail "no compiler: rc $(vx_rc q) $(cat "$VX/q.out")"
info "--- panel ---"
# behind --vector-svg / --rip / --model the effect is for that layer (it went to the empty one under it)
echo "<svg xmlns='http://www.w3.org/2000/svg' width='64' height='48'><rect x='10' y='10' width='20' height='20' fill='#ff0000'/></svg>" > "$VX/v.svg"
vx_run v1 "${VX_NEW[@]}" --vector-svg "$VX/v.svg" --effect INVERT --export "$VX/v1.png" & vx_run v2 "${VX_NEW[@]}" --effect INVERT --vector-svg "$VX/v.svg" --export "$VX/v2.png" & vx_run v3 "${VX_NEW[@]}" --model "$DRAW_ROOT/SAMPLES/3D/HOUSE.obj" --export "$VX/v3.png" & wait
vx_run v4 "${VX_NEW[@]}" --model "$DRAW_ROOT/SAMPLES/3D/HOUSE.obj" --effect INVERT --export "$VX/v4.png"
is "$(vx_px "$VX/v1.png" 20,20)" "00FFFFFF" "--vector-svg, then --effect: on the vector layer"; is "$(vx_px "$VX/v2.png" 20,20)" "FF0000FF" "--effect first: not on it"
DF=$(magick compare -metric AE "$VX/v3.png" "$VX/v4.png" null: 2>&1 | sed 's/[ (.].*//'); (( $(vx_colors "$VX/v3.png") > 1 && DF > 20 )) && pass "--model, then --effect: on the model ($DF pixels)" || fail "--model, then --effect: $DF pixels, $(vx_colors "$VX/v3.png") colors, $(vx_said v3)"
DRAW_EXTRA_ARGS="$VX/in.png --effect INVERT --effect STROKE"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; screenshot "fx-start"
is "$(names)" "1INVERT 1STROKE" "two effects"; is "$(n 7)" 2 "the panel has the top one"
lane_menu 2 DOWN; is "$(names)" "1STROKE 1INVERT" "DOWN"; key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(names)" "1INVERT 1STROKE" "undo"
lane_menu 1 COPY; is "$(names)" "1INVERT 1INVERT 1STROKE" "COPY the lower one"; lane_menu 2 DELETE; is "$(names)" "1INVERT 1STROKE" "DELETE"
vx_cmd "Live Effects: On"; vx_settle; is "$(names)" "0INVERT 0STROKE" "off"; snap_region $(vx_xy 22 12) 30 30 "own"; OWN="$SNAP_RESULT"; screenshot "fx-off"
key ctrl+z; wait_for 0.6 "undo"; vx_settle; snap_region $(vx_xy 22 12) 30 30 "fx"; FX="$SNAP_RESULT"; assert_regions_differ "$OWN" "$FX" "with them again"
vx_cmd "Live Effects: Apply"; vx_settle; is "$(names)" "" "APPLY: none left"; snap_region $(vx_xy 22 12) 30 30 "applied"; assert_regions_same "$FX" "$SNAP_RESULT" "it looks the same"
key ctrl+z; wait_for 0.8 "undo"; vx_settle; is "$(names)" "1INVERT 1STROKE" "one undo step"
info "--- a color typed without its # ---"
iv() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
press LANE_2; snap_region 0 40 60 120 "toolbox"; TB="$SNAP_RESULT"
box I_COLOR && click $((BX + BW / 2)) $((BY + BH / 2)); wait_for 0.4 "the COLOR field"; key ctrl+a; type_text "ffc040"; wait_for 0.4 "typed"; key Tab; wait_for 0.6 "Tab"; vx_settle
is "$(iv I_COLOR)" "#[fF][fF][cC]040" "it gets its #"; screenshot "fx-color"
dk_park 2>/dev/null; vx_settle; snap_region 0 40 60 120 "toolbox"; assert_regions_same "$TB" "$SNAP_RESULT" "Tab left the field: DRAW's panels stay"
key ctrl+z; wait_for 0.6 "undo"; vx_settle
info "--- an open list ---"
lst() { grep -m1 '^LPPD ' "$VX_DUMP" | cut -d' ' -f2; }
blends() { sed -n 's/^LFXE [0-9]* [0-9]* [0-9]* [0-9]* \([0-9]*\) .*/\1/p' "$VX_DUMP" | tr '\n' ' '; }
BL="$(blends)"; is "$(lst)" 0 "no list is open"; press BLEND_1; is "$(lst)" 1 "a click opens the BLEND list"; screenshot "fx-list"
key Escape; wait_for 0.5 "Esc"; vx_settle; is "$(lst)" 0 "Esc closes it"; is "$(blends)" "$BL" "nothing was picked"
press BLEND_1; is "$(lst)" 1 "open again"
click $(( VIEWPORT_W * 6 / 10 )) $(( VIEWPORT_H - 5 )); wait_for 0.5 "a click elsewhere"; vx_settle; is "$(lst)" 0 "a click elsewhere closes it"
is "$(names)" "1INVERT 1STROKE" "the effects are as they were"
info "--- the row's fx badge ---"
badge() { read -r FXB_X FXB_Y <<< "$(lm_at ${1:-0} 3)"; } # its middle on row N
badge; shift_click $FXB_X $FXB_Y; wait_for 0.6 "shift+click"; vx_settle; is "$(names)" "0INVERT 0STROKE" "Shift+click the badge: off"
snap_region $(vx_xy 22 12) 30 30 "badge-off"; assert_regions_same "$OWN" "$SNAP_RESULT" "the layer's own pixels show"; screenshot "fx-badge-off"
shift_click $FXB_X $FXB_Y; wait_for 0.6 "shift+click"; vx_settle; is "$(names)" "1INVERT 1STROKE" "Shift+click again: on"
vx_cmd "New Layer"; vx_settle; is "$(names)" "" "a new layer above has none"
badge 1; shift_click $FXB_X $FXB_Y; wait_for 0.6 "shift+click"; vx_settle; is "$(names)" "0INVERT 0STROKE" "the badge of a layer that is not current: that layer's, and it is current now"
key ctrl+z; wait_for 0.6 "undo"; vx_settle; key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(names)" "1INVERT 1STROKE" "undo: on again, the new layer gone"
info "--- painting, groups, merging ---"
B="$(n 4)"; click $(vx_xy 30 40); wait_for 0.6 "a dot"; vx_settle; (( $(n 4) > B )) && pass "painting: the effects follow" || fail "painting: $B -> $(n 4)"
key ctrl+z; wait_for 0.6 "undo"; vx_settle
vx_cmd "Live Effects: Copy"; vx_cmd "Live Effects: Remove All"; vx_settle; is "$(names)" "" "none"
vx_cmd "Group from Selection"; vx_settle; vx_cmd "Live Effects: Paste"; vx_settle; is "$(names)" "1INVERT 1STROKE" "on the group"
snap_region $(vx_xy 22 12) 30 30 "group"; assert_regions_same "$FX" "$SNAP_RESULT" "a group shows them as the layer did"; screenshot "fx-group"
vx_cmd "Merge Group"; vx_settle; is "$(names)" "1INVERT 1STROKE" "merged: they stay changeable"; snap_region $(vx_xy 22 12) 30 30 "merged"; assert_regions_same "$FX" "$SNAP_RESULT" "merged: the same picture"
vx_cmd "Live Effects: Apply and Keep the Layer"; vx_settle; is "$(names)" "" "TO NEW LAYER"; snap_region $(vx_xy 22 12) 30 30 "keep"; assert_regions_same "$FX" "$SNAP_RESULT" "a new layer: the same picture"; screenshot "fx-keep"
assert_no_crash
vx_done
