#!/bin/bash
# =============================================================================
# style-map-lib.sh - helpers for the tests of the STYLE MAP (GUI/STYLE-MAP; dump <dump>.smap):
#   sm_open                by the command palette
#   sm_v KEY               a line's rest: SMAPT theme, SMAPC its changes, SMAPN name, SMAPS line, SMAPL looks
#   sm_st                  "part lev view sel pick undo"
#   sm_box ID / sm_part NAME / sm_piece SLOT   BX BY BW BH (viewport px)
#   sm_click ID            a control's middle; sm_page COLORS|CONTROLS|PICTURES|LOOKS; sm_lev 0|1|2
#   sm_slide ID STEPS      Right (or Left, below 0) that often on a slider
#   sm_col NAME            "#rrggbb WHOSE" of a color's row
#   sm_changes WANT LABEL  the theme's changes, waited for
# Source it after dock-lib.sh.
# =============================================================================
sm_v()   { tr -d '\r' < "$DK_DUMP.smap" 2>/dev/null | sed -n "s/^$1 \{0,1\}//p" | head -1; }
sm_st()  { sm_v SMAP | cut -d' ' -f2-; }
sm_until() { local i; for i in $(seq 1 50); do [[ "$(sm_v "$1")" == $2 ]] && return 0; sleep 0.1; done; return 1; }
sm_is()  { sm_until "$1" "$2" && pass "$3 ($(sm_v "$1"))" || fail "$3: $1 is '$(sm_v "$1")', not '$2'"; }
sm_open() { park_mouse; key question; wait_for 0.6 "palette"; type_text "style map"; wait_for 0.4 "filter"; key Return; sm_until SMAP '1 *' || { fail "the STYLE MAP does not open"; return 1; }; wait_for 0.8 "the map"; }
sm_box() { read -r _ BX BY BW BH <<< "$(sm_v "SMAPB $1" | sed 's/^ *//; s/^/x /')"; [[ -n "$BH" ]]; }
sm_part() { read -r _ BX BY BW BH <<< "$(sm_v "SMAPR $1" | sed 's/^ *//; s/^/x /')"; [[ -n "$BH" ]]; }
sm_piece() { read -r _ BX BY BW BH <<< "$(sm_v "SMAPE E_$1" | sed 's/^ *//; s/^/x /')"; [[ -n "$BH" ]]; }
sm_mid() { click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "$1"; }
sm_click() { sm_box "$1" && sm_mid "$1" || fail "the map has no $1"; }
sm_page() { case "$1" in COLORS) sm_click TAB_1;; CONTROLS) sm_click TAB_2;; PICTURES) sm_click TAB_3;; LOOKS) sm_click TAB_4;; esac; }
sm_lev() { sm_click "LEV_$1"; }
sm_slide() { # (to the click's place first, then to 0 by a middle-click, then the keys)
    sm_box "$1" || { fail "the map has no slider $1"; return 1; }
    middle_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "0"
    click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "the slider"
    local i k=Right n=$2; (( n < 0 )) && { k=Left; n=$(( -n )); }
    for (( i = 0; i < n; i++ )); do key $k; done; wait_for 0.8 "moved"
}
sm_col() { sm_v "SMAPV $1"; }
sm_changes() { sm_is SMAPC "$1" "$2"; }
