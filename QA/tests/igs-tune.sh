#!/bin/bash
# =============================================================================
# igs-tune.sh - QA test: a tune on an IGS layer, the IGS X-SHEET's piano roll (GUI/IGS-SHEET, native/igs_tune.h)
#   1. a click in IGS MUSIC, notes put in the roll: n commands in the file, the picture between them
#   2. a drag makes a long note; voice 2 with another instrument; a note moved, made longer, gone with a click
#   3. undo; the speed; PLAY STRING both ways; CLEAR
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 IGS_SHEET=TRUE
# QA-LAUNCH: self
# =============================================================================
T=igs-tune
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== a tune on an IGS layer ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:t>3:\r\n'
O="$(src)"; is "$(xs 2)" 1 "the panel shows"

info "--- 1. notes ---"
xc $(xat 1 2); is "$(xs 8)" 2 "a new tune is picked"; is "$(src)" "$O" "not in the file without a note"; [[ "$(xs 15)" -gt 0 ]] && pass "the piano roll is there" || fail "no piano roll"
xc $(xroll 10 60); is "$(xnotes)" "0 50 0 60 0 15" "middle C, an eighth"; is "$(src)" "*Z>20,20,79,59:*n>0,0,15,60,50,1:*" "in the file"; is "$(xclips)" "T@1.0 *" "its clip"
xc $(xroll 60 64); is "$(xnotes)" "0 50 0 60 0 15|50 50 0 64 0 15" "E after it"; screenshot "igs-tune-two"

info "--- 2. longer, another voice ---"
xd $(xroll 110 67) $(xroll 195 67); is "$(xnotes)" "*|100 100 0 67 0 15" "dragged: a quarter"
xb VOICE2; xb INST4; xb STEP4; xc $(xroll 10 72); is "$(xnotes)" "*0 100 1 72 4 15*" "voice 2 at the same time"; is "$(src)" "*n>4,1,15,72,*" "its instrument"; screenshot "igs-tune-voices"
xb STEP8; xd $(xroll 10 72) $(xroll 60 74); is "$(xnotes)" "*50 100 1 74 4 15*" "moved an eighth and a whole tone"
xc $(xroll 70 74); is "$(xs 10)" 3 "clicked: gone"; A="$(xnotes)"; t ctrl+z; is "$(xs 10)" 4 "Ctrl+Z: back"; t ctrl+y; is "$(xnotes)" "$A" "Ctrl+Y"

info "--- 3. all of it ---"
xb SLOWER; is "$(xs 11)" 110 "slower"; is "$(xnotes)" "*|109 109 0 67 0 15" "the notes too"; xb FASTER
xb PSTRING; wait_for 1 "the box"; screenshot "igs-tune-play"; key ctrl+a; type_text "T120 O2 L4 C,E,G D"; wait_for 0.4 "typed"; key Return; wait_for 1 "taken"; vx_settle
is "$(xnotes)" "0 88 0 60 4 15|0 88 1 64 4 15|0 88 2 67 4 15|100 88 0 62 4 15" "a PLAY string: a chord and a note"; screenshot "igs-tune-chord"
xb HEAR; xb CLEAR; is "$(xs 10)" 0 "CLEAR"; is "$(src | grep -c 'n>')" 0 "nothing of it in the file"; is "$(xs 8)" 2 "the next note makes a new one"
assert_no_crash
vx_done
