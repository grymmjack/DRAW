#!/bin/bash
# =============================================================================
# walkthrough-zoom.sh - QA test: a walkthrough moves in on what is drawn (TOOLS/WALK-ZOOM, GUI/WALK-WINDOW)
#   1. a stroke in a new recording gets a zoom by itself, two clicks and a drag on a panel do not
#   2. the ZOOM tab: NEAR changes it, TAKE THEM AWAY / MAKE THEM HERE, Ctrl+Z
#   3. a block picked in the ZOOM row: ALL OF IT with its frame, the frame dragged, its corner, its end; it is its own then
#   4. + ZOOM makes one, inside another it goes on from there (a pan); REMOVE
#   ... and the pointer is DRAW's own: the brush's, then the fill tool's bucket
#   5. the video shows it (and BEEP): a PNG frame in the zoom is not the one without
#   6. all of it is kept in the file; BY ITSELF OFF: the next recording has none
# Dump: ARTWX ... |mark length gx gy scale z0 zms snap  view x y k*100  pointer~kind t d v shown px py bx by zoom own
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_SHOW=1 WALK_PLACE=2 WALK_SNAP=0 WALK_ZOOM=ON|2.5|0.8|1.0|4|NEEDED WALK_VIDEO_FORMAT=3 WALK_VIDEO_SIZE=0 WALK_VIDEO_STILL=0 WALK_VIDEO_BEEP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== Zooms in a walkthrough ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
near() { if (( $2 >= $3 - $4 && $2 <= $3 + $4 )); then pass "$1: $2"; else fail "$1: $2, not $3 (+-$4)"; fi; }
DX=$CANVAS_CX; DY=$CANVAS_CY
WD="$XDG_DATA_HOME/DRAW/WALKTHROUGHS"
# zx -> X_T X_LEN GX GY GS, VX VY VK (what is seen); Z_N zooms, ZI[] their items
zx() { local w i; for i in $(seq 1 20); do aw_read; w="$(sed -n 's/^ARTWX //p' <<< "$AW")"; [[ "$w" == *'|'*'|'*'|'* ]] && break; sleep 0.1; done
    read -r _ X_T X_LEN _ <<< "${w%%|*}"; w="$(cut -d'|' -f4- <<< "$w")"; w="$(sed 's/^\([^~]*\)/\1/' <<< "$w")"
    IFS='~' read -r -a X_I <<< "$w"; read -r _ _ GX GY GS _ _ _ VX VY VK CUR _ <<< "${X_I[0]}"; ZI=(); for i in "${X_I[@]:1}"; do [[ "$i" == "5 "* ]] && ZI+=("$i"); done; Z_N=${#ZI[@]}; }
zi() { zx; read -r _ I_T I_D I_V I_S I_X I_Y _ _ I_Z I_OWN _ <<< "${ZI[$1]}"; }
tl_at() { aw_box LANES; LX=$(( BX + 46 + $1 * (BW - 50) / X_LEN )); LYZ=$(( BY + 6 * 11 + 6 )); LYT=$(( BY + 17 )); }
go() { zx; tl_at "$1"; click "$LX" "$LYT"; wait_for 0.3 "at $1"; zx; }
pick() { zi "$1"; tl_at $(( I_V + I_S / 2 )); click "$LX" "$LYZ"; wait_for 0.4 "picked"; zi "$1"; }
# on_pic X Y (px of what is seen) -> PX PY
on_pic() { aw_box SHOWN; PX=$(( BX + (GX + $1 * GS / 1000) / SC )); PY=$(( BY + (GY + $2 * GS / 1000) / SC )); }
SC=1
rec_start() { key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"; }
rec_stop() { key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click PLAY; key Home; wait_for 0.3 "start"; }

key b; rec_start
wait_real 1 "a while"; click $(( DX - 60 )) "$DY"; wait_real 0.6 "a while"; click $(( DX - 60 )) "$DY"; wait_real 5 "a while"
drag $(( DX - 20 )) $(( DY - 10 )) $(( DX + 20 )) $(( DY + 14 )); wait_real 3 "a while"
key f; hover $(( DX + 50 )) $(( DY - 20 )); wait_real 2 "the fill tool's bucket"
rec_stop

info "--- 1. by itself"
zi 0; is "one zoom" "$Z_N" 1; is "2.5 times, made by itself" "$I_Z $I_OWN" "250 0"
W=$(aw_s 0 >/dev/null; sed -n 's/^ARTWV SUM2=\([0-9]*\) X \([0-9]*\).*/\1 \2/p' <<< "$AW"); read -r PW PH <<< "$W"; SC=$(( PW / VP_W )); DX=$(( DX * SC )); DY=$(( DY * SC )); info "the picture: $PW x $PH, scale $SC; $I_T ms, $I_D long, round $I_X $I_Y"
near "round the stroke" "$I_X" "$DX" $(( 6 * SC )); near "... down" "$I_Y" $(( DY + 2 * SC )) $(( 6 * SC ))
is "at the start all is seen" "$VX $VY $VK" "0 0 100"
go $(( I_V + I_S / 2 )); is "in the middle of it: near" "$VK" 250; near "round the stroke" $(( VX + PW / 5 )) "$DX" $(( 6 * SC )); is "DRAW's own pointer: the brush's" "$CUR" 5
aw_shot "zoom-near"; NEARP="$SNAP_RESULT"; screenshot "zoom-video"
go $(( I_V + 300 )); (( VK > 100 && VK < 250 )) && pass "on its way in: $VK" || fail "on its way in: $VK"
go $(( X_LEN - 900 )); is "the fill tool: its bucket" "$CUR" 13; screenshot "zoom-bucket"

info "--- 2. the ZOOM tab"
aw_click TAB_2; is "one is counted" "$(aw_v ZCOUNT)" "1 ZOOM"; is "BY ITSELF" "$(aw_v ZAUTO)" ON; screenshot "zoom-tab"
aw_box ZNEAR; click $(( BX + 3 )) $(( BY + BH / 2 )); wait_for 0.4 "less near"; zi 0; (( I_Z < 200 )) && pass "NEAR: $I_Z now" || fail "NEAR changed nothing: $I_Z"
key ctrl+z; wait_for 0.4 "back"; zi 0; is "Ctrl+Z" "$I_Z $(aw_v ZNEAR)" "250 25"
aw_click ZMAKE; zx; is "TAKE THEM AWAY" "$Z_N" 0; aw_click ZMAKE; zx; is "MAKE THEM HERE" "$Z_N" 1

info "--- 3. picked and dragged"
go $(( I_V + I_S / 2 )); pick 0; is "the ZOOM row picks it" "$(aw_v SEL) $(aw_v TAB) $(aw_v ZVIEW)" "5 2 1"; is "ALL OF IT is seen" "$VK" 100; is "still made by itself" "$I_OWN" 0
aw_shot "zoom-whole"; assert_regions_differ "$NEARP" "$SNAP_RESULT" "the whole picture, a frame round what the video shows"; screenshot "zoom-frame"
x0=$I_X; y0=$I_Y; on_pic "$I_X" "$I_Y"; a=$PX; b=$PY; on_pic $(( I_X + 80 * SC )) "$I_Y"; drag "$a" "$b" "$PX" "$b"; wait_for 0.4 "dragged"; zi 0
near "the frame dragged: to the right" $(( I_X - x0 )) $(( 80 * SC )) $(( 6 * SC )); near "not down" $(( I_Y - y0 )) 0 $(( 4 * SC )); is "it is its own now" "$I_OWN $Z_N" "-1 1"
r=$(( I_X + PW * 50 / I_Z )); d=$(( I_Y + PH * 50 / I_Z )); on_pic $(( r - 2 )) $(( d - 2 )); a=$PX; b=$PY; on_pic $(( r - 2 - 60 * SC )) $(( d - 2 - 60 * SC * PH / PW )); drag "$a" "$b" "$PX" "$PY"; wait_for 0.4 "dragged"; zi 0
near "its corner: nearer" "$I_Z" $(( PW * 100 / (PW * 100 / 250 - 60 * SC) )) 14
t=$I_T; l=$I_D; tl_at $(( I_V + I_S )); a=$LX; tl_at $(( I_V + I_S + 1000 )); drag $(( a - 1 )) "$LYZ" "$LX" "$LYZ"; wait_for 0.4 "dragged"; zi 0
(( I_T == t && I_D > l + 300 )) && pass "its end: $l -> $I_D ms" || fail "its end: $t $l -> $I_T $I_D"
key ctrl+z; wait_for 0.4 "back"; zi 0; is "Ctrl+Z" "$I_D" "$l"

info "--- 4. a new one, a pan"
go $(( I_V + I_S / 2 )); aw_click ADDZ; zx; is "+ ZOOM in the middle of it: two" "$Z_N" 2
zi 0; e=$(( I_T + I_D )); zi 1; is "they touch: a pan" "$I_T" "$e"; key Delete; wait_for 0.4 "removed"; zx; is "Delete" "$Z_N" 1
go 700; aw_click ADDZ; zx; is "+ ZOOM where there is none" "$Z_N" 2; screenshot "zoom-two"; aw_click REMOVE; zx; is "REMOVE" "$Z_N" 1

info "--- 5. the video"
zi 0; aw_click TAB_0; OUT="$(mktemp -d /tmp/draw-qa-walkz-XXXXXX)"
aw_click VIDEO; aw_wait SAVE_VIDEO; is "BEEP is off in tests" "$(aw_v BEEP)" 0; aw_click BEEP; aw_click OK; wait_for 0.8 "which folder"; key ctrl+l; wait_for 0.4 "the path field"; type_text "$OUT"; key Return; wait_for 0.8 "there"; key Return; for i in $(seq 1 120); do aw_read; [[ "$(aw_v WORKING)" == 2 ]] && break; sleep 0.5; done
is "it is done" "$(aw_v WORKING)" 2; is "with a beep" "$(sed -n 's/^ARTWX .* //p' <<< "$AW")" 1; screenshot "zoom-saved"
zf() { find "$OUT" -name '*.png' | sort | sed -n "$1p"; }
n=$(find "$OUT" -name '*.png' | wc -l); m=$(( (I_V + I_S / 2) * 30 / 1000 + 1 )); info "$n frames, $m is near"
c=$(magick compare -metric AE "$(zf 5)" "$(zf "$m")" null: 2>&1 | cut -d' ' -f1); awk "BEGIN{exit !(${c:-0} > 20000)}" && pass "near: $c px are not as at the start" || fail "the frame in the zoom is the whole window ($c px)"
aw_click OK

info "--- 6. kept; not by itself"
aw_wait WALKTHROUGH; zi 0; k="$I_T $I_D $I_Z"; aw_click TAB_2; aw_click ZAUTO_OFF; is "BY ITSELF OFF" "$(aw_v ZAUTO)" OFF; zx; is "this one keeps them" "$Z_N" 1; aw_click OK; wait_for 0.5 "closed"
aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; hover 300 240; aw_open_file "$(aw_one "$(/bin/ls "$WD"/WALK-*.walk | tail -1)")"; aw_wait WALKTHROUGH; aw_click PLAY; zi 0
is "opened again" "$I_T $I_D $I_Z" "$k"; aw_click OK; wait_for 0.5 "closed"
DX=$CANVAS_CX; DY=$CANVAS_CY; rec_start; wait_real 1 "a while"; drag $(( DX - 20 )) $(( DY + 30 )) $(( DX + 20 )) $(( DY + 40 )); wait_real 2.5 "a while"; rec_stop
zx; is "a new recording: none" "$Z_N" 0; aw_click TAB_2; aw_click ZMAKE; zx; is "MAKE THEM HERE" "$Z_N" 1
aw_click OK
assert_no_crash
