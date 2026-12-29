#!/bin/bash
# =============================================================================
# walkthrough-record.sh - QA test: View > WALKTHROUGH > RECORD (TOOLS/WALK, native/walk_rec.h)
#   1. Ctrl+Alt+W: the window with its defaults; CANCEL records nothing
#   2. RECORD: it runs, with PAUSE and STOP on the status bar; a stroke, a key and Ctrl+Z, the wheel (alone, with Ctrl),
#      Shift held for a straight line, a tool picked in the toolbox
#   3. PAUSE: a dab adds no picture; RESUME: the next does
#   4. OPEN is up: the picture is held; letters typed in the command palette are not kept
#   5. STOP: a .walk file that ended well; its last picture = the canvas on the screen, without the
#      controls over the status bar; the pointer, the button, the keys and the commands are in it
#   6. the count down (Esc stops it), CANVAS ONLY, and DRAW quit while it records: the file is whole
# Dump: WALK on paused held ms frames takes  pauseX1 X2  stopX1 X2  y  us-a-take worst bytes |path
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=3 WALK_HOLD_FILES=TRUE WALK_ALL_KEYS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A walkthrough is recorded ==="
WK_DIR="$(mktemp -d /tmp/draw-qa-walk-XXXXXX)"

wk_read() { hover 300 240; wait_for 0.3 "drawn"; hover 306 242; dk_settle
    local l; l="$(grep -m1 '^WALK ' "$DK_DUMP" | tr -d '\r')"; W_PATH="${l#*|}"
    read -r _ W_ON W_PAU W_HELD W_MS W_N W_T W_P1 W_P2 W_S1 W_S2 W_Y W_US W_WORST W_BYTES _ <<< "${l%%|*}"; }
wk_is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
wk_btn() { click $(( ($1 + $2) / 2 )) "$W_Y"; wait_for 0.5 "$3"; wk_read; }
DX=$CANVAS_CX; DY=$CANVAS_CY

info "--- 1. the window"
key ctrl+alt+w; aw_wait WALK_RECORD
wk_is "its values" "$(aw_v AREA) $(aw_v FPS) $(aw_v COUNTD) $(aw_v LIVE) $(aw_v FILES) $(aw_v TYPED)" "0 30 3 0 1 0"
snap_region 0 0 "$VP_W" "$VP_H" "walk-window"
aw_click CANCEL; wk_read; wk_is "CANCEL: nothing is recorded" "$W_ON" 0

info "--- 2. it records"
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click COUNTD_0; snap_region 0 0 "$VP_W" "$VP_H" "walk-window-2"; aw_click OK
wait_for 1.0 "it began"; wk_read
wk_is "it records" "$W_ON $W_PAU $W_HELD" "1 0 0"
(( W_P2 > W_P1 && W_S1 > W_P2 && W_S2 > W_S1 )) && pass "PAUSE and STOP are on the status bar" || fail "PAUSE $W_P1 - $W_P2, STOP $W_S1 - $W_S2"
key b; wait_for 0.3 "brush"
drag $(( DX - 30 )) "$DY" $(( DX + 30 )) $(( DY + 10 )); wait_for 0.6 "a stroke"
click "$DX" $(( DY + 30 )); wait_for 0.4 "a dab"; key ctrl+z; wait_for 0.4 "undone"
key grave; wait_for 0.3 "the outline off"; key grave; wait_for 0.3 "and on"
with_mods shift drag $(( DX - 30 )) $(( DY + 40 )) $(( DX + 30 )) $(( DY + 40 )); wait_for 0.4 "a straight line"
scroll_up "$DX" "$DY"; wait_for 0.4 "zoomed in"; scroll_down "$DX" "$DY"; wait_for 0.4 "and out"
ctrl_scroll_up "$DX" "$DY"; wait_for 0.4 "a larger brush"; ctrl_scroll_down "$DX" "$DY"; wait_for 0.4 "a smaller one"
read -r BX BY BW BH <<< "$(awk '$1=="BTN" && $2=="toolbox" && $6=="text" {print $7, $8, $9, $10}' "$DK_DUMP" | head -1)"; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "a tool from the toolbox"; key b; wait_for 0.3 "the brush again"; wk_read
snap_region 0 0 "$VP_W" "$VP_H" "walk-running"
(( W_N > 4 )) && pass "$W_N pictures" || fail "only $W_N pictures"

info "--- 3. PAUSE"
wk_btn "$W_P1" "$W_P2" "paused"; wk_is "paused" "$W_ON $W_PAU" "1 1"
n0=$W_N; click $(( DX - 20 )) $(( DY - 25 )); wait_for 0.5 "a dab"; wk_read; wk_is "no picture while it is paused" "$W_N" "$n0"
wk_btn "$W_P1" "$W_P2" "goes on"; wk_is "it goes on" "$W_ON $W_PAU" "1 0"
click $(( DX + 20 )) $(( DY - 25 )); wait_for 0.5 "a dab"; wk_read
(( W_N > n0 )) && pass "pictures again: $W_N" || fail "still $W_N pictures"

info "--- 4. what is private"
key ctrl+o; wait_for 1.0 "OPEN"; key Escape; wait_for 0.8 "closed"
aw_cmd "Palette Picker: Fore"; key Escape; wait_for 0.6 "closed"
dk_park; key question; wait_for 0.8 "the palette"; type_text "zqj"; wait_for 0.5 "typed"; key Escape; wait_for 0.6 "closed"
wk_read; wk_is "nothing is held any more" "$W_HELD" 0

info "--- 5. STOP"
wait_for 0.6 "the last picture"; wk_read
snap_region $(( DX - 50 )) $(( DY - 40 )) 100 80 "walk-canvas"; seen="$SNAP_RESULT"
click $(( (W_S1 + W_S2) / 2 )) "$W_Y"; aw_wait WALKTHROUGH && pass "STOP: it opens to be played"; aw_click OK; wk_read; wk_is "it stopped" "$W_ON" 0
info "a picture took $W_US us (the longest $W_WORST), $W_BYTES bytes, $W_T asked for"
[[ -f "$W_PATH" ]] && pass "the file is there: $W_PATH" || fail "no file: $W_PATH"
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$W_PATH" "$WK_DIR/last.png" --has=E63232 > "$WK_DIR/look.txt" 2>&1 || fail "it does not read: $(tail -1 "$WK_DIR/look.txt")"
info "$(grep -c '^IN' "$WK_DIR/look.txt") lines of input; $(grep -E '^(LEN|FRAMES|SIZE)' "$WK_DIR/look.txt" | tr '\n' ' ')"
grep -qE '^LEN [1-9]' "$WK_DIR/look.txt" && pass "it ended well" || fail "it did not end well"
wk_has() { grep -qE "^IN [0-9]+ $2" "$WK_DIR/look.txt" && pass "in it: $1" || fail "not in it: $1"; }
wk_has "a command only the menu has a name for" "A 412\|BRUSH CURSORS"
wk_has "the pointer" 'P [0-9]+ [0-9]+$'; wk_has "the button down" 'B 1$'; wk_has "the button up" 'B 0$'
wk_has "the key B" 'K B$'; wk_has "Ctrl+Z" 'K Ctrl\+Z$'; wk_has "the picture was held" 'H 1$'; wk_has "... and went on" 'H 0$'; (( $(grep -cE '^IN [0-9]+ K B$' "$WK_DIR/look.txt") == 2 )) && pass "a key is in it once each time" || fail "the key B is in it more than once"
wk_has "the wheel, up" 'W -1$'; wk_has "the wheel, down" 'W 1$'; wk_has "it zoomed" 'A 406\|'
(( $(grep -cE '^IN [0-9]+ W ' "$WK_DIR/look.txt") == 4 )) && pass "each turn of the wheel once" || fail "the wheel: $(grep -E '^IN [0-9]+ W ' "$WK_DIR/look.txt" | tr '\n' ' ')"
wk_has "Shift held" 'M 2$'; wk_has "Ctrl held" 'M 1$'; wk_has "... let go" 'M 0$'; wk_has "the tool picked in the toolbox" 'A 0\|Text'
wk_has "a command" 'A [0-9]+\|.'
grep -E '^IN [0-9]+ K (Z|Q|J)$' "$WK_DIR/look.txt" && fail "typed letters are in it" || pass "no typed letters in it"
grep '^IN' "$WK_DIR/look.txt" | awk '{ if ($2 < t) bad = 1; t = $2 } END { exit bad }' && pass "the times only grow" || fail "times go back"
read -r sw sh <<< "$(sed -n 's/^SIZE //p' "$WK_DIR/look.txt")"; sc=$(( sw / VP_W ))
magick "$WK_DIR/last.png" -crop "$(( 100 * sc ))x$(( 80 * sc ))+$(( (DX - 50) * sc ))+$(( (DY - 40) * sc ))" +repage "$WK_DIR/part.png"
magick "$seen" -alpha off -sample "$(( 100 * sc ))x$(( 80 * sc ))!" "$WK_DIR/seen.png"
d="$(magick compare -metric AE "$WK_DIR/part.png" "$WK_DIR/seen.png" null: 2>&1)"; d="${d%% *}"
[[ "$d" == 0 ]] && pass "its last picture is what the screen showed" || fail "its last picture differs from the screen: $d px ($WK_DIR/part.png, $seen)"
wk_is "REC, PAUSE and STOP are in none of its pictures (parts with their red)" "$(sed -n 's/^HAS E63232 //p' "$WK_DIR/look.txt")" 0

info "--- 6. the count down, CANVAS ONLY; DRAW quits while it records"
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click COUNTD_3; aw_click AREA_1; aw_click OK
wait_real 0.8 "it counts"; key Escape; wait_for 0.6 "stopped counting"; wk_read; wk_is "Esc: no recording" "$W_ON" 0
key ctrl+alt+w; aw_wait WALK_RECORD; wk_is "the window remembers" "$(aw_v AREA) $(aw_v COUNTD)" "1 3"
aw_click OK; wait_real 4 "it counts to the end"; wk_read; wk_is "then it records" "$W_ON" 1
click "$DX" "$DY"; wait_for 0.6 "a dab"; wk_read
key ctrl+q; bx_wait "*"; key d # (DON'T SAVE)
for i in $(seq 60); do kill -0 "$DRAW_PID" 2>/dev/null || break; sleep 0.1; done; draw_quit
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$W_PATH" > "$WK_DIR/two.txt" 2>&1
grep -qE '^LEN [1-9]' "$WK_DIR/two.txt" && pass "quitting ended it well" || fail "quitting did not end it well: $(head -2 "$WK_DIR/two.txt" | tr '\n' ' ')"
read -r cw ch <<< "$(sed -n 's/^SIZE //p' "$WK_DIR/two.txt")"
(( cw > 200 && cw < sw && ch > 200 && ch < sh )) && pass "only the canvas: $cw x $ch of $sw x $sh" || fail "the canvas part is $cw x $ch of $sw x $sh"
