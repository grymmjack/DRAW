#!/bin/bash
# =============================================================================
# igs-compile.sh - QA test: any picture as IGS (TOOLS/IGS-LAYER IGSL_compile$, native/igs_compile.h)
#   1. a PNG exported as .ig: short, and it opens as the same picture; colors an ST does not have: the nearest
#   2. a photo's noise: the ST's screen memory; the wrong size says what is needed
#   3. a document with an IGS layer: its own file, or COMPILE=1 the picture
#   4. ATONCE=1: nothing is seen until the last line has the colors; a dither brings its own pattern
#   5. Layer > IGS LAYER FROM THE PICTURE: a layer to go on with, one undo step
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
T=igs-compile
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/igs-lib.sh"
info "=== a picture as IGS ==="
same() { local d; d="$(compare -metric AE "$1" "$2" null: 2>&1)"; [[ "${d%% *}" == 0 ]] && pass "$3" || fail "$3: $d pixels differ"; }
convert -size 320x200 xc:black +antialias -fill '#FF0000' -draw 'circle 90,90 90,40' -fill '#00FF00' -draw 'polygon 150,20 300,60 200,150' -stroke white -fill none -draw 'line 5,190 310,120' "PNG24:$VX/a.png"

info "--- 1. short, and the same ---"
vx_run a "$VX/a.png" --export "$VX/a.ig"; is "$(vx_rc a)" 0 "a PNG exports as .ig"
N=$(qa_fsize "$VX/a.ig"); (( N > 100 && N < 1500 )) && pass "it is short: $N bytes" || fail "its size: $N"
grep -v 'f>' "$VX/a.ig" | awk 'length($0) > 80 { bad = 1 } END { exit bad }' && pass "lines of 78 (a polygon is as long as it is)" || fail "a line is too long"
vx_run b "$VX/a.ig" --export "$VX/b.png"; convert "$VX/b.png" -alpha off "PNG24:$VX/b2.png"; same "$VX/a.png" "$VX/b2.png" "it draws the picture, pixel for pixel"
convert -size 640x200 gradient:navy-orange "PNG24:$VX/g.png"; vx_run g "$VX/g.png" --export "$VX/g.ig"; vx_run g2 "$VX/g.ig" --export "$VX/g2.png"; is "$(identify -format '%wx%h' "$VX/g2.png")" "640x200" "MEDIUM stays MEDIUM"; is "$(vx_colors "$VX/g2.png")" "4" "in its four colors"

info "--- 2. noise, a wrong size ---"
convert -size 320x200 -seed 7 xc:gray +noise Random "PNG24:$VX/n.png"; vx_run n "$VX/n.png" --export "$VX/n.ig"; N=$(qa_fsize "$VX/n.ig"); (( N > 32000 && N < 32600 )) && pass "noise: screen memory, $N bytes" || fail "noise: $N bytes"
vx_run n2 "$VX/n.ig" --export "$VX/n2.png"; is "$(vx_colors "$VX/n2.png")" "8" "it opens, in its 8 colors"
convert -size 100x100 xc:red "PNG24:$VX/w.png"; vx_run w "$VX/w.png" --export "$VX/w.ig"; [[ ! -e "$VX/w.ig" ]] && pass "100 x 100: no file" || fail "100 x 100 wrote one"

info "--- 3. an IGS layer ---"
printf 'G#I>0:s>0:\r\nG#C>2,2:Z>20,20,79,59:t>1:\r\nG#C>2,4:Z>20,20,79,59:\r\n' > "$VX/l.ig"
vx_run l "$VX/l.ig" --export "$VX/l1.ig"; cmp -s "$VX/l.ig" "$VX/l1.ig" && pass "its own file, every byte" || fail "another file"
vx_run m "$VX/l.ig" --export "$VX/l2.ig" --export-set COMPILE=1; is "$(grep -o 'Z>' "$VX/l2.ig" | wc -l)" 1 "COMPILE=1: only what is seen"

info "--- 4. at once, own patterns ---"
vx_run h "$VX/a.png" --export "$VX/h.ig" --export-set ATONCE=1; vx_run h2 "$VX/h.ig" --export "$VX/h.png"; convert "$VX/h.png" -alpha off "PNG24:$VX/h2.png"; same "$VX/a.png" "$VX/h2.png" "ATONCE=1 is the same picture"
head -n -1 "$VX/h.ig" > "$VX/i.ig"; vx_run i "$VX/i.ig" --export "$VX/i.png"; is "$(vx_colors "$VX/i.png")" "1" "without its last line nothing is seen"
convert -size 320x200 pattern:gray50 -depth 8 "PNG24:$VX/d.png"; vx_run d "$VX/d.png" --export "$VX/d.ig"; is "$(grep -c 'X>7,1,' "$VX/d.ig") $(grep -c 'A>[23],' "$VX/d.ig")" "1 0" "a dither: a pattern of its own, none of the ST's"; is "$(vx_said d)" "*2.18 or later*" "it says what that needs"

info "--- 5. as a layer ---"
DRAW_EXTRA_ARGS="$VX/a.png"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; vx_settle
park_mouse; key question; wait_for 0.4 "palette"; type_text "igs layer from the picture"; wait_for 0.3 "filter"; key Return; wait_for 1 "made"; vx_settle; is "$(g 5)" "[1-9]*" "its commands"; is "$(src)" "*[0-9]:" "a file"; screenshot "igs-compile-layer"
t ctrl+z; is "$(g 5)" "" "undone: no IGS layer"
assert_no_crash
vx_done
