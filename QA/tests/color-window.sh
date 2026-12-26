#!/usr/bin/env bash
# =============================================================================
# color-window.sh - the COLOR WINDOW (GUI/COLOR-WINDOW), opened by a right-click on the status
# bar's FG swatch: square, sliders, number boxes, LEVELS, HEX, palette, WAS, cancel / use.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== COLOR WINDOW ==="
dk_begin
CF="$DK_DUMP.clw"; rm -f "$CF"

cl_read() { local i t2; for i in 1 2 3 4 5 6 7 8; do CT="$(tr -d '\r' < "$CF" 2>/dev/null)"; sleep 0.04; t2="$(tr -d '\r' < "$CF" 2>/dev/null)"; [[ "$CT" == "$t2" && -n "$CT" ]] && break; done; }
cl_v() { cl_read; sed -n "s/^$1 \{0,1\}//p" <<< "$CT" | head -1; }
cl_is() { local i v; for i in $(seq 1 14); do v="$(cl_v "$1")"; [[ "$v" == $2 ]] && { pass "$3"; return 0; }; sleep 0.1; done; fail "$3 ($1 is '$v', not '$2')"; screenshot "clw-$1"; return 1; }
cl_box() { cl_read; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^CLWB $1 " <<< "$CT")"; [[ -n "$BH" ]] || { fail "no $1"; return 1; }; }
cl_click() { cl_box "$1" && click $(( BX + BW * ${2:-50} / 100 )) $(( BY + BH * ${3:-50} / 100 )); wait_for 0.3 "$1"; } # ID X% Y%
cl_type() { cl_click "$1"; key ctrl+a; type_text "$2"; wait_for 0.3 "typed $2"; }
cl_open() {
    dk_settle; read -r _ SX SY _ <<< "$(grep -m1 '^SBSW ' "$DK_DUMP")"
    right_click $(( SX + 5 )) $(( SY + 6 ))
    local i; for i in $(seq 1 40); do [[ "$(cl_v CLW)" == 1* ]] && return 0; sleep 0.1; done; fail "no color window"; return 1
}
cl_gone() { local i; for i in $(seq 1 30); do [[ "$(cl_v CLW)" == 0* ]] && return 0; sleep 0.1; done; fail "still open"; return 1; }

cl_open && pass "a right-click on the FG swatch opens it"
OLD="$(cl_v CLWH)"
screenshot "color"

# ----- HEX, the numbers -----
cl_type HEX "FF8142"; cl_is CLWH FF8142 "a hex code"
cl_is CLWN "255 129 66 20 100 63" "the sliders say the same"
cl_type HEX "#3af"; cl_is CLWH 33AAFF "three signs"
cl_type HEX "12zz"; cl_is CLWE "HEX: 3 OR 6*" "a bad code says what it takes"; cl_is CLWH 33AAFF "the color stays"
cl_type N0 "200/2"; cl_is CLWN "100 170 255 *" "a sum in a number box"
cl_type N1 "999"; cl_is CLWE "G: 0 TO 255" "a number too big says so"
key Return; wait_for 0.3 "Enter"; [[ "$(cl_v CLW)" == 1* ]] && pass "Enter waits while it is wrong" || fail "it closed"
cl_click SP_HSV; cl_type HEX "808080"; cl_is CLWN "128 128 128 * 0 50" "gray"
cl_type N5 "100"; cl_is CLWH FFFFFF "V 100: white"

# ----- the square, the tracks, LEVELS -----
cl_click HUE 50 0; cl_click SV 100 0; V="$(cl_v CLWN)"; read -r R G B _ <<< "$V"
(( R > 240 && G < 20 && B < 20 )) && pass "the square's corner: pure red" || fail "corner: $V"
cl_click T2 98; read -r R G B _ <<< "$(cl_v CLWN)"; (( B > 235 )) && pass "the blue track" || fail "blue is $B"
cl_box T2; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"
read -r _ _ B2 _ <<< "$(cl_v CLWN)"; (( B2 == B - 1 )) && pass "the wheel: one step" || fail "blue $B -> $B2"
cl_type HEX "6E90C8"; cl_click LV_2; cl_is CLWH 00FFFF "LEVELS 2: all or nothing"
cl_click LV_0; cl_is CLWH 6E90C8 "LEVELS ALL: the color is back"

# ----- the palette -----
cl_is CLWT "*IS NOT IN YOUR PALETTE. NEAREST*" "it says the nearest"
cl_click NEAR; cl_is CLWT "*OF YOUR PALETTE" "USE THE NEAREST"
cl_box PAL; read -r N W H <<< "$(cl_v CLWP)"; S1=$(( BW / N ))
click $(( BX + S1 * 5 / 2 )) $(( BY + 3 )); cl_is CLWT "*COLOR 2 OF YOUR PALETTE" "a click on the third color"
screenshot "color-palette"
cl_click WAS; cl_is CLWH "$OLD" "WAS: back"
cl_type HEX "123456"; key Escape; cl_gone && pass "Esc closes it"
cl_open; cl_is CLWH "$OLD" "cancelled: the foreground stayed"
cl_type HEX "123456"; cl_click OK; cl_gone
cl_open; cl_is CLWH 123456 "USE IT: the foreground is that"
cl_box LAST && pass "it is under LAST USED"
cl_box PAL; double_click $(( BX + S1 * 7 / 2 )) $(( BY + 3 )); cl_gone && pass "a double-click on a color uses it"
NEW="$(cl_v CLWH)"; [[ "$NEW" != 123456 ]] && pass "that color: $NEW" || fail "still 123456"
dk_settle; read -r _ SX SY _ <<< "$(grep -m1 '^SBSW ' "$DK_DUMP")"
middle_click $(( SX + 5 )) $(( SY + 6 )); for i in $(seq 1 30); do [[ "$(cl_v CLW)" == 1* ]] && break; sleep 0.1; done
[[ "$(cl_v CLW)" == 1* ]] && pass "a middle-click opens it too (not the system's own)" || fail "a middle-click opened nothing"
key Escape; cl_gone
assert_no_crash
