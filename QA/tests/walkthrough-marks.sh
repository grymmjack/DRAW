#!/bin/bash
# =============================================================================
# walkthrough-marks.sh - QA test: formatting in a walkthrough's bubbles (TOOLS/WALK-MARKS): `Ctrl+N` is a key,
#   **bold**, *light*, __underlined__, ==marked==, ~~struck~~, [words]{red}. (The parser: QA/unit/walk-edit-unit.bas;
#   what is drawn behind words: DEV/walk/box-unit.cpp.)
#   1. each mark shows, in its own color, and its signs do not   2. in every style
#   3. the LOOK tab's PART: each of them has a look of its own   4. it is in the file
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=0 WALK_BUBBLE_LOOK=DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== Formatting in a walkthrough's bubbles ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
# px COLOR : how many pixels of the last picture have about this color
px() { magick "$SNAP_RESULT" -alpha off -fuzz 6% -fill black +opaque "$1" -fill white -opaque "$1" -format "%[fx:round(mean*w*h)]" info:; }
# word TEXT LABEL : the bubble says TEXT instead of what it said
word() { aw_click TXT; key ctrl+a; type_text "$1"; wait_for 0.5 "typed"; aw_shot "$2"; }
# has COLOR WHAT N : at least N px more of it than with the plain bubble ($P)
has() { local n w="$SNAP_RESULT"; n="$(px "$1")"; SNAP_RESULT="$P"; n=$(( n - $(px "$1") )); SNAP_RESULT="$w"; (( n >= $3 )) && pass "$2: $n px of $1" || fail "$2: $n px of $1, not $3"; }

key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.8 "it records"
hover "$CANVAS_CX" "$CANVAS_CY"; wait_real 0.4 "a while"; key ctrl+z; wait_real 0.8 "a key"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click PLAY; key Home; wait_for 0.3 "start"
aw_click ADDB

info "--- 1. each of them"
word "Press B for the Brush" "plain"; P="$SNAP_RESULT"
word 'Press `B` for the Brush' "key"; has "#F2F2F4" "a key has a cap" 12; assert_regions_differ "$P" "$SNAP_RESULT" "it shows"
word "Press B for the **Brush**" "bold"; has "#FFFFFF" "bold is white" 8
word "Press B for the ==Brush==" "marked"; has "#5A4A10" "marked" 20
word "Press B for the [Brush]{red}" "red"; has "#FF5555" "red" 8
word "Press B for the [Brush]{#00FF40}" "own"; has "#00FF40" "a color of your own" 8
word "Press B for the __Brush__" "under"; assert_regions_differ "$P" "$SNAP_RESULT" "underlined"; U="$SNAP_RESULT"
word "Press B for the ~~Brush~~" "struck"; assert_regions_differ "$P" "$SNAP_RESULT" "struck"; assert_regions_differ "$U" "$SNAP_RESULT" "... not underlined"
word "Press B for the Brush" "again"; assert_regions_same "$P" "$SNAP_RESULT" "without marks: as before"

info "--- 2. every style"
T='Press `Ctrl+N`, **then** ==drag== [it]{red}'; word "$T" "all"
aw_click TAB_1; Q="$SNAP_RESULT"
for s in ST1_PAPER ST1_C=64 ST2_COMIC ST2_NOTE ST2_CAPTION ST2_NO_BOX ST1_DRAW; do aw_click "$s"; aw_shot "marks-$s"; assert_regions_differ "$Q" "$SNAP_RESULT" "$s"; Q="$SNAP_RESULT"; done

info "--- 3. PART: a look for each of them"
ac() { aw_into "$1" OPTS; aw_click "$1"; }
mk() { aw_v LOOKTEXT | cut -d'|' -f"$1"; } # 13 keys ... 19 colors
# lk ID N WANT NAME : press ID; part N of the look has WANT in it, and it shows
lk() { local a="$SNAP_RESULT"; ac "$1"; [[ ",$(mk "$2")," == *",$3,"* ]] && pass "$4: $(mk "$2")" || fail "$4: $(mk "$2"), no $3"; aw_shot "part-$1"; assert_regions_differ "$a" "$SNAP_RESULT" "$4 shows"; }
is "PART begins with the bubble" "$(aw_v PART)" 0
ac PA1_1; is "KEYS" "$(aw_v PART) $(aw_v TYPEIT)" '1 `Ctrl+N`   `Click`'; screenshot "part-keys"; aw_shot "part-before"
is "nothing changed: nothing in the look" "$(mk 13)" ""
lk MFILL_FF4D6D 13 FF4D6D "a red cap"; lk MSH_PILL 13 PILL "a pill"; lk MINK_FFFFFF 13 FFFFFF "white letters"; lk MF2_HAND 13 HAND "handwriting"; lk MW_BOLD 13 BOLD "bold"; lk ML_UNDER 13 UNDER "a line under it"
ac MFILLN_NONE; [[ "$(mk 13)" == 100,FFFFFF,NONE,* ]] && pass "no fill: $(mk 13)" || fail "no fill: $(mk 13)"; aw_shot "part-nofill"
ac PA2_5; is "MARKED, with its own" "$(aw_v PART) $(aw_v TYPEIT) $(mk 17)" "5 ==words== "
lk MEDGE_FFFFFF 17 FFFFFF "a line round it"; is "... that shows" "$(mk 17 | cut -d, -f5)" 2; lk MSH_ROUND 17 ROUND "round"
ac PA2_7; screenshot "part-colors"; is "COLORS is lit, not BUBBLE too" "$(aw_v PA1) $(aw_v PA2) $(aw_v TYPEIT)" "-1 7 [words]{red}   [words]{#FF8800}"; aw_shot "part-before2"; lk C1_8D8DEC 19 8D8DEC "red is another color"
key ctrl+z; wait_for 0.3 "back"; aw_read; is "Ctrl+Z" "$(mk 19)" ""
ac PA2_5; aw_click RESET; is "RESET: only this part" "$(mk 17) $([[ -n "$(mk 13)" ]] && echo keys)" " keys"
ac PA1_1; aw_click RESET; ac PA1_0; is "the bubble again" "$(aw_v PART)" 0
aw_into FO1_VGA OPTS; aw_box FO1_VGA; Y1=$BY; aw_box FOR_2; Y1=$(( Y1 - BY )); ac FOR_2; is "KEYS + MOUSE has no parts" "$(aw_v PART)" 0; aw_box FO1_VGA; Y2=$BY; aw_box FOR_2; Y2=$(( Y2 - BY )); (( Y2 < Y1 - 10 )) && pass "no PART for them: FONT stands higher" || fail "PART shows for the keys: FONT at $Y1, then $Y2"; ac FOR_0

info "--- 4. the file"
l="$(aw_v LOOKTEXT)"; is "a look says nothing of marks that are as DRAW makes them" "$l" "DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH"
aw_click OK; wait_for 0.6 "closed"
f="$(sed -n 's/^WALK .*|//p' "$DK_DUMP" | tr -d '\r')"
grep -aqF "|$T" "$f" && pass "its words are in the file as they were typed" || fail "not in $f: $T"
assert_no_crash
