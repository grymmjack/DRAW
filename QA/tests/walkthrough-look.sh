#!/bin/bash
# =============================================================================
# walkthrough-look.sh - QA test: how a walkthrough's bubbles and boxes look (TOOLS/WALK-LOOK, the LOOK tab)
#   1. a bubble gets every style, another font, size, color, line, shape, tip, shadow, edges: each shows
#   2. Ctrl+Z takes it back; the next new bubble looks like the last one that was changed
#   3. ALL BUBBLES: only what is changed goes to each; KEYS + MOUSE have a look of their own
#   4. a style of your own: kept as a file, used, deleted
#   5. RESET; all of it is in the file when it is opened again
# LOOKTEXT = font|size|align|text|fill|line|width|solid|shape|tip|shadow|edges
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_PLACE=2 WALK_KEYS_LOOK=DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP WALK_BUBBLE_LOOK=DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== How the bubbles of a walkthrough look ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
look() { aw_read; aw_v LOOKTEXT; }
part() { look | cut -d'|' -f"$1"; }
# lk ID N WANT NAME : press ID, the N-th part becomes WANT, and it shows on the picture
lk() { local a="$SNAP_RESULT"; ac "$1"; is "$4" "$(part "$2")" "$3"; aw_shot "look-$1"; assert_regions_differ "$a" "$SNAP_RESULT" "$4 shows"; }
# aw_scroll ID : the wheel over the options until it is inside of them
aw_scroll() {
    local i top bot x
    aw_read; aw_box TAB_1; top=$(( BY + BH )); x=$(( BX + BW / 2 )); aw_box OK; bot=$(( BY - 24 ))
    for (( i = 0; i < 12; i++ )); do
        aw_box "$1" || { fail "no $1"; return 1; }
        if (( BY < top )); then scroll_up "$x" $(( top + 60 )); elif (( BY + BH > bot )); then scroll_down "$x" $(( top + 60 )); else return 0; fi
        wait_for 0.25 "scrolled"; aw_read
    done
}
slide() { aw_scroll "$1"; aw_box "$1"; click $(( BX + BW * $2 / 100 )) $(( BY + BH / 2 )); wait_for 0.4 "$1"; }
looks() { aw_read; sed -n "s/^ARTWX [^;]*;//p" <<< "$AW" | cut -d"~" -f1 | tr ";" "\n"; }
ac() { aw_scroll "$1"; aw_click "$1"; }

info "--- a recording"
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.8 "it records"
hover "$CANVAS_CX" "$CANVAS_CY"; wait_real 0.4 "a while"; key ctrl+z; wait_real 0.8 "a key"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click PLAY; key Home; wait_for 0.3 "start"
aw_click ADDB; type_text "Press harder for a wider line, and let go at the end."; wait_for 0.5 "typed"
aw_click TAB_1; aw_shot "look-tab"
is "a new bubble" "$(look)" "DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH"

info "--- 1. every style, every part"
for s in ST1_PAPER:ROUND ST1_C=64:BOX ST2_COMIC:CLOUD ST2_NOTE:NOTE ST2_CAPTION:PILL ST2_NO_BOX:NONE ST1_DRAW:BOX; do lk "${s%:*}" 9 "${s#*:}" "style ${s%:*}"; done
lk FO2_HAND 1 HAND "font HAND"; is "a normal font: smooth" "$(part 12)" SMOOTH
lk FO1_VGA 1 VGA "font VGA"; is "a pixel font: sharp" "$(part 12)" SHARP
a="$SNAP_RESULT"; slide LSIZE 95; (( $(part 2) > 60 )) && pass "LETTERS: $(part 2)" || fail "LETTERS: $(part 2)"; aw_shot "look-large"; assert_regions_differ "$a" "$SNAP_RESULT" "larger letters"
lk ALIGN_CENTER 3 CENTER "ALIGN"
lk INK_FF4D6D 4 FF4D6D "the letters' color"; lk FILL_FFFFFF 5 FFFFFF "the fill"; lk EDGE_FF4D6D 6 FF4D6D "the line's color"
a="$SNAP_RESULT"; slide WIDE 90; (( $(part 7) > 8 )) && pass "WIDTH: $(part 7)" || fail "WIDTH: $(part 7)"; aw_shot "look-wide"; assert_regions_differ "$a" "$SNAP_RESULT" "a thicker line"
a="$SNAP_RESULT"; slide SOLID 10; (( $(part 8) < 40 )) && pass "SOLID: $(part 8)" || fail "SOLID: $(part 8)"; aw_shot "look-thin"; assert_regions_differ "$a" "$SNAP_RESULT" "less solid"
lk SH1_ROUND 9 ROUND "ROUND"; lk SH1_PILL 9 PILL "PILL"; lk SH2_CLOUD 9 CLOUD "CLOUD"; lk SH2_NOTE 9 NOTE "NOTE"
lk TIP_LINE 10 LINE "TIP LINE"; lk TIP_NONE 10 NONE "no tip"; lk SHADOW_SOFT 11 SOFT "SHADOW SOFT"; lk SHADOW_HARD 11 HARD "SHADOW HARD"; lk EDGES_SMOOTH 12 SMOOTH "EDGES SMOOTH"

info "--- 2. back, and the next one"
l1="$(look)"; wait_real 1.1 "a step of its own"; ac EDGES_SHARP; is "changed" "$(part 12)" SHARP; key ctrl+z; wait_for 0.3 "back"; is "Ctrl+Z" "$(look)" "$l1"
aw_click ADDB; type_text "Second"; wait_for 0.4 "typed"; is "a new one shows its words" "$(aw_v TAB)" 0; ac TAB_1; is "it looks like the last one" "$(look)" "$l1"

info "--- 3. all of them; the keys"
ac ST2_COMIC; ac FOR_1; ac INK_FF4D6D; ac SHADOW_SOFT; mapfile -t it < <(looks)
is "two bubbles" "${#it[@]}" 2
is "each has the changed parts, else its own" "$(cut -d'|' -f1,4,9,11 <<< "${it[0]}") $(cut -d'|' -f1,4,9,11 <<< "${it[1]}")" "VGA|FF4D6D|NOTE|SOFT HAND|FF4D6D|CLOUD|SOFT"
aw_read; aw_box SHADOW_SOFT; y0=$BY; ac FOR_2; is "KEYS + MOUSE" "$(look)" "DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP"
aw_box SHADOW_SOFT; (( BY < y0 )) && pass "no TIP and no ALIGN for them: the rows after them move up" || fail "TIP or ALIGN shows for the keys: $y0, $BY"
for (( i = 0; i < 60; i++ )); do aw_read; grep -q '^ARTWX.*|CTRL+Z|' <<< "$AW" && break; key Right; wait_for 0.12 "on"; done
aw_shot "keys-draw"
halo() { aw_read; echo "$(aw_v HALO) $(aw_v HALO_C) $(aw_v HALO_S) $(aw_v HALO_R)"; }
a="$SNAP_RESULT"; is "the pointer is plain" "$(halo)" "NONE #ffec8b 40 36"; aw_scroll HALO_SPOT; ac HALO_SPOT; aw_shot "halo"; assert_regions_differ "$a" "$SNAP_RESULT" "POINTER: a spot under it"
a="$SNAP_RESULT"; slide HALO_S 90; aw_shot "halo-solid"; assert_regions_differ "$a" "$SNAP_RESULT" "less shows through"; a="$SNAP_RESULT"; slide HALO_R 80; aw_shot "halo-large"; assert_regions_differ "$a" "$SNAP_RESULT" "larger"
read -r _ _ s r <<< "$(halo)"; (( s > 70 && r > 70 )) && pass "SOLID $s, SIZE $r" || fail "SOLID $s, SIZE $r"; aw_scroll FOR_2; aw_scroll ST1_C=64
lk ST1_C=64 1 C64 "keys in the C=64 style"; lk ST2_CAPTION 9 PILL "keys in the CAPTION style"
mapfile -t i2 < <(looks); is "the bubbles stay" "${i2[*]}" "${it[*]}"

info "--- 4. a style of your own"
ac STYLE_SAVE; bx_wait "*"; type_text "0 Mine"; key Return; wait_for 0.6 "kept"; aw_read
is "it is lit" "$(aw_v OWNED)" 1; is "still on KEYS + MOUSE" "$(aw_v TAB)$(aw_v FOR)" 12; aw_shot "look-own"
ac FOR_0; ac SO1_O1; is "a bubble gets it" "$(part 9)$(aw_v OWNED)" PILL1
ac STYLE_DELETE; bx_wait "*"; key d; wait_for 0.6 "deleted"; aw_read; is "deleted: no style of your own is lit" "$(aw_v OWNED) $(part 9)" "0 PILL"

info "--- 5. RESET, and the file"
ac FOR_2; ac RESET; is "the keys as they were" "$(look)" "DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP"; is "and the pointer" "$(halo)" "NONE #ffec8b 40 36"
mapfile -t it < <(looks); f="$(aw_v SUM1)"; aw_click OK; wait_for 0.6 "closed"
file="$(sed -n 's/^WALK .*|//p' "$DK_DUMP" | tr -d '\r')"
aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; aw_open_file "$(aw_one "$file")"; aw_wait WALKTHROUGH; aw_click PLAY
mapfile -t i2 < <(looks); is "opened again: $f" "${i2[*]}" "${it[*]}"
assert_no_crash
