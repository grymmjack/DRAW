#!/bin/bash
# art-window-lib.sh - helpers for tests of the windows on GUI/ART-WINDOW (IMPORT / EXPORT ANSI ...).
# The test needs  # QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
#   aw_read             the dump -> AW (text), AW_ID, AW_ON (1 = open), AW_OK (1 = its OK), AW_ZOOM, AW_SPLIT, AW_PLAY, AW_SPAN
#   aw_wait ID          until window ID is open (fails after 6 s)
#   aw_v NAME           a value              aw_s N    summary line N      aw_err    what is wrong
#   aw_box ID           -> BX BY BW BH; fails when it is not there
#   aw_click ID [LABEL] a click in its middle, waited for
#   aw_type NAME TEXT   typed into a box (its text replaced), Tab
#   aw_into ID BODY     the wheel over BODY until ID is inside it
#   aw_shot LABEL       the picture -> SNAP_RESULT
AW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.artw"
aw_read() {
    local i t2
    for i in 1 2 3 4 5 6 7 8; do # (until two reads agree: DRAW may be writing it)
        AW="$(tr -d '\r' < "$AW_DUMPF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$AW_DUMPF" 2>/dev/null)"
        [[ "$AW" == "$t2" && -n "$AW" ]] && break
    done
    AW_ON=0; read -r _ AW_ID AW_ON AW_OK AW_ZOOM AW_SPLIT AW_PLAY AW_SPAN <<< "$(head -1 <<< "$AW")"; AW_ON=${AW_ON:-0}
}
aw_wait() { local i; for i in $(seq 1 40); do aw_read; [[ "$AW_ID" == "$1" && "$AW_ON" == 1 ]] && { aw_fits; return 0; }; sleep 0.15; done; fail "$1: its window did not open"; return 1; }
# (said only when it is wrong: a window with a scrollbar round all of it, RECORD A WALKTHROUGH 2026-12-29)
aw_fits() { local o; o=$(sed -n "s/^ARTWO *//p" <<< "$AW"); (( ${o:-0} == 0 )) || fail "$AW_ID: $o px of it do not fit in its window"; }
aw_v() { sed -n "s/^ARTWV $1=//p" <<< "$AW"; }
aw_s() { sed -n "s/^ARTWS $1 //p" <<< "$AW"; }
aw_err() { sed -n "s/^ARTWE //p" <<< "$AW"; }
aw_box() { BX=""; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^ARTWC $1 " <<< "$AW")"; [[ -n "$BX" ]]; }
aw_click() { aw_read; aw_box "$1" || { fail "no $1 in the window"; return 1; }; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "${2:-$1}"; aw_read; }
aw_type() {
    aw_read; aw_box "$1" || { fail "no $1 in the window"; return 1; }
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.2 "in the box"
    key ctrl+a; type_text "$2"; key Tab; wait_for 0.3 "$1 = $2"; aw_read
}
# aw_into ID BODY: rolls the wheel over the scrolling part BODY until ID is inside it
aw_into() {
    local i x y b0 b1
    for (( i = 0; i < 40; i++ )); do
        aw_read; aw_box "$2" || return 1; x=$(( BX + BW / 2 )); b0=$BY; b1=$(( BY + BH ))
        aw_box "$1" || return 1; y=$(( BY + BH / 2 ))
        (( y > b0 + 2 && y < b1 - 2 )) && return 0
        if (( y >= b1 - 2 )); then scroll_down "$x" $(( (b0 + b1) / 2 )); else scroll_up "$x" $(( (b0 + b1) / 2 )); fi; wait_for 0.2 "rolled"
    done; fail "$1 did not come into $2"; return 1
}
aw_shot() { aw_box SHOWN || { fail "no picture in the window"; return 1; }; snap_region "$BX" "$BY" "$BW" "$BH" "$1"; }
aw_cmd() { park_mouse; key question; wait_for 0.8 "palette"; type_text "$1"; wait_for 0.5 "filtered"; key Return; wait_for 0.8 "$1"; }
# aw_open_file DIR: in an open dialog, the one file of DIR
aw_open_file() { key ctrl+l; wait_for 0.4 "the path field"; type_text "$1"; key Return; wait_for 0.8 "in $1"; key Home; wait_for 0.3 "the file"; key Return; wait_for 0.8 "opened"; }
# aw_one FILE: a folder with a copy of FILE alone in it (on the Mac and Windows the files of earlier tests lie beside it)
aw_one() { local d; d="$(mktemp -d /tmp/draw-qa-one-XXXXXX)"; cp "$1" "$d/"; echo "$d"; }
# aw_save_as PATH: in a save dialog
aw_save_as() { local i; for (( i = 0; i < 40; i++ )); do key BackSpace; done; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.2 "$1"; }
