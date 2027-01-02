#!/bin/bash
# =============================================================================
# igs-layer.sh - QA test: IGS layers, Atari ST pictures of BBSes (TOOLS/IGS-LAYER, GUI/IGS-PROPS)
#   1. command line: an .ig opens, --igs adds one, export is the same file byte for byte, also out of
#      a .draw; the colors of its picture; a medium-resolution file is a 640 x 200 document; not in
#      another size of document
#   2. the panel: STEP, BACK, a row, ALL, PLAY to the end
#   3. an export while it is half drawn has the finished picture
#   4. SCREEN: another resolution, undo; the palette is the picture's colors: 16 in LOW, 4 in MEDIUM
#   5. MODEM PREVIEW: the pauses keep their time; a faster modem makes it shorter, not faster than that;
#      STOP HERE AND EDIT leaves the panel at that command
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1 MODEM_COMPRESSION=FALSE MODEM_LOOP=FALSE MODEM_CODE=FALSE MODEM_BAUD=2400
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/modem-lib.sh"
info "=== IGS layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "igs-layer-fail"; }; }

info "--- 1. files ---"
# red, green and blue set by S; a box of each, half a second between them; a comment-like text line kept as it is
printf 'G#I>1:s>0:S>1,7,0,0:S>2,0,7,0:S>3,0,0,7:\r\nG#C>2,1:Z>10,10,60,60:\r\nG#t>1:C>2,2:Z>100,10,150,60:\r\nG#t>1:C>2,3:Z>200,10,250,60:\r\n' > "$VX/in.ig"
vx_run a "$VX/in.ig" --export "$VX/a.ig" --export "$VX/a.png" --export "$VX/a.draw"
is "$(vx_rc a)" 0 "an .ig opens and exports: $(vx_said a)"
is "$(identify -format '%wx%h' "$VX/a.png")" 320x200 "low resolution"
cmp -s "$VX/in.ig" "$VX/a.ig" && pass "the same file, byte for byte" || fail "the exported .ig differs"
is "$(vx_px "$VX/a.png" 30,30 120,30 220,30)" "FF0000FF 00FF00FF 0000FFFF" "three boxes in its own colors"
vx_run b "$VX/a.draw" --export "$VX/b.ig" --export "$VX/b.png"
cmp -s "$VX/in.ig" "$VX/b.ig" && pass "the same out of a .draw" || fail "not the same out of a .draw"
is "$(compare -metric AE "$VX/a.png" "$VX/b.png" null: 2>&1 | cut -d' ' -f1)" 0 "the same picture out of a .draw"
printf 'G#L>0,0,600,100:\r\n' > "$VX/m.ig"
vx_run m --igs "$VX/m.ig" --export "$VX/m.png"; is "$(identify -format '%wx%h' "$VX/m.png")" 640x200 "--igs: a file for medium resolution makes its document"
printf 'nothing here\n' > "$VX/no.ig"
vx_run no --igs "$VX/no.ig" --export "$VX/no.png"; [[ "$(vx_rc no)" != 0 ]] && pass "a file without IGS is refused" || fail "a file without IGS went in"

info "--- 2. the panel ---"
DRAW_EXTRA_ARGS="$VX/in.ig"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle; screenshot "igs-layer-panel"
g() { grep -m1 '^IGSL ' "$VX_DUMP" | cut -d' ' -f"$1"; }
b() { local X Y W H; read -r _ _ X Y W H <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$H" ]] || { fail "no $1 button"; return; }; click $((X + W / 2)) $((Y + H / 2)); wait_for 0.6 "$1"; vx_settle; }
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
N=$(g 5); is "$(( N > 9 ))" 1 "its commands are listed ($N)"; FULL=$(g 6)
b BACK; is "$(g 6)" "$N" "BACK from the finished picture: the last command"
b BACK; is "$(g 6)" "$((N - 1))" "BACK: one less"; b STEP; is "$(g 6)" "$N" "STEP: one more"
b ROW1; A=$(g 6); is "$(( A < N ))" 1 "a click on a row goes there ($A)"
info "--- 3. exported half drawn ---"
key ctrl+s; wait_for 1 "save"; vx_settle; is "$(g 6)" "$FULL" "a save brings the finished picture back"; key Escape; wait_for 0.6 "closed"; vx_settle
b ROW1; b ALL; is "$(g 6)" "$FULL" "ALL: the finished picture"
b PLAY; wait_real 4 "it plays 2 seconds"; vx_settle; is "$(g 6) $(g 7)" "$FULL 0" "PLAY ends with the finished picture"

info "--- 4. SCREEN ---"
np() { grep -m1 '^NEWDOC ' "$VX_DUMP" | tr -d '\r' | sed -E 's/^NEWDOC ([^ ]+ ){5}([0-9]+) \|/\2 /'; }
is "$(g 3) $(v RES)" "0 LOW" "low resolution"; is "$(np)" "16 " "the palette: the file's own 16 colors"
read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB RES ' "$VX_DUMP")"
click $((X + W / 2)) $((Y + H / 2)); wait_for 0.5 "list"; click $((X + W / 2)) $((Y + H + H / 2 + H)); wait_for 0.8 "picked"; vx_settle; screenshot "igs-layer-medium"
is "$(g 3) $(v RES)" "1 MEDIUM" "SCREEN: MEDIUM"; is "$(np)" "4 " "4 colors of its own"
park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle; is "$(g 3) $(v RES)" "0 LOW" "one undo step back"; is "$(np)" "16 " "the palette too"
b BACK; K=$(g 6); wait_real 1.6 "the once-a-second check of the document's size"; vx_settle; is "$(( K > 0 )) $(g 6)" "1 $K" "a step right after that stays where it is"

info "--- 5. MODEM PREVIEW ---"
park_mouse; key KP_Decimal; md_wait "" 2; is "$(md_n 17)" 8 "MODEM PREVIEW plays it"
key space; md_settle; key End; md_settle; A=$(md_n 3); is "$(md_n 4) $(md_n 5)" "$N $N" "every command is a step"
is "$(( A > 2050 ))" 1 "2400 baud: longer than its two seconds of pauses ($A / 1000 s)"
for i in 1 2 3 4 5 6 7; do key Up; wait_for 0.2 "faster"; done; md_settle; B=$(md_n 3)
is "$(( B < A && B >= 2000 ))" 1 "115200 baud: shorter, the pauses stay ($B / 1000 s)"
for i in 1 2 3; do key Left; wait_for 0.2 "back"; done; md_settle; screenshot "igs-layer-modem"; K=$(md_n 4)
key e; wait_for 0.8 "edit here"; vx_settle; is "$(g 6)" "$K" "STOP HERE AND EDIT: the panel is at command $K"

info "--- 6. the sound ---"
printf 'G#I>1:s>0:\r\nG#n>1,0,15,69,100,0:n>1,1,15,73,100,4:\r\nG#C>2,1:Z>10,10,60,60:\r\n' > "$VX/s.ig"
vx_run s "$VX/s.ig" --option MODEM_BAUD=0 --export "$VX/s.wav"; is "$(vx_rc s)" 0 "--export .wav: $(vx_said s)"
is "$(( $(qa_fsize "$VX/s.wav") > 80000 && $(qa_fsize "$VX/s.wav") < 96000 ))" 1 "a second of it ($(qa_fsize "$VX/s.wav") bytes)"
vx_run q "$VX/in.ig" --export "$VX/q.wav"; [[ "$(vx_rc q)" != 0 && ! -s "$VX/q.wav" ]] && pass "a file without sound has no .wav" || fail "a .wav of a silent file"
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$VX/s.ig"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; vx_settle
is "$(g 8)" 0 "nothing sounds before PLAY"; b PLAY; wait_real 2 "it plays a second"; vx_settle
is "$(g 8)" 1 "PLAY starts its sound"; is "$(( $(g 9) > 900 ))" 1 "the track is as long as the notes ($(g 9) / 1000 s)"
b SOUND; is "$(v SOUND)" 0 "SOUND off"; b PLAY; wait_real 2 "it plays"; vx_settle; is "$(g 8)" 1 "PLAY without it"
assert_no_crash
vx_done
