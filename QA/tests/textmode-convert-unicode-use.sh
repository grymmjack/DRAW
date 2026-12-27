#!/bin/bash
# =============================================================================
# textmode-convert-unicode-use.sh - QA test: CONVERT TO UNICODE's CHARACTERS grid and BLOCKS sliders
#   (Rick 2026-12-27: "i would like the same option for unicode letters, and blocks like we are adding for petscii")
#   HALF: its three characters have sliders right away. OCTANT: too many, until some are picked in the grid.
#   LETTERS: a page at a time in the grid; one character clicked on a page not in use = that one alone.
#   0% / 100%, on / off, a preset keeps pages, picks and uses.
# Dumps: TCPU key use on locked cells (key = 256 + way x 256 + pattern, letters 1280 + page x 256 + place), TCM tab picked
# QA-LAUNCH: self
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== CONVERT TO UNICODE: which characters, and how much of each ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "uuse-fail"; }; }
TC_DIR="/tmp/draw-qa-tuu-$$"; mkdir -p "$TC_DIR/data"
OLD_XDG="${XDG_DATA_HOME-__unset__}"; export XDG_DATA_HOME="$TC_DIR/data" DRAW_DATA_DIR="$(native_path "$TC_DIR/data/DRAW")"
PDIR="$TC_DIR/data/DRAW/CONVERT-PRESETS/UNICODE"
magick -size 320x192 gradient:'#F0E060'-'#101040' -swirl 90 "PNG32:$TC_DIR/pic.png" || { fail "magick could not make the picture"; exit 0; }
pu() { grep -m1 "^TCPU $1 " "$TC_F" | cut -d' ' -f3-; }      # KEY: use on locked cells
rows() { grep -c '^TCPU ' "$TC_F"; }
picked() { grep -m1 '^TCM ' "$TC_F" | cut -d' ' -f3; }
pick() { # PLACE 0-255: a click on it in the CHARACTERS grid
    local gx gy gw gh; tc_show PK:GRID; read -r _ gx gy gw gh <<< "$(grep -m1 '^TCG ' "$TC_F")"
    click $(( gx + ($1 % 16) * gw + gw / 2 )) $(( gy + ($1 / 16) * gh + gh / 2 )); wait_for 0.4 "character $1"; dk_park; wait_for 0.3 "taken"
}
use() { tc_click "V:PU$1"; key ctrl+a; type_text "$2"; key Return; wait_for 0.8 "$1 at $2%"; }
draw_quit; draw_settle; rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="$TC_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "picture loaded"; dk_begin
vx_cmd "Convert to UNICODE"; for i in $(seq 1 30); do [[ "$(tcd)" == 1* ]] && break; sleep 0.1; done
N=$(tcd | awk '{print $4 * $5}')

info "--- blocks ---"
tc_click W:1; is "$(rows)" 0 "OCTANT, all 255: no rows"; screenshot "uuse-octant"
tc_click U:0; is "$(rows)" 3 "HALF: a row for each of its three"
use 257 100; is "$(pu 257)" "100 1 0 $N" "the upper half at 100%: every cell"; screenshot "uuse-half"
tc_click BRESET; is "$(pu 257 | cut -d' ' -f1-2)" "50 1" "RESET"
tc_click U:3; tc_click W:2; is "$(picked)" 255 "OCTANT's grid: 255"; screenshot "uuse-grid"
tc_click PK:NONE; pick 15; pick 240; pick 51; is "$(picked)" 3 "three picked"; tc_click W:1; is "$(rows)" 3 "three rows"
is $(( $(pu 1039 | cut -d' ' -f4) + $(pu 1264 | cut -d' ' -f4) + $(pu 1075 | cut -d' ' -f4) )) "$N" "only those three are drawn"
use 1075 0; is "$(pu 1075)" "0 1 0 0" "0%: in no cell"
tc_click PB:1264; is "$(pu 1264 | cut -d' ' -f2,4) $(pu 1039 | cut -d' ' -f4)" "0 0 $N" "one unticked: the last one has every cell"
tc_click P:SAVEAS; bx_wait "SAVE UNICODE PRESET"; key ctrl+a; type_text "Pieces"; key Return Return; bx_gone; wait_for 0.8 "saved"
is "$(grep -c '^CHARS=\|^USES=51:0$' "$PDIR/Pieces.tcp" 2>/dev/null)" 2 "the preset has what is picked and the uses"

info "--- letters ---"
tc_click U:5; is "$(rows)" 0 "LETTERS, two whole pages: no rows"
tc_click W:2; tc_click PGS:13; screenshot "uuse-page13"; tc_click PK:NONE; is "$(picked) $(grep -m1 '^TCY ' "$TC_F" | cut -d' ' -f6-)" "0 1" "NONE on a page: it is not in use"
tc_click PGS:1; tc_click PK:NONE; pick 79; pick 88; is "$(picked) $(grep -m1 '^TCY ' "$TC_F" | cut -d' ' -f6-)" "2 1" "O and X clicked on LATIN: those two alone"; screenshot "uuse-page1"
tc_click W:1; is "$(rows)" 2 "two rows"; is "$(pu 1615 | cut -d' ' -f1-3)" "50 1 0" "O"; screenshot "uuse-letters"
use 1615 100; is "$(pu 1624 | cut -d' ' -f4)" 0 "O at 100%: no X"
use 1615 50; use 1624 80; tc_click P:SAVEAS; bx_wait "SAVE UNICODE PRESET"; key ctrl+a; type_text "OX"; key Return Return; bx_gone; wait_for 0.8 "saved"
is "$(grep -c '^PAGES=1$\|^CHARS1=\|^USES=344:80$' "$PDIR/OX.tcp" 2>/dev/null)" 3 "the preset: its page, what is picked on it, the uses"
tc_click RESET; is "$(rows)" 0 "RESET: OCTANT, all of it"
tc_click P:NEXT; for i in 1 2 3 4 5 6; do grep -q '^TCP 0 |OX' "$TC_F" && break; tc_click P:NEXT; done
is "$(rows) $(pu 1624 | cut -d' ' -f1-2)" "2 80 1" "the preset again: its rows"
tc_click P:NEXT; for i in 1 2 3 4 5 6; do grep -q '^TCP 0 |Pieces' "$TC_F" && break; tc_click P:NEXT; done
is "$(rows) $(pu 1075 | cut -d' ' -f1-2)" "2 0 1" "the other one: OCTANT, two picked"
screenshot "uuse-end"; key Escape; wait_for 0.6 "closed"
assert_no_crash
draw_quit; draw_settle
if [[ "$OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$OLD_XDG"; fi
unset DRAW_DATA_DIR; rm -rf "${TC_DIR:?}"; vx_done
