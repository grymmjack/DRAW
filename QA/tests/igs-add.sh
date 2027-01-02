#!/bin/bash
# =============================================================================
# igs-add.sh - QA test: the IGS panel's ADD tab (TOOLS/IGS-DRAW): pauses, sounds, loops, copies
#   1. PAUSE: t for whole seconds, q for the rest; a SOUND; after the command shown
#   2. REPEAT: the last thing drawn as a loop, its copies on the screen; what two different steps need is written out
#   3. COPY: the selected box to where the next click is, its blit mode; KEEP and PLACE through the memory; Esc
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-add
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== adding to an IGS layer ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,39,39:\r\n'
b TAB3; screenshot "igs-add-tab"
typed() { local X Y W H; lp_see $1; click $((X + W / 3)) $((Y + H / 2)); wait_for 0.4 "$1"; key ctrl+a; type_text "$2"; wait_for 0.4 "typed"; key Tab; wait_for 0.5 "left"; vx_settle; is "$(v $1)" "$2" "$1 is $2"; }

info "--- 1. a pause, a sound ---"
b ADD_PAUSE; is "$(last)" "t>1:" "a second"; typed A_SECS 2.5; b ADD_PAUSE; is "$(last)" "t>2:q>29:" "two and a half"
b ADD_SOUND; is "$(last)" "b>0:" "a sound"; t ctrl+z; t ctrl+z; t ctrl+z; is "$(last)" "C>2,2:Z>20,20,39,39:" "all undone"

info "--- 2. again and again ---"
b ADD_LOOP; is "$(last)" "&>8,32,8,20,Z,4,+20,20,+39,39:" "five times, 8 to the right, a tenth of a second each: a loop"; screenshot "igs-add-loop"
t v; cl 70 30; is "$(e 8) $(e 10)" "40 71" "its copies are there"; t Escape; t ctrl+z
typed A_DY 3; b ADD_LOOP; is "$(src | grep -o 'Z>' | wc -l)" 5 "two steps that differ: each written out"; t ctrl+z

info "--- 3. copies ---"
b BLIT_COPY; is "$(e 12)" 0 "no selection: nothing to copy"
t m; d 20 20 39 39; b BLIT_COPY; is "$(e 12)" 1 "the next click places it"; hover $(vx_xy 100 100); wait_for 0.4 "moved"; screenshot "igs-add-stamp"; cl 100 100; is "$(last)" "G>0,3,20,20,[34]*,[34]*,100,[19][09]*:" "on the screen"; is "$(e 12)" 0 "done"
t m; d 20 20 39 39; b BLIT_KEEP; is "$(last)" "G>1,3,20,20,[34]*,[34]*:" "in the memory"
b BLIT_PLACE; is "$(e 12)" 2 "the next click places it"; t Escape; is "$(e 12)" 0 "Esc: not"; b BLIT_PLACE; cl 200 120; is "$(last)" "G>2,3,200,1[12][90]:" "out of the memory"; screenshot "igs-add-copies"
t v; cl 205 125; is "$(e 8) $(e 9)" "200 1[12][90]" "it is there, and it can be picked"
assert_no_crash
vx_done
