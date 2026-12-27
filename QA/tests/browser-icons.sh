#!/bin/bash
# =============================================================================
# browser-icons.sh - bigger icons in the BROWSER panel and OPEN, and its top row (Rick 2026-12-27:
# "ctrl+wheel over LIST and DETAILS to change the icon size, and same for nav pane!", "find should
# always anchor top right", "just make that use an up arrow like the back/forward")
#   1. Ctrl+wheel over DETAILS, LIST, the places: rows higher, each its own size, 1 and 5 the ends;
#      a click still takes the row under the pointer; the wheel alone scrolls
#   2. kept over a restart; OPEN has the same sizes
#   3. FIND at the right end of the first row, the panel wide or narrow; BACK, FORWARD, UP side by side; UP goes up
# Dump <dump>.brf: FLWI selected x y w h name, FLWL x y w h label|path, FLWC id x y w h
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 BROWSER_DEFAULT_VIEW_MODE=1 BROWSER_DEFAULT_PREVIEW_OPEN=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"; FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.brf"
info "=== BROWSER: icon sizes, the top row ==="
D="/tmp/draw-qa-bi-$$"; A="$D/art"; mkdir -p "$D/home" "$D/data" "$A/sub/deep"
for i in 1 2 3 4 5 6; do magick -size 16x16 xc:lime "PNG32:$A/pic$i.png"; done
OLD_XDG="${XDG_DATA_HOME-__unset__}"
fw_home "$D/home"; export XDG_DATA_HOME="$D/data" DRAW_DATA_DIR="$D/data/DRAW"
BASE="$DRAW_TEST_OPTIONS --option BROWSER_DEFAULT_FOLDER=$A"
up() { DRAW_TEST_OPTIONS="$BASE ${1:-}"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; dk_begin; dk_park; dk_settle; }
row() { fw_read; awk -v n="$1" '/^FLWI /{s=$0; sub(/^FLWI [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ /,"",s); if (s==n) {print $6; exit}}' <<< "$FWT"; } # NAME: its row's height
place() { fw_read; awk '/^FLWL /{print $5}' <<< "$FWT" | sort -n | tail -1; }
sel() { fw_read; awk '/^FLWI 1 /{s=$0; sub(/^FLWI [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ [0-9-]+ /,"",s); print s; exit}' <<< "$FWT"; }
box() { fw_read; read -r _ _ PX PY PW PH <<< "$(grep -m1 "^FLWC $1 " <<< "$FWT")"; }
zoom() { local i; box "$1"; for i in $(seq 1 "$3"); do with_mods ctrl "$2" $(( PX + PW / 2 )) $(( PY + PH / 2 )); wait_for 0.25 "Ctrl+wheel"; done; dk_park; dk_settle; }
big() { awk -v a="${1:-0}" -v b="${2:-0}" -v k="$3" 'BEGIN{exit !(b > 0 && a > 0 && a > b * (k - 0.12) && a < b * (k + 0.12))}'; } # A is k times B
BF="$FW_DUMPF"; up; FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.flw"; key ctrl+o; fw_open "OPEN"; O0=$(place); key Escape; key Escape; wait_for 0.4 "closed"; FW_DUMPF="$BF"
fw_open "the panel"; H0=$(row pic1.png); L0=$(place); info "a row $H0, a place $L0"
zoom LI scroll_up 2; H1=$(row pic1.png); big "$H1" "$H0" 2.6 && pass "DETAILS: icons 3 times as big, rows $H0 -> $H1" || fail "DETAILS: rows $H0 -> $H1"
[[ "$(place)" == "$L0" ]] && pass "the places as they were" || fail "the places changed: $(place)"
screenshot "bi-details"
fw_file pic2.png; [[ "$(sel)" == pic2.png ]] && pass "a click takes the row under it" || fail "took $(sel)"
fw_click VIEW_0; H2=$(row pic1.png); [[ "$H2" == "$H0" ]] && pass "LIST has its own size ($H2)" || fail "LIST: $H2, was $H0"
zoom LI scroll_up 1; H3=$(row pic1.png); big "$H3" "$H0" 1.8 && pass "LIST: twice as big ($H3)" || fail "LIST: $H0 -> $H3"
zoom PL scroll_up 1; L1=$(place); big "$L1" "$L0" 1.8 && pass "the places: twice as big ($L0 -> $L1)" || fail "the places: $L0 -> $L1"
screenshot "bi-places"
fw_place "[Ss][Aa][Mm][Pp][Ll][Ee][Ss]"; wait_for 0.5 "SAMPLES"; P="$(fw_unix "$(fw_v FLWP)")"; [[ "$P" == */SAMPLES ]] && pass "a click takes the place under it" || fail "went to $P"
fw_click BACK; fw_is FLWP "$A" "BACK"
zoom PL scroll_down 4; [[ "$(place)" == "$L0" ]] && pass "never smaller than 1" || fail "smaller: $(place)"
zoom PL scroll_up 8; big "$(place)" "$L0" 4.2 && pass "never bigger than 5 ($(place))" || fail "at the most: $(place)"; screenshot "bi-places-5"
box PL; for i in 1 2 3; do scroll_down $(( PX + PW / 2 )) $(( PY + PH / 2 )); done; wait_for 0.3 "the wheel"; fw_read
[[ "$(awk '/^FLWL /{print $3; exit}' <<< "$FWT")" -lt "$PY" ]] && pass "the wheel alone scrolls them" || fail "the wheel did not scroll the places"
zoom PL scroll_down 3
info "--- the top row"
top_row() { # WHAT
    local fx fy fw fh bx by bw bh ux uy r
    box FIND; fx=$PX; fy=$PY; fw=$PW; box BACK; bx=$PX; by=$PY; box PV; r=$(awk '$1=="WIN" && $2=="browser" {print $3+$5; exit}' "$DK_DUMP")
    (( fy - by <= 3 && by - fy <= 3 )) && (( r - fx - fw >= 0 && r - fx - fw <= 12 )) && pass "$1: FIND at the top right ($fx + $fw of $r)" || { fail "$1: FIND at $fx $fy + $fw, the row at $by, the panel ends at $r"; screenshot "bi-find"; }
    box MK; bw=$PX; bh=$PW; (( bw + bh <= fx || PY >= fy + 15 )) && pass "$1: NEW FOLDER is clear of it" || fail "$1: NEW FOLDER $bw + $bh $PY, FIND $fx $fy"
}
top_row "as it opens"
box BACK; BX=$PX; BW=$PW; box FWD; FX2=$PX; FW2=$PW; box UP; (( FX2 - BX - BW <= 2 && PX - FX2 - FW2 <= 2 && PX > FX2 )) && pass "< > and the arrow up side by side" || fail "BACK $BX+$BW FWD $FX2+$FW2 UP $PX"
HS=""; for i in BACK FWD UP CR MK FIND VIEW_0 VIEW_1 VIEW_2 S_0 S_1 S_2 S_3; do box $i; HS+="$i=$PH "; done # ("should all be the same height buttons")
[[ "$(tr ' ' '\n' <<< "$HS" | sed -n 's/.*=//p' | sort -u | wc -l)" == 1 ]] && pass "all of one height: $HS" || fail "not of one height: $HS"
fw_click UP; fw_is FLWP "$D" "UP goes up"; fw_click BACK
draw_quit; draw_settle; up "--option BROWSER_WIDTH=700"; fw_open "again, wide"; top_row "wide"; screenshot "bi-wide"
[[ "$(row pic1.png)" == "$H3" || "$(row pic1.png)" == "$H1" ]] && pass "the size is kept over a restart ($(row pic1.png))" || fail "after a restart: $(row pic1.png), were $H1 / $H3"
[[ "$(place)" == "$L1" ]] && pass "the places' too" || fail "the places: $(place), were $L1"
FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.flw"; key ctrl+o; fw_open "OPEN"; O1=$(place); big "$O1" "$O0" 1.8 && pass "OPEN: the same size ($O0 -> $O1)" || fail "OPEN: places $O0 -> $O1"
screenshot "bi-open"; key Escape; key Escape; wait_for 0.4 "closed"
draw_quit; draw_settle; fw_home_end; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"; unset DRAW_DATA_DIR
rm -rf "$D"
