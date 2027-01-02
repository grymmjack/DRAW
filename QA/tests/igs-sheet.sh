#!/bin/bash
# =============================================================================
# igs-sheet.sh - QA test: the IGS X-SHEET (GUI/IGS-SHEET): an IGS layer's sounds in time
#   1. ANIM > X-SHEET opens it on an IGS layer; the seconds the file takes; a click on PICTURE: the layer as it is then
#   2. a click in IGS SOUND: the sound picked is in the file there, the pause is cut in two; another sound; dragged
#      over what is drawn next; REMOVE; each one undo step
#   3. a sound in a loop is only shown; another layer hides the panel
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-sheet
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== the IGS X-SHEET ==="
ig_open 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:t>2:\r\nG#C>2,4:Z>60,40,119,79:t>2:\r\n'
O="$(src)"

info "--- 1. the seconds ---"
is "$(xs 2)" 0 "not there at first"; t KP_8; is "$(xs 2)" 1 "Num 8 opens it"; is "$(grep -m1 "^PAINT " "$VX_DUMP" | cut -d" " -f2)" 100 "and is no 8 (80 % opacity)"; is "$(xs 7)" 0 "no sound yet"; screenshot "igs-sheet-empty"
xc $(xat 1 1); is "$(g 6)" 5 "PICTURE at 1 second: after the pause began"; xc $(xat 3 0); is "$(g 6)" 8 "the seconds at 3: the second box too"
xb START; is "$(g 6)" 0 "the start"

info "--- 2. a sound ---"
xc $(xat 1 3); is "$(src | grep -o 'b>[0-9]*')" "b>0" "in the file"; is "$(xclips)" "S0@1.0 *" "at a second"; is "$(xs 8)" 1 "picked"; is "$(src)" "*Z>20,20,79,59:*b>0:*Z>60,40,119,79:*" "between the boxes"
A="$(src)"; xb SND6; is "$(src)" "${A/b>0/b>6}" "EXPLOSION instead"; screenshot "igs-sheet-sound"
xd $(xat 1.05 3) $(xat 3.05 3); is "$(xclips)" "S6@3.0 *" "dragged to 3 seconds"; is "$(src)" "*Z>60,40,119,79:*b>6:*" "after the second box"; is "$(xs 8)" 1 "still picked"
t ctrl+z; is "$(src)" "${A/b>0/b>6}" "undone"; t ctrl+z; t ctrl+z; is "$(src)" "$O" "all undone"
xb SND2; xc $(xat 3.9 3); is "$(src | grep -o 'b>[0-9]*')" "b>2" "GUNSHOT picked first: it is the next"; xb REMOVE; is "$(src | grep -c 'b>')" 0 "REMOVE"; is "$(xs 8)" 0 "nothing is picked"

info "--- 3. only shown ---"
t ctrl+shift+n; is "$(xs 2)" 0 "a pixel layer: no IGS X-SHEET"
ig_open 'G#I>0:s>0:\r\nG#&>0,3,1,20,b,1,3:\r\nG#t>2:\r\n'
[[ "$(xs 2)" == 1 ]] || t KP_8
is "$(xclips)" "O@*" "a loop's sounds"; A="$(src)"; read -r X Y <<< "$(xat 0.3 2)"; xc $X $Y; is "$(xs 8)" 0 "not picked"; is "$(src)" "$A" "nothing changed"
assert_no_crash
vx_done
