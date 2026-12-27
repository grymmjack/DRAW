#!/bin/bash
# =============================================================================
# rename-caret.sh - QA test: the caret of an input box (RENAME LAYER; QB64_GJ_LIB TEXT_INPUT in
#   MSG_BOX): it blinks while nothing is pressed, and is on right after every key. It was drawn only
#   when a key came in, in whichever half of its blink that key met: often gone while typing.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the caret of an input box ==="
dk_begin
key ctrl+shift+n; wait_for 0.5 "new layer"; dk_park; dk_settle; dk_p layers
double_click $(( P_X + P_W / 2 )) $(( P_Y + 16 + 10 )); wait_real 0.6 "RENAME open"
dk_park; key End; screenshot "rename-caret"
RC_X=$(( CANVAS_CX - 190 )); RC_Y=$(( CANVAS_CY - 60 ))
shot() { QA_SNAP_NOW=1 snap_region $RC_X $RC_Y 380 120 "$1"; RC_S="$SNAP_RESULT"; RC_H="$(magick "$RC_S" -alpha off rgb:- | md5sum | cut -c1-12)"; }
# 1: hands off: exactly two pictures, on and off
declare -A SEEN=(); for i in {1..10}; do shot "rc-idle-$i"; SEEN[$RC_H]=1; sleep 0.13; done
[[ ${#SEEN[@]} -eq 2 ]] && pass "left alone, the caret blinks" || fail "left alone: ${#SEEN[@]} different pictures, wanted 2 (on / off)"
# 2: right after a key it is on, whenever in the blink the key comes; the off picture follows. It stays on
#    for 0.7 s: a picture that is not finished by then ([macOS] a screenshot takes ~0.5 s) says nothing
ms() { local t=${EPOCHREALTIME/[.,]/}; echo $(( t / 1000 )); }
JUDGED=0
for i in 1 2 3 4 5 6; do
    sleep "0.$(( 30 + i * 9 ))"; T0=$(ms); key BackSpace; T1=$(ms); sleep 0.15; shot "rc-key-$i"; T2=$(ms); ON="$RC_S"; H="$RC_H"
    info "BackSpace $i: the key took $(( T1 - T0 )) ms, the picture was done $(( T2 - T0 )) ms after it"
    (( T2 - T0 < 680 )) || continue
    JUDGED=$(( JUDGED + 1 ))
    for j in {1..9}; do sleep 0.1; shot "rc-off-$i"; [[ "$RC_H" != "$H" ]] && break; done
    if [[ "$RC_H" == "$H" ]]; then fail "BackSpace $i: the caret stands still"; continue; fi
    L="$(magick "$ON" "$RC_S" -alpha off -format '%[fx:mean*100000] ' info:)"
    awk -v l="$L" 'BEGIN {split(l, a, " "); exit !(a[1] > a[2])}' && pass "BackSpace $i: the caret is on, then blinks" || { fail "BackSpace $i: the caret is off right after the key ($L)"; screenshot "rename-caret-off"; }
done
(( JUDGED )) || skip "screenshots are too slow here to see the caret right after a key"
key Escape; wait_for 0.4 "closed"
assert_no_crash
