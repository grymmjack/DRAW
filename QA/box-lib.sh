#!/bin/bash
# box-lib.sh - helpers for the small shared boxes (GUI/BOX-WINDOW). Needs DOCK_DUMP=QA/.dock-dump.txt
#   bx_read            the dump -> BXT (text), BX_ON (1 = a box is open), BX_TITLE
#   bx_wait "TITLE"    until a box with that title is open (fails after ~4 s)
#   bx_gone            until none is
#   bx_v BOXH|BOXT|BOXV   the hint, the text (its lines with |), the value
#   bx_click ID        B0 B1 B2 (a question's buttons), VAL OK CANCEL REPLACE
BX_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.box"
bx_read() {
    local i t2
    for i in 1 2 3 4 5 6 7 8; do # (until two reads agree: DRAW may be writing it)
        BXT="$(tr -d '\r' < "$BX_DUMPF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$BX_DUMPF" 2>/dev/null)"
        [[ "$BXT" == "$t2" && -n "$BXT" ]] && break
    done
    BX_ON=0; [[ "$BXT" == "BOX 1 "* ]] && BX_ON=1
    BX_TITLE="$(head -1 <<< "$BXT" | cut -d' ' -f3-)"
}
bx_wait() {
    local i
    for i in $(seq 1 30); do bx_read; [[ "$BX_ON" == 1 && "$BX_TITLE" == $1 ]] && { pass "the box: $BX_TITLE"; return 0; }; sleep 0.1; done
    fail "no box '$1' (dump: $(head -1 <<< "$BXT"))"; screenshot "box-missing"; return 1
}
bx_gone() { local i; for i in $(seq 1 30); do bx_read; [[ "$BX_ON" == 0 ]] && return 0; sleep 0.1; done; fail "$BX_TITLE is still open"; return 1; }
bx_v() { bx_read; sed -n "s/^$1 //p" <<< "$BXT" | head -1; }
bx_click() {
    local x y w h; bx_read
    read -r _ _ x y w h <<< "$(grep -m1 "^BOXC $1 " <<< "$BXT")"
    [[ -n "$x" ]] || { fail "no $1 in the box"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "$1"
}
