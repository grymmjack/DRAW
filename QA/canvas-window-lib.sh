#!/bin/bash
# canvas-window-lib.sh - helpers for the small windows that show their result on the canvas
# (GUI/CANVAS-WINDOW: CRT EFFECT, STROKE SELECTION, RESIZE IMAGE WITH CONTENT, BLEND LAST EFFECT).
# Needs  # QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt ; sources fx-window-lib.sh (fx_is, fx_doc, fx_own_data).
#   cw_open WORDS KIND   from the command palette, waits for the window (CRT STROKE SIZE BLEND)
#   cw_wait 1|0          until it is open / gone       cw_read   the dump -> CW, CW_ON, CW_KIND
#   cw_v NAME            a value                       cw_box ID -> BX BY BW BH
#   cw_click ID          a click in its middle         cw_type ID TEXT   typed into its box, Tab
source "$DRAW_ROOT/QA/fx-window-lib.sh"
CW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.cvw"
cw_read() {
    local i t2
    for i in 1 2 3 4 5 6 7 8; do
        CW="$(tr -d '\r' < "$CW_DUMPF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$CW_DUMPF" 2>/dev/null)"
        [[ "$CW" == "$t2" && -n "$CW" ]] && break
    done
    read -r _ CW_ON CW_KIND <<< "$(head -1 <<< "$CW")"
}
cw_wait() { local i; for i in $(seq 1 25); do cw_read; [[ "$CW_ON" == "$1" ]] && return 0; sleep 0.15; done; return 1; }
cw_v() { sed -n "s/^CVWV $1=//p" <<< "$CW"; }
cw_box() { BX=""; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^CVWB $1 " <<< "$CW")"; [[ -n "$BH" ]]; }
cw_open() {
    rm -f "$CW_DUMPF"
    park_mouse; key question; wait_for 0.6 "Command palette"; type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 0.8 "$1"
    cw_wait 1 && [[ "$CW_KIND" == "$2" ]] || { fail "$1: the window did not open [$CW_ON $CW_KIND]"; return 1; }
}
cw_click() { cw_box "$1" || { fail "no $1 in the window"; return 1; }; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "$1"; sleep 0.25; cw_read; }
cw_type() { cw_box "$1" || { fail "no $1 in the window"; return 1; }; click $(( BX + 8 )) $(( BY + BH / 2 )); wait_for 0.2 "in the box"; key ctrl+a; type_text "$2"; key Tab; wait_for 0.4 "$1 = $2"; sleep 0.25; cw_read; }
cw_close() { cw_click "$1"; cw_wait 0 && pass "$1 closes it" || fail "$1: still open"; }
