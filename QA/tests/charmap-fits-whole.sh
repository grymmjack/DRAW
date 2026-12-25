#!/bin/bash
# =============================================================================
# charmap-fits-whole.sh - QA test: beside a TEXTMODE layer the character map shows whole, without a
#   scroll bar, whenever its rows fit the panel: the big zoomed character under it takes only the
#   room that is left (CHARMAP_zoom_h%). Looked at at every zoom of the map (Ctrl+wheel).
# Dump: CMAP scrollY maxY rows cellH rowStep gridY panelY2 pageH hover; CMZ code x y scale; CMAPV x y w h
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=TRUE CHARMAP_ZOOM_LEVEL=0.5
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the character map shows whole when it fits ==="
settle() { wait_for 0.6 "$1"; dk_park; dk_settle; }
dk_begin
key t; settle "text tool"
read -r _ _ x y w <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); settle "TEXTMODE on"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle "an ANSI layer"
FIT=0; SCR=0; TIGHT=0
for i in 1 2 3 4 5 6 7 8; do
    read -r _ SY MAXY ROWS CH STEP GY PY2 PH _ <<< "$(grep -m1 '^CMAP ' "$DK_DUMP")"
    ROOM=$(( PY2 - PH - GY )); NEED=$(( ROWS * STEP - (STEP - CH) ))
    if (( NEED <= ROOM )); then
        FIT=$(( FIT + 1 )); (( ROOM - NEED < 134 )) && TIGHT=$(( TIGHT + 1 ))
        (( MAXY == 0 )) && pass "zoom step $i: $ROWS rows need $NEED of $ROOM: whole" || { fail "zoom step $i: $ROWS rows need $NEED of $ROOM, yet it scrolls ($MAXY)"; screenshot "charmap-scrolls-$i"; }
    else SCR=$(( SCR + 1 )); (( MAXY > 0 )) && pass "zoom step $i: $NEED of $ROOM: it scrolls" || fail "zoom step $i: $NEED of $ROOM and no scrolling"; fi
    screenshot "charmap-fits-$i"
    read -r _ X Y W H _ <<< "$(grep -m1 '^CMAPV ' "$DK_DUMP")"; [[ -n "$H" ]] || read -r _ _ _ X Y W H _ <<< "$(grep -m1 '^P charmap ' "$DK_DUMP")"
    ctrl_scroll_up $(( X + W / 2 )) $(( Y + H / 2 )) 1; settle "a step in"
done
(( FIT > 0 && SCR > 0 && TIGHT > 0 )) && pass "seen: whole ($FIT, of them $TIGHT where the big character used to take the room), scrolling ($SCR)" || fail "whole $FIT, tight $TIGHT, scrolling $SCR"
assert_no_crash
