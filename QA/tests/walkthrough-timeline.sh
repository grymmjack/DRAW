#!/bin/bash
# =============================================================================
# walkthrough-timeline.sh - QA test: the walkthrough player's time line (GUI/WALK-WINDOW)
#   1. ZOOM: + - ALL, the wheel where the mouse is, Shift + wheel moves along, 0 = all of it
#   2. the arrows nudge the picked one: 1 frame, Shift 10, Ctrl+Shift a second's; Ctrl+Z takes a run of them back
#   3. SNAP: ALL ROWS sticks to a pause, SAME ROW does not but sticks to a bubble, OFF to nothing
#   4. with nothing picked Shift + arrow moves the play; SNAP is remembered
# Dump <dump>.artw: ARTWX ... |keys|command|mark length gx gy scale  zoom from  zoom length  snap~kind t d v shown ...
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_PLACE=2 WALK_KEYS_LOOK=DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP WALK_BUBBLE_LOOK=DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH WALK_SNAP=2 WALK_VIDEO_FORMAT=3 WALK_VIDEO_SIZE=2 WALK_VIDEO_STILL=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== The time line of a walkthrough ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
near() { if (( $2 >= $3 - $4 && $2 <= $3 + $4 )); then pass "$1: $2"; else fail "$1: $2, not $3 (+-$4)"; fi; }
DX=$CANVAS_CX; DY=$CANVAS_CY
tl_x() { local w i; for i in $(seq 1 20); do aw_read; w="$(sed -n 's/^ARTWX //p' <<< "$AW")"; [[ "$w" == *'|'*'|'*'|'* ]] && break; sleep 0.1; done # (none while it plays)
    read -r _ X_T X_LEN _ <<< "${w%%|*}"
    w="$(cut -d'|' -f4- <<< "$w")"; IFS='~' read -r -a X_I <<< "$w"; read -r _ _ _ _ _ Z0 ZMS SNAPV _ <<< "${X_I[0]}"; X_N=$(( ${#X_I[@]} - 1 )); }
tl_i() { tl_x; read -r I_K I_T I_D I_V I_S _ <<< "${X_I[$1]}"; }
# tl_at MS -> LX, its place in the part shown; LY ROW
tl_at() { local z=$ZMS; (( z )) || z=$X_LEN; aw_box LANES; LX=$(( BX + 46 + ($1 - Z0) * (BW - 50) / z )); LBY=$BY; MSPX=$(( z / (BW - 50) + 1 )); }
LY() { echo $(( LBY + $1 * 11 + 6 )); }
tl_drag() { drag "$1" "$2" "$3" "$2"; wait_for 0.4 "dragged"; }

key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"
hover $(( DX - 30 )) "$DY"; wait_real 4 "a while"; key b; wait_real 1 "a while"; hover "$DX" "$DY"; wait_real 1 "a while"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click PLAY; key Home; wait_for 0.3 "start"

info "--- 1. zoom"
tl_x; is "all of it at first" "$Z0 $ZMS" "0 0"; (( X_LEN > 4500 )) && pass "$X_LEN ms" || fail "only $X_LEN ms"
snap_region 0 0 "$VP_W" "$VP_H" "timeline-all"
aw_click ZOOMIN; tl_x; near "+: half of it" "$ZMS" $(( X_LEN / 2 )) 5; aw_click ZOOMOUT; tl_x; is "-: all of it again" "$ZMS" 0
tl_at 3000; scroll_up "$LX" "$(LY 1)"; wait_for 0.3 "zoomed"; scroll_up "$LX" "$(LY 1)"; wait_for 0.3 "zoomed"; tl_x
near "the wheel twice: 1.5 x 1.5" "$ZMS" $(( X_LEN * 4 / 9 )) 10; near "... and 3 s stays under the mouse" $(( Z0 + (LX - BX - 46) * ZMS / (BW - 50) )) 3000 $(( MSPX * 2 ))
snap_region 0 0 "$VP_W" "$VP_H" "timeline-near"
z=$Z0; with_mods shift scroll_up "$LX" "$(LY 1)"; wait_for 0.3 "moved"; tl_x; near "Shift + wheel: a tenth along" $(( z - Z0 )) $(( ZMS / 10 )) 5
key 0; wait_for 0.3 "all"; tl_x; is "0: all of it" "$Z0 $ZMS" "0 0"

info "--- 2. the arrows"
tl_at 1000; click "$LX" "$(LY 1)"; wait_for 0.3 "there"; aw_click ADDP; tl_i 1; is "a pause" "$I_K" 2
key Right; wait_for 0.3 "nudged"; tl_i 1; t0=$I_T; near "it stands on a frame" $(( (t0 * 30 + 500) % 1000 )) 500 20
key Right; wait_for 0.3 "nudged"; tl_i 1; near "Right: a frame" $(( I_T - t0 )) 33 1
with_mods shift key Right; wait_for 0.3 "nudged"; tl_i 1; near "Shift+Right: 10 more" $(( I_T - t0 )) 367 1
with_mods ctrl+shift key Right; wait_for 0.3 "nudged"; tl_i 1; near "Ctrl+Shift+Right: a second more" $(( I_T - t0 )) 1367 1
with_mods ctrl+shift key Left; wait_for 0.3 "nudged"; with_mods shift key Left; wait_for 0.3 "nudged"; key Left; wait_for 0.3 "nudged"; tl_i 1; is "and back" "$I_T" "$t0"
is "the play goes with it" "$X_T" "$I_V"

info "--- 3. snap"
key 0; wait_for 0.3 "all"; tl_i 1; pv=$I_V; pt=$I_T
tl_at $(( pv + 3400 )); click "$LX" "$(LY 1)"; wait_for 0.3 "there"; aw_click ADDB; tl_i 2; is "a bubble" "$I_K" 1
grab() { tl_i 2; tl_at $(( I_V + MSPX * 12 )); }
MSPX=10; tl_at 0; grab; tl_at "$pv"; pxp=$LX; grab; tl_drag "$LX" "$(LY 3)" $(( pxp + 12 - 4 )); tl_i 2
snap_region 0 0 "$VP_W" "$VP_H" "timeline-snapped"
is "ALL ROWS: it sticks to the pause" "$I_T" "$pt"
# (left of the pause: inside one the recording stands still)
aw_click SNAP_1; grab; tl_drag "$LX" "$(LY 3)" $(( LX - 5 )); tl_i 2
(( I_T != pt )) && pass "SAME ROW: not to a pause ($I_T, the pause $pt)" || fail "SAME ROW: it stuck to the pause"
aw_click SNAP_0; grab; tl_drag "$LX" "$(LY 3)" $(( LX + 2 )); tl_i 2; info "OFF: $I_T"
(( I_T != pt )) && pass "OFF: free" || fail "OFF: it stuck"

info "--- 4. nothing picked; remembered"
tl_at 600; click "$LX" "$(LY 1)"; wait_for 0.3 "there"; tl_x; t=$X_T; with_mods shift key Right; wait_for 0.3 "on"; tl_x; near "Shift+Right: the play 10 frames on" $(( X_T - t )) 333 34
aw_click OK; wait_for 0.6 "closed"
aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; hover 300 240; aw_open_file "$(aw_one "$(/bin/ls "$XDG_DATA_HOME"/DRAW/WALKTHROUGHS/WALK-*.walk | tail -1)")"; aw_wait WALKTHROUGH
is "SNAP is remembered" "$(aw_v SNAP)" 0; aw_click PLAY; tl_x; is "both are kept" "$X_N" 2
aw_click OK
assert_no_crash
