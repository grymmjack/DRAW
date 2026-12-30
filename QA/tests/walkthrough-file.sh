#!/bin/bash
# =============================================================================
# walkthrough-file.sh - QA test: a .walk opens in the player however it is opened (TOOLS/WALK WALK_took%)
#   1. named on the command line: played over an empty document, DONE leaves that open and unnamed
#   2. dropped on the canvas while the picture has unsaved changes: no question, the picture is as it was
#   3. File > Open DRAW Project (Ctrl+Shift+O's dialog)
#   4. --export of one: a message and exit code 1, no picture; --export-walkthrough: a video; a .walk that is none: a message box
# Dump <dump>.artw (WALKTHROUGH), <dump>.box; a drop = its path in <dump>.drop
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A walkthrough is opened as a file ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
DX=$CANVAS_CX; DY=$CANVAS_CY
hist() { { hover $(( DX + 90 )) $(( DY + 60 )); wait_for 0.3 "drawn"; hover $(( DX + 93 )) $(( DY + 61 )); wait_for 0.3 "drawn"; } >/dev/null; sed -n 's/^HIST //p' "$DK_DUMP" | cut -d' ' -f1,2; }
played() { aw_wait WALKTHROUGH; is "$1: the player is open" "$AW_ON" 1; [[ "$(aw_v SUM1)" == *walk* || "$(aw_v SUM1)" == *WALK* ]] && pass "$1: $(aw_v SUM1)" || fail "$1: it shows [$(aw_v SUM1)]"; }
done_() { aw_click OK; wait_for 0.6 "closed"; aw_read; is "DONE closes it" "$AW_ON" 0; }

key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"
key b; drag $(( DX - 40 )) $(( DY - 10 )) $(( DX + 40 )) "$DY"; wait_real 0.8 "a stroke"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click OK; wait_for 0.6 "closed"
file="$(/bin/ls "$XDG_DATA_HOME"/DRAW/WALKTHROUGHS/WALK-*.walk 2>/dev/null | tail -1)"
[[ -n "$file" ]] || { dk_park; dk_settle; file="$(sed -n 's/^WALK .*|//p' "$DK_DUMP" | tr -d '\r')"; }
one="$(aw_one "$file")"; file="$one/$(basename "$file")"; [[ -s "$file" ]] && pass "recorded: $(basename "$file")" || fail "nothing was recorded"

info "--- 1. on the command line"
draw_quit; draw_settle; rm -f "$DK_DUMP" "$DK_DUMP.artw"; DRAW_EXTRA_ARGS="$file"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1 "launched"
played "command line"; screenshot "walk-file"; done_
[[ "$(adapter_window_title 2>/dev/null)" == *.walk* ]] && fail "the document took the walkthrough's name" || pass "the document has not taken its name"

info "--- 2. dropped, with unsaved changes"
key b; drag $(( DX - 40 )) $(( DY + 10 )) $(( DX + 40 )) $(( DY + 20 )); wait_for 0.5 "a stroke"; h0="$(hist)"; snap_region $(( DX - 60 )) $(( DY - 20 )) 120 60 "before"; a="$SNAP_RESULT"
native_path "$file" > "$DK_DUMP.drop"; hover "$DX" "$DY"; wait_for 1.2 "dropped"
played "a drop"; done_
is "nothing was done to the picture" "$(hist)" "$h0"; snap_region $(( DX - 60 )) $(( DY - 20 )) 120 60 "after"; assert_regions_same "$a" "$SNAP_RESULT" "and it looks as it did"

info "--- 3. File > Open"
key ctrl+z; wait_for 0.4 "undone"
aw_cmd "Open Project (.draw)"; bx_read 2>/dev/null; [[ "$(head -1 "$DK_DUMP.box" 2>/dev/null)" == "BOX 1 "* ]] && { key d; wait_for 0.8 "not saved"; }
aw_open_file "$one"; played "File > Open"; done_

info "--- 4. no picture"
vx_run ex "$file" --export "$VX/no.png"; is "--export: exit code" "$(vx_rc ex)" 1; [[ -f "$VX/no.png" ]] && fail "it wrote a picture" || pass "no picture is written: $(vx_said ex)"
vx_run vi "$file" --option WALK_VIDEO_SIZE=0 --option WALK_VIDEO_STILL=0 --export-walkthrough "$VX/w.mp4"
if [[ "$(vx_said vi)" == *"needs ffmpeg"* ]]; then info "no video here: $(vx_said vi)"; else
    is "--export-walkthrough: exit code ($(vx_said vi))" "$(vx_rc vi)" 0; [[ "$(head -c 8 "$VX/w.mp4" 2>/dev/null | tail -c 4)" == ftyp ]] && pass "an .mp4" || fail "no .mp4: $(/bin/ls -l "$VX")"
    if ffmpeg -version > /dev/null 2>&1; then
        vx_run vf "$file" --option WALK_VIDEO_SIZE=0 --option WALK_VIDEO_STILL=0 --option WALK_VIDEO_FADE=1 --export-walkthrough "$VX/f.mp4"
        light() { ffmpeg -loglevel error -ss "$2" -i "$1" -frames:v 1 -vf scale=1:1:flags=area -f rawvideo -pix_fmt gray - 2>/dev/null | od -An -tu1 | awk '{print $1; exit}'; }
        mid="$(ffmpeg -i "$VX/f.mp4" 2>&1 | sed -n 's/.*Duration: ..:..:\([0-9.]*\),.*/\1/p' | awk '{print $1 / 2}')"
        n0=$(light "$VX/w.mp4" 0); f0=$(light "$VX/f.mp4" 0); f1=$(light "$VX/f.mp4" "$mid"); n1=$(light "$VX/w.mp4" "$mid")
        (( ${f0:-99} * 5 < ${n0:-0} && ${f1:-0} * 10 >= ${n1:-99} * 9 )) && pass "WALK_VIDEO_FADE: out of black (light $f0, not $n0), then the picture ($f1, $n1 without)" || fail "the fade: light '$f0' at the start ('$n0' without), '$f1' at $mid s ('$n1' without)"
    fi
fi
vx_run vb "$file" --export-walkthrough "$VX/w.bmp"; is "a .bmp of it: exit code ($(vx_said vb))" "$(vx_rc vb)" 1
echo "no walkthrough" > "$one/bad.walk"; native_path "$one/bad.walk" > "$DK_DUMP.drop"; hover "$DX" "$DY"; bx_wait "*WALKTHROUGH*"; key Return; bx_gone

info "--- 5. the one that is being recorded: it is stopped first, then played"
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"; key b; drag $(( DX - 30 )) $(( DY + 30 )) $(( DX + 30 )) $(( DY + 34 )); wait_real 0.5 "a stroke"
now="$(sed -n 's/^WALK .*|//p' "$DK_DUMP" | tr -d '\r')"; is "it records" "$(sed -n 's/^WALK //p' "$DK_DUMP" | cut -d' ' -f1)" 1
echo "$now" > "$DK_DUMP.drop"; hover "$DX" "$DY"; wait_for 1.2 "dropped"; played "the running one"; done_; dk_park; dk_settle; is "it is stopped" "$(sed -n 's/^WALK //p' "$DK_DUMP" | cut -d' ' -f1)" 0
assert_no_crash
vx_done
