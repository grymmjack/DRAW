#!/bin/bash
# =============================================================================
# textmode-convert-petscii-use.sh - QA test: CONVERT TO PETSCII's BLOCKS tab (Rick 2026-12-27:
#   "when i have custom characters selected besides ALL that i can have the blocks tab back and have
#   percentage sliders") and the size line at the bottom right, for every kind.
#   With every character in, BLOCKS says to pick some. With 81 and 87 picked it has a row for each:
#   0% = in no cell, 50% = as before, 100% = in every cell; on / off, lock, RESET, UNLOCK ALL; a preset
#   keeps the uses, a locked character keeps its own.
# Dumps: TCPU code use on locked cells, TCI |cells|size
# QA-LAUNCH: self
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== CONVERT TO PETSCII: how much each character is used ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "use-fail"; }; }
TC_DIR="/tmp/draw-qa-tcu-$$"; mkdir -p "$TC_DIR/data"
OLD_XDG="${XDG_DATA_HOME-__unset__}"; export XDG_DATA_HOME="$TC_DIR/data" DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
PDIR="$TC_DIR/data/DRAW/CONVERT-PRESETS/PETSCII"
magick -size 320x192 gradient:'#F0E060'-'#101040' "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }
pu() { grep -m1 "^TCPU $1 " "$TC_F" | cut -d' ' -f3-; }      # CODE: use on locked cells
info2() { sed -n 's/^TCI |[^|]*|//p' "$TC_F"; }
rows() { grep -c '^TCPU ' "$TC_F"; }
pick() { # CODE: a click on it in the CHARACTERS grid
    local gx gy gw gh; tc_show PK:GRID; read -r _ gx gy gw gh <<< "$(grep -m1 '^TCG ' "$TC_F")"
    click $(( gx + ($1 % 16) * gw + gw / 2 )) $(( gy + ($1 / 16) * gh + gh / 2 )); wait_for 0.4 "character $1"; dk_park; wait_for 0.3 "taken"
}
use() { tc_click "V:PU$1"; key ctrl+a; type_text "$2"; key Return; wait_for 0.8 "$1 at $2%"; }
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"; dk_begin
vx_cmd "Convert to PETSCII"; for i in $(seq 1 30); do [[ "$(tcd)" == 1* ]] && break; sleep 0.1; done

info "--- the size line ---"
is "$(info2)" "320 X 192 PX (AREA 61,440 PX)" "PETSCII"
key Tab; wait_for 0.8 "UNICODE"; is "$(tcd | cut -d' ' -f3) $(info2)" "3 320 X 192 PX (AREA 61,440 PX)" "UNICODE"
key Tab; key Tab; key Tab; wait_for 0.8 "ANSI, past VT-52 and ATASCII"; tc_click G:80X25; is "$(tcd | cut -d' ' -f3) $(info2)" "0 640 X 400 PX (AREA 256,000 PX)" "ANSI, 80 X 25"
tc_click NINE; is "$(info2)" "720 X 400 PX (AREA 288,000 PX)" "9PX"; tc_click NINE
key Tab; wait_for 0.8 "ASCII"; is "$(tcd | cut -d' ' -f3) $(info2)" "1 *PX (AREA *PX)" "ASCII"; key Tab; wait_for 0.8 "PETSCII"

info "--- BLOCKS ---"
tc_click W:1; is "$(rows) $(grep -m1 '^TCM ' "$TC_F" | cut -d' ' -f2)" "0 1" "every character in: no rows, the tab opens"; screenshot "use-none"
tc_click W:2; tc_click PK:NONE; pick 81; pick 87; tc_click W:1
is "$(rows)" 2 "81 and 87 picked: two rows"; is "$(pu 81 | cut -d' ' -f1-3)" "50 1 0" "81 at 50%, on"
N=$(tcd | awk '{print $4 * $5}'); A=$(pu 81 | cut -d' ' -f4); B=$(pu 87 | cut -d' ' -f4)
is $(( A + B )) "$N" "they have all the cells ($A + $B)"; screenshot "use-two"
use 81 0; is "$(pu 81)" "0 1 0 0" "0%: in no cell"
use 81 100; is "$(pu 81)" "100 1 0 $N" "100%: in every cell"
use 81 75; H=$(pu 81 | cut -d' ' -f4); W=$(( (A + N) / 2 )); (( H >= W - 5 && H <= W + 5 )) && pass "75%: half way ($H of $N)" || fail "75%: $H cells, wanted about $W"
tc_click BRESET; is "$(pu 81)" "50 1 0 $A" "RESET: as before"
read -r mx my <<< "$(tc_mid S:PU87)"; scroll_up "$mx" "$my"; wait_for 0.6 "the wheel"; is "$(pu 87 | cut -d' ' -f1)" 55 "the wheel: 55%"
tc_click PB:87; is "$(pu 87 | cut -d' ' -f2) $(pu 81 | cut -d' ' -f4) $(rows)" "0 $N 2" "87 unticked: 81 has every cell, the row stays"
tc_click PB:87; is "$(pu 87 | cut -d' ' -f1-2)" "55 1" "and back"

info "--- a preset, a lock ---"
use 81 30; tc_click P:SAVEAS; bx_wait "SAVE PETSCII PRESET"; key ctrl+a; type_text "Dots"; key Return Return; bx_gone; wait_for 0.8 "saved"
is "$(grep '^USES=' "$PDIR/Dots.tcp" 2>/dev/null)" "USES=81:30 87:55" "the preset has the uses"
tc_click RESET; is "$(rows)" 0 "RESET: every character, no rows"
tc_click P:NEXT; for i in $(seq 1 40); do grep -q '^TCP 0 |Dots' "$TC_F" && break; tc_click P:NEXT; done
is "$(pu 81 | cut -d' ' -f1) $(pu 87 | cut -d' ' -f1)" "30 55" "the preset loaded: its rows and uses"
use 81 90; tc_click LKP:81; is "$(pu 81 | cut -d' ' -f1-3)" "90 1 1" "81 locked at 90%"
tc_click P:NEXT; tc_click P:PREV; is "$(pu 81 | cut -d' ' -f1) $(pu 87 | cut -d' ' -f1)" "90 55" "the preset again: 81 keeps 90%, 87 is the preset's"
tc_click LK:NONE; is "$(pu 81 | cut -d' ' -f3)" 0 "UNLOCK ALL"
screenshot "use-end"; key Escape; wait_for 0.6 "closed"
assert_no_crash
draw_quit; draw_settle
if [[ "$OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_XDG"; fi
unset DRAW_DATA_DIR; rm -rf "${TC_DIR:?}"; vx_done
