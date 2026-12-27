#!/bin/bash
# =============================================================================
# retouch-clone-source.sh - QA test: CLONE's source (TOOLS/RETOUCH, rtc_clone_*) and Ctrl+wheel
#   1. SOURCE: SET and a click; FLIP H, FLIP V, 90 CW, 90 CCW, RESTORE on the copy
#   2. SCALE 200%; COPIES: ABSOLUTE starts from the point again, STAMP moves one copy
#   3. MAKE BRUSH: the turned source is the custom brush, the Brush tool in hand
#   4. Ctrl+wheel: RADIUS (Alt: FEATHER), not the paint brush; the brush with the Rectangle; nothing with the Marquee
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_TOOL=CLONE RETOUCH_SHAPE=ROUND RETOUCH_RADIUS=8 RETOUCH_FEATHER=0 RETOUCH_STRENGTHS=100,100,50,50,100,100,100,100 RETOUCH_PALETTE_ONLY=FALSE RETOUCH_PREVIEW=TRUE CLONE_MOVES_ALONG=TRUE CLONE_STAMP=FALSE CLONE_SMOOTH=FALSE RETOUCH_ALL_LAYERS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== CLONE: the source ==="
R() { grep -m1 '^RTCH ' "$VX_DUMP" | cut -d' ' -f"$1"; } # 3 radius 4 feather 8-10 source 21 turned 22 scale 23 relative / absolute / stamp 24 SET waits
sbc() { read -r _ _ CX CY CW CT _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$CX" ]] && click $(( CX + CW / 2 )) $(( CY + 7 )) || fail "no control $1 on the bar"; CX=""; wait_for 0.4 "bar"; park_mouse; vx_settle; }
snap() { key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
at() { vn_at $1 $2; mouse_down $AX $AY; sleep 0.15; mouse_up; wait_for 0.4 "dab"; vx_settle; }
# where the arm of the L is round X, Y (4 px off): up down left right, R = red
arms() { local v; v="$(vx_px "$VX/$1.png" $2,$(( $3 - 4 )) $2,$(( $3 + 4 )) $(( $2 - 4 )),$3 $(( $2 + 4 )),$3)"; echo "$v" | sed 's/F02020FF/R/g; s/4080C0FF/./g'; }
try() { at 100 60; snap t; w "$(arms t 100 60)" "$1" "$2"; undo; }

DOC="$VX/doc.draw"
# an L: up and to the right of 30, 30
magick -size 160x100 xc:'#4080C0' -fill '#F02020' -draw 'rectangle 29,24 31,31' -draw 'rectangle 29,29 36,31' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; w "$(vx_rc mp)" "0" "a document"
vx_relaunch "$DOC"; vx_cmd "Retouch: Clone"; vx_settle

# 1
sbc 362; w "$(R 24)" "-1" "SOURCE: SET waits for a click"; at 30 30; w "$(R 8,9,10) $(R 24)" "-1 30 30 0" "the click says where"
try "R . . R" "a copy as it is"
sbc 363; vn_at 100 60; snap_region $(( AX - 12 )) $(( AY - 12 )) 24 24 no-ring; NR="$SNAP_RESULT"; hover $AX $AY; wait_real 0.4 "preview"; screenshot "clone-flip-h"; snap_region $(( AX - 12 )) $(( AY - 12 )) 24 24 ring
assert_regions_differ "$NR" "$SNAP_RESULT" "the brush shows on the very px of the last dab"; try "R . R ." "FLIP H"
sbc 364; try ". R R ." "FLIP V too"
sbc 369; w "$(R 21)" "1,0,0,1" "RESTORE"; w "$(R 8,9,10)" "-1 30 30" "... the point stays"
sbc 365; try ". R . R" "90 CW"
sbc 366; sbc 366; try "R . R ." "90 CCW twice"; sbc 369

# 2
read -r _ _ CX CY CW CT _ <<< "$(grep -m1 "^SELBARC 367 " "$VX_DUMP")"; [[ -n "$CX" ]] && pass "SCALE is there" || fail "no SCALE"
vx_cmd "Clone: Flip the source top - bottom (V)"; w "$(R 21)" "1,0,0,-1" "the command flips it"; vx_cmd "Clone: Restore the source"; w "$(R 21) $(R 22)" "1,0,0,1 100" "... and restores"
sbc 329; w "$(R 23)" "1" "ABSOLUTE" 
at 100 60; at 60 75; snap t; w "$(arms t 100 60) $(arms t 60 75)" "R . . R R . . R" "ABSOLUTE: each press from the point again"; undo; undo
sbc 371; w "$(R 23)" "2" "STAMP"
vn_at 100 60; hover $AX $AY; mouse_down $AX $AY; sleep 0.15; vn_at 110 66; hover $AX $AY; sleep 0.1; vn_at 120 70; hover $AX $AY; sleep 0.2; mouse_up; wait_for 0.5 "stamped"; vx_settle
snap t; w "$(arms t 100 60) $(arms t 120 70)" ". . . . R . . R" "STAMP: one copy, where it was let go"; undo; snap t; w "$(arms t 120 70)" ". . . ." "one undo step"

# 3
sbc 363; sbc 370; w "$(R 2)" "" "MAKE BRUSH: the Brush tool is in hand"
at 100 60; snap t; w "$(arms t 100 60)" "R . R ." "... and paints the flipped source"; undo; vx_cmd "clear custom brush"

# 4
vx_cmd "Retouch: Clone"; vx_settle
size() { grep -m1 '^KMAP ' "$VX_DUMP" | cut -d' ' -f5; }
B0=$(size); [[ -n "$B0" ]] && pass "the paint brush: $B0" || fail "no KMAP line"
vn_at 100 60; ctrl_scroll_up $AX $AY; wait_for 0.4 "wheel"; w "$(R 3) $(size)" "9 $B0" "Ctrl+wheel: RADIUS, the brush stays"
ctrl_scroll_down $AX $AY; wait_for 0.4 "wheel"; w "$(R 3)" "8" "and back"
with_mods alt scroll_up $AX $AY; wait_for 0.4 "wheel"; w "$(R 4) $(R 3)" "5 8" "Alt+wheel: FEATHER"
# 5 the custom brush's keys (Rick 2026-12-27: "like it does for brush mode")
ky() { key "$1"; wait_for 0.4 "$1"; vx_settle; w "$(R 21) $(R 22)" "$2 $3" "$4"; }
snap k0; vx_cmd "Clone: Restore the source"; w "$(R 21) $(R 22)" "1,0,0,1 100" "the source as it is"
ky Home "-1,0,0,1" 100 "Home: flipped left - right"; ky Home "1,0,0,1" 100 "... and back"
ky End "1,0,0,-1" 100 "End: flipped top - bottom"; ky End "1,0,0,1" 100 "... and back"
key greater; wait_for 0.4 ">"; vx_settle; T1="$(R 21)"; [[ "$T1" != "1,0,0,1" ]] && pass "> turns it: $T1" || fail "> did nothing"
ky less "1,0,0,1" 100 "< turns it back"
ky Prior "1,0,0,1" 200 "PgUp: twice the size"; ky Prior "1,0,0,1" 400 "... again"; ky Prior "1,0,0,1" 400 "... no more than 400"
ky slash "1,0,0,1" 100 "/ : 100 %"; ky Next "1,0,0,1" 50 "PgDn: half"; ky slash "1,0,0,1" 100 "/ again"
snap k1; w "$(magick compare -metric AE "$VX/k0.png" "$VX/k1.png" null: 2>&1 | cut -d' ' -f1)" "0" "the picture itself stayed as it was"
k m; vn_at 100 60; ctrl_scroll_up $AX $AY; wait_for 0.4 "wheel"; w "$(size)" "$B0" "Marquee: the brush stays"
k r; vn_at 100 60; ctrl_scroll_up $AX $AY; wait_for 0.4 "wheel"; [[ "$(size)" != "$B0" ]] && pass "Rectangle: the brush grows ($(size))" || fail "Rectangle: still $(size)"
vx_done
