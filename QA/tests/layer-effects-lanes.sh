#!/bin/bash
# =============================================================================
# layer-effects-lanes.sh - QA test: the live effects panel's lanes (GUI/LAYER-FX-PANEL): on / off, MIX
#   and BLEND of each effect in the list (slider, wheel, dropdown), only the picked one's settings below;
#   dragged by the grip, the right-click menu, Alt+Up / Down and Del over them; one undo each
# Dump: LFXE n kind on mix blend name; LPPB ON_n MIX_n BLEND_n LANE_n GRIPn (n = 1 the first, at the bottom)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 LAYER_PROPS_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== live effects: lanes ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "lanes-fail"; }; }
names() { sed -n 's/^LFXE [0-9]* [0-9]* \([0-9]*\) [0-9]* [0-9]* \([^ ]*\) .*/\1\2/p' "$VX_DUMP" | tr '\n' ' ' | sed 's/ $//'; }
fx() { awk -v n=$1 -v c=$2 '$1 == "LFXE" && $2 == n {print $c}' "$VX_DUMP"; } # 4 on, 5 mix, 6 blend
sel() { grep -m1 '^LFX ' "$VX_DUMP" | cut -d' ' -f7; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BH" ]] || { fail "no box for $1"; return 1; }; }
mid() { box "$1" && { MX=$((BX + BW / 2)); MY=$((BY + BH / 2)); }; }
press() { mid "$1" && click $MX $MY; wait_for 0.6 "$1"; vx_settle; }
back() { key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(names) $(fx 1 5) $(fx 2 5) $(fx 3 5)" "$ALL" "one Ctrl+Z"; }
over_key() { mid LANE_$1; hover $MX $MY; wait_for 0.2 "over lane $1"; [[ -n "${3:-}" ]] && raw_key down $3; sleep 0.1; raw_key down $2; sleep 0.12; raw_key up $2; sleep 0.1; [[ -n "${3:-}" ]] && raw_key up $3; } # LANE KEY [MODIFIER]: the key with the pointer over the lane
grip() { # FROM TO above|below [shot]: lane FROM's grip onto that half of lane TO
    mid GRIP$1 || return; local x=$MX y=$MY t b; box LANE_$2; t=$BY; box MIX_$2; b=$((BY + BH - 2)); [[ $3 == above ]] && b=$t
    mouse_down $x $y; hover $x $(( (y + b) / 2 )); sleep 0.1; hover $x $b; wait_for 0.3 "over it"; [[ -n "${4:-}" ]] && screenshot "$4"; mouse_up; wait_for 0.6 "dropped"; vx_settle
}
magick -size 64x48 xc:none -fill '#C86432' -draw 'rectangle 20,10 39,29' "$VX/in.png"
DRAW_EXTRA_ARGS="$VX/in.png --effect INVERT --effect STROKE --effect PIXELATE"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; screenshot "fx-lanes"
ALL="1INVERT 1STROKE 1PIXELATE 100 100 100"; is "$(names) $(fx 1 5) $(fx 2 5) $(fx 3 5)" "$ALL" "three effects"; is "$(sel)" 3 "the top one is picked"
box LANE_3; T=$BY; box LANE_1; (( BY > T )) && pass "the last effect is the top lane" || fail "lanes: 3 at $T, 1 at $BY"

info "--- in the lane ---"
eye() { box "ON_$1"; dk_park >&2; snap_region $((BX + 1)) $((BY + 1)) $((BW - 2)) $((BH - 2)) "eye$2" >&2; magick "$SNAP_RESULT" -colorspace Gray -format '%[fx:int(maxima*255)]' info:; } # LANE NAME: the brightest pixel in its box
E3=$(eye 3 a); E1=$(eye 1 b); (( E3 > 150 && E1 > 150 )) && pass "an eye in the box: it shows (picked $E3, not picked $E1)" || fail "no eye in the box: $E3, $E1"
press ON_3; E3=$(eye 3 c); (( E3 < 110 )) && pass "switched off: the box is empty ($E3)" || fail "off, and the box still has something ($E3)"; screenshot "fx-lanes-off"; back
press ON_1; is "$(names)" "0INVERT 1STROKE 1PIXELATE" "the switch of a lane that is not picked"; is "$(sel)" 3 "still the top one"; back
mid MIX_2; click $((BX + BW / 4)) $MY; wait_for 0.6 "mix"; vx_settle; M=$(fx 2 5); (( M > 5 && M < 50 )) && pass "MIX of lane 2: $M" || fail "MIX of lane 2: $M"; is "$(fx 1 5) $(fx 3 5)" "100 100" "the others keep theirs"; back
mid MIX_2; scroll_down $MX $MY; wait_for 0.6 "wheel"; vx_settle; M=$(fx 2 5); (( M < 100 )) && pass "the wheel over MIX: $M" || fail "the wheel over MIX: $M"; back
mid BLEND_1; scroll_down $MX $MY; wait_for 0.6 "wheel"; vx_settle; is "$(fx 1 6) $(fx 2 6)" "1 0" "the wheel over BLEND"
middle_click $MX $MY; wait_for 0.6 "middle"; vx_settle; is "$(fx 1 6)" 0 "a middle click: NORMAL"
scroll_up $MX $MY; wait_for 0.6 "wheel up"; vx_settle; is "$(fx 1 6)" 0 "the wheel up at NORMAL: it stays"
for i in $(seq 1 21); do scroll_down $MX $MY; wait_for 0.1 "wheel"; done; vx_settle; is "$(fx 1 6)" 18 "and down it stops at LUMINOSITY"
middle_click $MX $MY; wait_for 0.6 "middle"; vx_settle; is "$(names) $(fx 1 6)" "1INVERT 1STROKE 1PIXELATE 0" "NORMAL again"
box MIX_2; (( BW >= 22 )) && pass "MIX is wide enough to drag: $BW" || fail "MIX is $BW wide"; box BLEND_2; (( BW >= 58 )) && pass "BLEND holds LINEAR LIGHT: $BW" || fail "BLEND is $BW wide"
mid BLEND_2; click $MX $MY; wait_real 1.0 "the open list"; screenshot "fx-lanes-blend-list"; click $MX $MY; wait_for 0.5 "closed"; vx_settle
press LANE_1; is "$(sel)" 1 "a click on the name picks it"; grep -q '^LPPB I_' "$VX_DUMP" && fail "INVERT has settings?" || pass "INVERT: no settings below"
press LANE_2; is "$(sel)" 2 "STROKE picked"; grep -q '^LPPB I_COLOR ' "$VX_DUMP" && pass "its COLOR is below" || fail "no I_COLOR"

info "--- the order ---"
grip 3 1 below "fx-lanes-drag"; is "$(names)" "1PIXELATE 1INVERT 1STROKE" "the top one dragged to the bottom"; is "$(sel)" 1 "it is picked"; back
grip 1 2 above; is "$(names)" "1STROKE 1INVERT 1PIXELATE" "the bottom one up one place"; back
grip 2 2 below; is "$(names)" "1INVERT 1STROKE 1PIXELATE" "let go on its own place: nothing"
press LANE_1; over_key 1 Up alt; wait_for 0.6 "Alt+Up"; vx_settle; is "$(names)" "1STROKE 1INVERT 1PIXELATE" "Alt+Up"
over_key 2 Down alt; wait_for 0.6 "Alt+Down"; vx_settle; is "$(names)" "1INVERT 1STROKE 1PIXELATE" "Alt+Down"
press LANE_2; over_key 2 Delete; wait_for 0.6 "Del"; vx_settle; is "$(names)" "1INVERT 1PIXELATE" "Del over the lanes"; back
mid LANE_3; right_click $MX $MY; wait_for 0.5 "menu"; vx_settle; screenshot "fx-lanes-menu"; press COPY_3; is "$(names)" "1INVERT 1STROKE 1PIXELATE 1PIXELATE" "right-click > COPY"; back
assert_no_crash
vx_done
