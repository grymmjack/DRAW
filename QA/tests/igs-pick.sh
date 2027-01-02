#!/bin/bash
# =============================================================================
# igs-pick.sh - QA test: the Move tool on an IGS layer (TOOLS/IGS-DRAW)
#   1. a click picks what gave a pixel its color; a line and the lines that go on from it are one
#   2. a drag and the arrows move it: only its own numbers change in the file; undo
#   3. COLOR, EARLIER, LATER, Del; what comes after keeps its looks
#   4. nothing there: nothing picked; Esc
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-pick
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== picking on an IGS layer ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:\r\nG#C>2,4:Z>60,40,119,79:\r\nG#C>1,3:L>150,20,200,20:D>200,60:\r\nG#Z>150,100,180,120:\r\n'
O="$(src)"
t v; is "$(e 6)" -1 "nothing is picked"

info "--- 1. a click ---"
cl 30 30; is "$(e 6) $(e 7)" "3 4" "the first box"; is "$(e 8) $(e 9) $(e 10) $(e 11)" "20 20 79 59" "its box"; is "$(v PICKED)" 1 "the panel has it: $(v THING)"; screenshot "igs-pick-one"
cl 200 40; is "$(e 6) $(e 7)" "7 9" "a line and the one that goes on from it"

info "--- 2. moved ---"
d 200 40 220 50; Y=$(e 9); is "$((Y == 29 || Y == 30))" 1 "10 down, one less where the tall pixels round it: $Y"
is "$(src)" "${O/L>150,20,200,20:D>200,60/L>170,$Y,220,$Y:D>220,$((Y + 40))}" "both ends of both"; is "$(e 8)" "170" "it is still picked"
t ctrl+z; is "$(src)" "$O" "undone"
cl 30 30; t Right; t Down; is "$(src)" "${O/Z>20,20,79,59/Z>21,21,80,60}" "the arrows: a pixel each"; t ctrl+z; t ctrl+z; is "$(src)" "$O" "undone"

info "--- 3. the panel's buttons ---"
cl 30 30; b P_LATER; is "$(e 8) $(e 9) $(e 10) $(e 11)" "20 20 79 59" "LATER: it covers the other one now"; screenshot "igs-pick-later"
cl 70 50; is "$(e 8) $(e 10)" "20 79" "where both are it is on top"; b P_EARLIER; cl 70 50; is "$(e 8) $(e 10)" "60 119" "EARLIER: under it again"
b P_COLOR; is "$(src)" '*C>2,[0-9]*:Z>60,40,119,79:*' "COLOR: a pen of its own"
cl 110 70; A="$(src)"; t Delete; is "$(src | grep -c 'Z>60,40')" 0 "Del: gone"; is "$(src | grep -c 'Z>150,100,180,120')" 1 "the rest is there"; is "$(e 6)" -1 "nothing is picked"
t ctrl+z; is "$(src)" "$A" "undone"

info "--- 4. nothing ---"
cl 30 30; cl 300 190; is "$(e 6)" -1 "an empty place: nothing"; cl 30 30; t Escape; is "$(e 6)" -1 "Esc: nothing"
assert_no_crash
vx_done
