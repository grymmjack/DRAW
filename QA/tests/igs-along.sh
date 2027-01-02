#!/bin/bash
# =============================================================================
# igs-along.sh - QA test: MOVE THE SELECTED BOX on an IGS layer (TOOLS/IGS-DRAW IGSD_along, native/igs_edit.h igs_ed_along)
#   1. straight across: a loop; the picture under it comes back, its old place is empty, the box is at the end
#   2. Shift keeps the way straight; BEHIND: A COPY; Esc
#   3. Shift keeps a drag of the Move tool straight
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-along
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== a box over the picture ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,4:Z>120,0,159,199:\r\nG#C>2,2:Z>30,30,49,49:\r\n'
b TAB3
px() { vx_run p$1 "$VX/now.ig" --export "$VX/p.png" >/dev/null; vx_px "$VX/p.png" $2; } # of the file the dump shows
keep() { printf 'G#I>0:s>0:\r\nG#C>2,4:Z>120,0,159,199:\r\nG#C>2,2:Z>30,30,49,49:\r\nG#%s\r\n' "$(src | sed 's/.*Z>30,30,49,49:[|]*//; s/|/\r\nG#/g')" > "$VX/now.ig"; }

info "--- 1. across ---"
b ALONG; is "$(e 12)" 0 "no selection: nothing to move"
t m; d 25 25 54 54; b ALONG; is "$(e 12)" 3 "the next click says where"; BTN="$(grep -m1 "^LPPB ALONG " "$VX_DUMP")"; hover $(vx_xy 220 60); wait_for 0.4 "moved"; screenshot "igs-along-aim"
raw_seq keydown shift; wait_for 0.2 "Shift"; cl 220 60; raw_seq keyup shift; wait_for 0.2 "up"; vx_settle
is "$(src)" "*G>1,3,0,0,319,199:*&>0,*G>*" "the screen kept, then a loop" 2>/dev/null; is "$(e 12)" 0 "done"; is "$(grep -m1 "^LPPB ALONG " "$VX_DUMP")" "$BTN" "the panel stays scrolled to MOVE THE SELECTED BOX"; screenshot "igs-along-done"
keep; is "$(px a 35,35)" "$(px b 10,10)" "its old place is empty"; is "$(px c 125,40)" "$(px d 125,150)" "the stripe it went over is whole"; is "$(px e 220,40)" "FF0000FF" "the box is where it went, straight"
t ctrl+z; is "$(last)" "C>2,2:Z>30,30,49,49:" "one undo step"

info "--- 2. a copy stays ---"
bn M_BEHIND 2 4; is "$(v M_BEHIND)" 1 "BEHIND: A COPY"; t m; d 25 25 54 54; b ALONG; t Escape; is "$(e 12)" 0 "Esc: not"
d 25 25 54 54; b ALONG; cl 220 110; keep; is "$(px f 35,35) $(px g 220,110)" "FF0000FF FF0000FF" "here and there"; is "$(px h 125,80)" "$(px i 125,150)" "the stripe is whole"; t ctrl+z

info "--- 3. Shift and the Move tool ---"
t v; cl 40 40; is "$(e 8) $(e 9)" "30 30" "picked"; read -r A B <<< "$(vx_xy 40 40)"; read -r C D <<< "$(vx_xy 80 50)"
raw_seq keydown shift; drag $A $B $C $D; raw_seq keyup shift; wait_for 0.6 "dragged"; vx_settle; is "$(e 8) $(e 9)" "70 30" "across only"
assert_no_crash
vx_done
