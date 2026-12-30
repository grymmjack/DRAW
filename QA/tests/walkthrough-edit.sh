#!/bin/bash
# =============================================================================
# walkthrough-edit.sh - QA test: speech bubbles, pauses, cuts and faster parts of a walkthrough
# (TOOLS/WALK-EDIT, the time line in GUI/WALK-WINDOW)
#   1. while recording: Ctrl+Alt+B and the strip's BUBBLE button each drop one; none of it is in the pictures
#   2. in the player they are there, without words; one is picked, typed, dragged, its point moved
#   3. HOLD, STAYS, TYPES change how long the play is; the bubble's end is dragged
#   4. + BUBBLE, + PAUSE and its end; REMOVE, the Delete key, Ctrl+Z
#   5. a part marked in the TIME row: CUT, FASTER; its speed
#   6. all of it is in the file when it is opened again
#   7. SAVE VIDEO's PART = MARKED PART writes only that
# Dump <dump>.artw, ARTWX after the third |: mark markD gx gy scale*1000 ~kind t d v shown px py bx by text
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_PLACE=2 WALK_KEYS_LOOK=DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP WALK_BUBBLE_LOOK=DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH WALK_SNAP=0 WALK_VIDEO_FORMAT=3 WALK_VIDEO_SIZE=2 WALK_VIDEO_STILL=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A walkthrough gets bubbles, pauses and cuts ==="
WE_DIR="$(mktemp -d /tmp/draw-qa-walke-XXXXXX)"
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
near() { if (( $2 >= $3 - $4 && $2 <= $3 + $4 )); then pass "$1: $2"; else fail "$1: $2, not $3 (+-$4)"; fi; }
pick_folder() { aw_click OK; wait_for 0.8 "the folder dialog"; key ctrl+l; wait_for 0.4 "the path field"; type_text "$1"; key Return; wait_for 0.8 "in it"; key Return; }
DX=$CANVAS_CX; DY=$CANVAS_CY
we_x() { local w; aw_read; w="$(sed -n 's/^ARTWX //p' <<< "$AW")"; read -r _ X_T X_LEN _ <<< "${w%%|*}"
    w="$(cut -d'|' -f4- <<< "$w")"; IFS='~' read -r -a X_I <<< "$w"; read -r X_M X_MD X_GX X_GY X_GS _ <<< "${X_I[0]}"; X_N=$(( ${#X_I[@]} - 1 )); }
# we_i N -> its fields
we_i() { we_x; read -r I_K I_T I_D I_V I_S I_PX I_PY I_BX I_BY I_TXT <<< "${X_I[$1]}"; }
# we_find KIND [NTH] -> item number of the NTH of that kind
we_find() { local i n=0; we_x; for (( i = 1; i <= X_N; i++ )); do [[ "${X_I[$i]%% *}" == "$1" ]] && (( ++n == ${2:-1} )) && { echo $i; return; }; done; echo 0; }
LANE_LABEL=46; LANE_H=11
# we_lane MS -> LX, its place on the time line
we_lane() { aw_box LANES; LX=$(( BX + LANE_LABEL + $1 * (BW - LANE_LABEL - 4) / X_LEN )); LBY=$BY; }
LY() { echo $(( LBY + $1 * LANE_H + 6 )); }
we_at() { click "$LX" "$(LY "$1")"; wait_for 0.4 "$2"; we_x; }
# we_px X Y -> VX VY, the picture's X Y on the screen
we_px() { aw_box SHOWN; VX=$(( BX + (X_GX + $1 * X_GS / 1000) / SC )); VY=$(( BY + (X_GY + $2 * X_GS / 1000) / SC )); }

info "--- 1. bubbles while it records"
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.8 "it records"
key b; wait_for 0.3 "brush"; hover $(( DX - 30 )) $(( DY - 20 )); wait_real 0.6 "a while"
key ctrl+alt+b; wait_real 0.8 "a bubble"
hover 300 240; wait_for 0.3 "drawn"; hover 306 242; dk_settle
l="$(grep -m1 '^WALK ' "$DK_DUMP" | tr -d '\r')"; F_PATH="${l#*|}"; read -r -a wl <<< "${l%%|*}"
is "one so far" "${wl[17]}" 1
(( wl[16] > wl[15] )) && pass "BUBBLE is on the strip: ${wl[15]} - ${wl[16]}" || fail "no BUBBLE on the strip: $l"
snap_region 0 0 "$VP_W" "$VP_H" "edit-recording"
hover $(( DX + 30 )) $(( DY + 20 )); wait_real 0.4 "pointer"
click $(( (wl[15] + wl[16]) / 2 )) "${wl[11]}"; wait_real 0.8 "the button"
drag $(( DX - 40 )) $(( DY - 10 )) $(( DX + 40 )) "$DY"; wait_real 0.8 "a stroke"
click "$DX" "$DY"; wait_real 0.6 "a dab"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click PLAY; key Home; wait_for 0.3 "start"

info "--- 2. they are in the player"
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$F_PATH" > "$WE_DIR/look.txt"; read -r sw sh <<< "$(sed -n 's/^SIZE //p' "$WE_DIR/look.txt")"; SC=$(( sw / VP_W ))
we_x; is "two bubbles" "$X_N" 2; len0=$X_LEN; we_i 1; is "a bubble without words" "$I_K [$I_TXT]" "1 []"
near "the first points where the pointer was" "$I_PX" $(( (DX - 30) * SC )) $(( 3 * SC )); near "... down" "$I_PY" $(( (DY - 20) * SC )) $(( 3 * SC ))
we_i 2; near "the button's points at where the pointer was before" "$I_PX" $(( (DX + 30) * SC )) $(( 40 * SC ))
we_i 1; we_lane "$I_V"; LX=$(( LX + 4 )); we_at 3 "picked"; is "a click picks it" "$(aw_v SEL)" 1
snap_region 0 0 "$VP_W" "$VP_H" "edit-picked"
aw_click TXT; type_text "Hold B and draw a line from here."; wait_for 0.5 "typed"; we_i 1; is "its words" "$I_TXT" "Hold B and draw a line from here."
near "the picture waits while it types (33 letters)" $(( X_LEN - len0 )) 1360 250
aw_shot "bubble-typed"; a="$SNAP_RESULT"; snap_region 0 0 "$VP_W" "$VP_H" "edit-typed"
bx0=$I_BX; by0=$I_BY; we_px $(( I_BX + 20 )) $(( I_BY + 16 )); drag "$VX" "$VY" $(( VX + 60 )) $(( VY + 30 )); wait_for 0.4 "dragged"; we_i 1
(( I_BX > bx0 + 30 && I_BY > by0 + 10 )) && pass "dragged on the picture: $bx0 $by0 -> $I_BX $I_BY" || fail "not dragged: $bx0 $by0 -> $I_BX $I_BY"
aw_shot "bubble-dragged"; assert_regions_differ "$a" "$SNAP_RESULT" "it shows there"
px0=$I_PX; bx1=$I_BX; we_px "$I_PX" "$I_PY"; drag "$VX" "$VY" $(( VX - 40 )) $(( VY + 10 )); wait_for 0.4 "dragged"; we_i 1
(( I_PX < px0 - 20 && I_BX == bx1 )) && pass "its point: $px0 -> $I_PX" || fail "its point: $px0 -> $I_PX, box $bx1 -> $I_BX"

# the keys' boxes: <w x y> of them, in px of the picture
we_keys() { local w; aw_read; w="$(sed -n 's/^ARTWX //p' <<< "$AW")"; read -r _ _ _ K_W K_X K_Y _ <<< "${w%%|*}"; }
we_keys; k0="$K_X $K_Y"; kx=$K_X; ky=$K_Y; (( K_W > 0 )) && pass "the mouse's box shows: $K_W wide, at $k0" || fail "no box of the mouse"
we_px $(( I_BX + 20 )) $(( I_BY + 16 )); fx=$VX; fy=$VY; we_px $(( kx + 30 )) $(( ky + 10 )); drag "$fx" "$fy" "$VX" "$VY"; wait_for 0.4 "a bubble where the keys are"
we_i 1; near "the bubble is there" "$I_BX" $(( kx + 10 )) $(( 12 * SC )); we_keys
(( K_X > I_BX + 60 || K_Y < I_BY - 20 )) && pass "the keys step aside: $k0 -> $K_X $K_Y" || fail "the keys are on the bubble's words: $K_X $K_Y, bubble $I_BX $I_BY"
aw_shot "keys-aside"; key ctrl+z; wait_for 0.4 "back"; we_i 1; we_keys; is "the bubble gone from there, they are in their corner" "$K_X $K_Y" "$k0"

info "--- 3. how long"
l1=$X_LEN; aw_click HOLDS_0; we_x; is "HOLD NO: as long as it was recorded" "$X_LEN" "$len0"
aw_click HOLDS_2; we_i 1; is "ALWAYS: longer by all of it" $(( X_LEN - len0 )) "$I_S"
aw_click TYPES_3; aw_click HOLDS_1; we_x; near "AT ONCE types in no time" $(( X_LEN - len0 )) 20 40
aw_click HOLDS_2; we_i 1; d0=$I_D; we_lane $(( I_V + I_S )); drag $(( LX - 1 )) "$(LY 3)" $(( LX + 40 )) "$(LY 3)"; wait_for 0.4 "longer"; we_i 1
(( I_D > d0 + 300 )) && pass "its end dragged: $d0 -> $I_D ms" || fail "its end: $d0 -> $I_D"
aw_click HOLDS_1

info "--- 4. more of them, and fewer"
key End; wait_for 0.3 "end"; key Left Left Left; wait_for 0.3 "back a bit"; aw_click ADDB; we_x; is "+ BUBBLE" "$X_N" 3
type_text "Done"; wait_for 0.4 "typed"; we_i "$(we_find 1 3)"; is "it is typed into at once" "$I_TXT" "Done"
aw_click REMOVE; we_x; is "REMOVE" "$X_N" 2; key ctrl+z; wait_for 0.3 "back"; we_i 3; is "Ctrl+Z" "$X_N $I_TXT" "3 Done"
key Home; wait_for 0.3 "start"; key Right Right; wait_for 0.3 "on"; l0=$X_LEN; aw_click ADDP; we_x; is "+ PAUSE: 2 s longer" $(( X_LEN - l0 )) 2000
snap_region 0 0 "$VP_W" "$VP_H" "edit-pause"
n="$(we_find 2)"; we_i "$n"; we_lane $(( I_V + I_S )); drag $(( LX - 1 )) "$(LY 4)" $(( LX + 30 )) "$(LY 4)"; wait_for 0.4 "longer"; we_i "$n"
(( I_D > 2200 )) && pass "the pause's end dragged: $I_D ms" || fail "the pause: $I_D ms"
t0=$I_T; we_lane $(( I_V + I_S / 2 )); drag "$LX" "$(LY 4)" $(( LX + 50 )) "$(LY 4)"; wait_for 0.4 "moved"; we_i "$n"
(( I_T > t0 )) && pass "the pause moved: $t0 -> $I_T" || fail "the pause did not move: $I_T"
key Delete; wait_for 0.4 "deleted"; we_x; is "the Delete key" "$X_N" 3

info "--- 5. a marked part"
l0=$X_LEN; we_lane 300; x1=$LX; we_lane 1100; drag "$x1" "$(LY 0)" "$LX" "$(LY 0)"; wait_for 0.4 "marked"; we_x
near "marked" "$X_MD" 800 120; md=$X_MD; is "CUT and FASTER can be pressed" "$(aw_v MARKED)" 1
aw_click ADDC; we_x; near "CUT: shorter by it" $(( l0 - X_LEN )) "$md" 20; is "the mark is used up" "$X_MD" 0
snap_region 0 0 "$VP_W" "$VP_H" "edit-cut"
key ctrl+z; wait_for 0.3 "back"; we_x; is "Ctrl+Z: it is all there, and marked" "$X_LEN $X_MD" "$l0 $md"
aw_click ADDF; we_x; near "FASTER: 4 X" $(( l0 - X_LEN )) $(( md * 3 / 4 )) 30
aw_click SPEED_8; we_x; near "8 X" $(( l0 - X_LEN )) $(( md * 7 / 8 )) 30

info "--- 6. it is in the file"
we_lane 1500; x1=$LX; we_lane 2300; drag "$x1" "$(LY 0)" "$LX" "$(LY 0)"; wait_for 0.4 "marked"; we_x; was="$X_LEN ${X_I[*]:1}"; m="$X_M $X_MD"
aw_click OK; wait_for 0.6 "closed"
aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; aw_open_file "$(aw_one "$F_PATH")"; aw_wait WALKTHROUGH; aw_click PLAY; we_x
is "opened again" "$X_LEN ${X_I[*]:1}" "$was"; is "the marked part too" "$X_M $X_MD" "$m"
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$F_PATH" > "$WE_DIR/look2.txt"; is "its pictures are as they were" "$(grep -E '^(LEN|FRAMES|SIZE)' "$WE_DIR/look2.txt" | tr '\n' ' ')" "$(grep -E '^(LEN|FRAMES|SIZE)' "$WE_DIR/look.txt" | tr '\n' ' ')"

info "--- 7. a video of the marked part"
aw_click VIDEO; aw_wait SAVE_VIDEO; aw_click PART_1; snap_region 0 0 "$VP_W" "$VP_H" "edit-video"
is "PNG FRAMES, the marked part" "$(aw_v FORMAT) $(aw_v PART)" "3 1"
mkdir "$WE_DIR/p"; pick_folder "$WE_DIR/p"
for i in $(seq 1 100); do aw_read; [[ "$(aw_v WORKING)" == 2 ]] && break; sleep 0.2; done; is "it gets done" "$(aw_v WORKING)" 2
n="$(/usr/bin/find "$WE_DIR/p" -name '*.png' | wc -l)"; info "$(aw_s 1) / $(aw_s 2)"
(( n >= X_MD * 30 / 1000 - 2 && n < X_LEN * 30 / 1000 )) && pass "$n pictures: only that part ($X_MD ms of the recording, all of it $X_LEN)" || fail "$n pictures for $X_MD ms of $X_LEN"
aw_click CANCEL; aw_wait WALKTHROUGH; aw_click OK
assert_no_crash
