#!/bin/bash
# =============================================================================
# igs-draw.sh - QA test: drawing on an IGS layer (TOOLS/IGS-DRAW, native/igs_edit.h)
#   1. the tools write IGS commands: a line, a box, filled ones, an ellipse, brush, dot, eraser, fill, spray; a
#      setting only when it changes; each one undo step
#   2. drawn in the middle of the file: after the command shown, and the layer stays there, undo too
#   3. text: all six sizes of the ST, turns, styles from the PEN tab; Enter a line below, Esc done
#   4. saved as .ig and opened again: the same picture
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-draw
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== drawing on an IGS layer ==="
ig_open 'G#I>0:s>0:\r\n'
is "$(src)" "G#I>0:s>0:" "an empty one"

info "--- 1. the tools ---"
t l; d 20 20 80 50; is "$(last)" '*L>*,*,*,*:' "a line"; A="$(last)"
d 20 30 80 60; is "$(last)" 'L>*' "the next in the same color: nothing but the line"
t r; d 100 20 140 50; is "$(last)" '*z>5,*' "a box: five points"
t shift+r; d 150 20 190 50; is "$(last)" '*Z>*' "a filled box"
t c; d 200 20 240 50; is "$(last)" '*J>*,0,360:' "an ellipse"
t shift+c; d 250 20 290 50; is "$(last)" '*Q>*' "a filled one"
t b; d 20 80 80 110; is "$(last)" '*[zL]>*' "a brush stroke"
t d; cl 100 90; is "$(last)" '*P>*' "a dot"
t f; cl 170 35; is "$(last)" '*F>170,35:' "a fill"
N=$(g 5); t k; d 220 90 240 100; is "$(( $(g 5) > N + 5 ))" 1 "the spray: points"
t e; d 20 80 80 110; is "$(last)" '*C>1,0:*' "the eraser draws with pen 0"; screenshot "igs-draw-tools"
N=$(g 5); t ctrl+z; is "$(( $(g 5) < N ))" 1 "Ctrl+Z takes it back"; t ctrl+z; A=$(g 5); is "$(( A < N - 5 ))" 1 "and the whole spray"
t ctrl+y; is "$(( $(g 5) > A ))" 1 "Ctrl+Y again"; is "$(g 6)" -1 "it is the finished picture"

info "--- 2. in the middle ---"
b BACK; b BACK; b BACK; K=$(g 6); N=$(g 5); t l; d 20 150 80 180; M=$(g 5)
is "$(g 6)" "$((K + M - N))" "drawn there: the layer shows up to it ($K of $N, now $(g 6) of $M)"
t ctrl+z; is "$(g 5) $(g 6)" "$N $K" "undone: back at the command it was at"
t ctrl+y; is "$(g 5) $(g 6)" "$M $((K + M - N))" "and again"
b ALL; t ctrl+z; b ALL

info "--- 3. text ---"
b TAB2; screenshot "igs-draw-pen"
t t; I=0
for S in 8 9 10 16 18 20; do I=$((I + 1)); bn TSIZE $I 6; is "$(v TSIZE)" "$S" "size $S"; cl $((5 + I * 30)) $((60 + I * 15)); type_text 'Ag'; wait_for 0.5 "typed"; vx_settle; park_mouse; key Escape; wait_for 0.5 "done"; vx_settle; is "$(src | grep -o 'W>[^@]*@' | tail -1)" "W>*Ag@" "written"; is "$(src | grep -o 'E>[0-9,]*' | tail -1)" "E>0,$S,0" "in that size"; done
screenshot "igs-draw-sizes"
bn TSIZE 2 6; bn TTURN 2 4; b T_BOLD; cl 300 150; type_text 'up'; wait_for 0.5 "typed"; vx_settle; screenshot "igs-draw-turned"; park_mouse; key Return; wait_for 0.4 "next"; type_text 'b'; wait_for 0.4 "typed"; key Escape; wait_for 0.5 "done"; vx_settle
is "$(src | grep -o 'E>[0-9,]*' | tail -1)" "E>1,9,1" "bold, upward"; is "$(src | grep -o 'W>[^@]*@' | tail -2 | tr -d '\n')" "W>300,150,up@W>308,150,b@" "Enter: the next line beside it"
b T_BOLD; bn TTURN 1 4

info "--- 4. saved ---"
N=$(g 5); B=$(g 4); b EXPORT; wait_for 1.2 "dialog"; type_path "$VX/out.ig"; vx_settle; screenshot "igs-draw-saved"
is "$(stat -c %s "$VX/out.ig" 2>/dev/null)" "$B" "the .ig has every byte"
vx_run o "$VX/out.ig" --export "$VX/o.ig" --export "$VX/o.png"; cmp -s "$VX/out.ig" "$VX/o.ig" && pass "it opens, the same file again" || fail "another file after opening"
is "$(vx_colors "$VX/o.png")" "[2-9]*" "and something is in it"
assert_no_crash
vx_done
