#!/bin/bash
# =============================================================================
# ansi-export.sh - QA test: File > EXPORT ANSI (GUI/ANSI-WINDOWS on GUI/ART-WINDOW; Rick 2026-12-25)
#   1. it opens as wide as the picture (a button, else the box), 8 px a cell
#   2. COLUMNS: the buttons; the tick and a sum typed; 0 is wrong
#   3. 1PX = 1 CELL greys COLUMNS; 8X8 gives twice the rows; the colors change the picture
#   4. the line between the picture and the ANSI is dragged; RESET
#   5. EXPORT writes the file as chosen; UTF-8 writes .utf8ans
# QA-TIMEOUT: 160
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== EXPORT ANSI ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
D="$(mktemp -d /tmp/draw-qa-ansi-XXXXXX)"
canvas_focus b; drag $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 40 )) $(( CANVAS_CY + 20 )); wait_for 0.3 "a stroke"
dk_settle; read -r _ CW CH _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
AUTO=$(( CW / 8 )); rowsof() { python3 -c "print(max(1,int($1*($CH/$CW)*(8/$2)+0.5)))"; }
aw_cmd "export ansi"; aw_wait EXPORT_ANSI || exit 0
screenshot "ansi-export-window"
# --- 1 ---
is "$(aw_s 1)" "$AUTO X $(rowsof $AUTO 16) CELLS, AS WIDE AS THE PICTURE" "as it opens (${CW}x$CH)"
case $AUTO in 40|80|120|132|160) is "$(aw_v COLS)|$(aw_v COLSX)" "$AUTO|0" "its button";; *) is "$(aw_v COLS)|$(aw_v COLSX)|$(aw_v COLSN)" "0|-1|$AUTO" "in the box";; esac
# --- 2 ---
aw_click COLS_120; is "$(aw_s 1)" "120 X $(rowsof 120 16) CELLS*" "120"
aw_click COLSX; is "$(aw_v COLS)|$(aw_v COLSX)|$(aw_v COLSN)" "0|-1|120" "ticked: the buttons are off"
aw_type COLSN "60+4"; is "$(aw_s 1)" "64 X $(rowsof 64 16) CELLS*" "60+4 typed"
aw_type COLSN 0; is "$(aw_err)" "COLUMNS: 1 TO *" "0 is wrong"
aw_click COLS_40; is "$(aw_v COLS)|$(aw_v COLSX)|$(aw_err)" "40|0|" "a button: right again"
# --- 3 ---
aw_click FNT_8; is "$(aw_s 1)" "40 X $(rowsof 40 8) CELLS*" "VGA 8X8"
aw_click CELL_0; is "$(aw_s 1)" "$CW X $(rowsof "$CW" 8) CELLS*" "1PX = 1 CELL"
aw_click COLS_80; is "$(aw_s 1)" "$CW X *" "COLUMNS is greyed then"
aw_click CELL_1; aw_click MODE_0; is "$(aw_s 2)" "PLAYS IN ANY ANSI VIEWER" "16"
aw_click MODE_1; is "$(aw_v MODE) $(aw_s 2)" "1 *ICE*" "ICE"
aw_click MODE_3; is "$(aw_s 2)" "*24-BIT*" "24-BIT"
# --- 4 ---
is "$AW_SPLIT" 50 "the line is in the middle"
aw_box SHOWN; drag $(( BX + BW / 2 )) $(( BY + BH / 2 )) $(( BX + BW / 4 )) $(( BY + BH / 2 )); wait_for 0.3 "dragged"; aw_read
(( AW_SPLIT > 20 && AW_SPLIT < 30 )) && pass "the line dragged: $AW_SPLIT %" || fail "line at $AW_SPLIT"
screenshot "ansi-export-line"
aw_click RESET; is "$(aw_v CELL) $(aw_v FNT) $(aw_v ENC) $AW_SPLIT" "1 16 DOS 50" "RESET"
# --- 5 ---
aw_click COLS_40; aw_click MODE_3; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$D/out.ans"
python3 - "$D/out.ans" > "$D/r" 2>&1 <<'PY'
import sys
b = open(sys.argv[1], 'rb').read(); i = b.rfind(b'SAUCE00')
print(int.from_bytes(b[i + 96:i + 98], 'little') if i > 0 else 'no sauce', '24bit' if b';2;' in b else 'no 24bit')
PY
is "$(cat "$D/r")" "40 24bit" "out.ans: 40 columns, every color"
aw_cmd "export ansi"; aw_wait EXPORT_ANSI && { aw_click ENC_UTF8; is "$(aw_v ENC)" UTF8 "UTF-8"; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$D/out.utf8ans"; [[ -s "$D/out.utf8ans" ]] && pass "out.utf8ans written" || fail "no out.utf8ans"; }
aw_cmd "export ansi"; aw_wait EXPORT_ANSI && { is "$(aw_v ENC)" UTF8 "it opens as it was used"; key Escape; wait_for 0.4 "Esc"; aw_read; is "$AW_ON" 0 "Esc closes it"; }
assert_no_crash
rm -rf -- "${D:?}"
