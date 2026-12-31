#!/usr/bin/env bash
# =============================================================================
# color-my-colors.sh - MY COLORS (GUI/COLOR-WINDOW, MYC_): 16 places, grays at first, one set for
# all of DRAW, in the color window and the COLOR MIXER panel. SAVE and a click, or a right-click,
# puts the color in a place; a click takes it. They and LAST USED are there after a restart.
# (the status bar's message moves the FG swatch: cl_open waits until it is gone)
# Dumps: CLWM (window), CMXY (panel): 1 = SAVE waits, the list; .clw as color-window.sh.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt COLOR_MIXER_VISIBLE=1 COLOR_MIXER_X=560 COLOR_MIXER_Y=30 COLOR_MIXER_MORE=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== MY COLORS ==="
dk_begin; dk_park; dk_settle
CF="$DK_DUMP.clw"; rm -f "$CF"
fg()   { awk '$1=="CMIX" {print $15; exit}' "$DK_DUMP"; }
mine() { tr -d '\r' < "$DK_DUMP" | awk '$1=="CMXY" {print $2, $3; exit}'; } # waits, list
box()  { read -r _ _ BX BY BW BH <<< "$(tr -d '\r' < "$DK_DUMP" | grep -m1 "^CMXB $1 ")"; [[ -n "$BH" ]] || { fail "no $1 in the panel"; return 1; }; }
press() { box "$1" && click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "$1"; dk_settle; }
put()  { press HEX; type_text "$1"; key Return; wait_for 0.3 "HEX $1"; dk_settle; }
place() { box MINE; PX=$(( BX + BW * (2 * $1 - 1) / 32 )); PY=$(( BY + BH / 2 )); } # 1 - 16
nth()  { cut -d' ' -f2 <<< "$(mine)" | cut -d, -f"$1"; }
is()   { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, not $2"; }
cl_v() { local i a b; for i in 1 2 3 4 5 6 7 8; do a="$(tr -d '\r' < "$CF" 2>/dev/null)"; sleep 0.04; b="$(tr -d '\r' < "$CF" 2>/dev/null)"; [[ -n "$a" && "$a" == "$b" ]] && break; done; sed -n "s/^$1 \{0,1\}//p" <<< "$a" | head -1; }
cl_box() { read -r _ BX BY BW BH <<< "$(cl_v "CLWB $1" | sed 's/^/x /')"; [[ -n "$BH" ]] || { fail "no $1 in the window"; return 1; }; }
cl_until() { local i; for i in $(seq 1 40); do [[ "$(cl_v CLW)" == $1* ]] && return 0; sleep 0.1; done; fail "the color window: not $1"; return 1; }
cl_open() { wait_real 3.3; dk_park; dk_settle; read -r _ SX SY _ <<< "$(grep -m1 '^SBSW ' "$DK_DUMP")"; right_click $(( SX + 5 )) $(( SY + 6 )); cl_until 1; }

# ----- the panel -----
is "$(mine)" "0 " "nothing saved yet"
place 16; click $PX $PY; wait_for 0.3 "place 16"; dk_settle; is "$(fg)" FFFFFF "the last place starts white"
place 1; click $PX $PY; wait_for 0.3 "place 1"; dk_settle; is "$(fg)" 000000 "the first starts black"
put E06A20
place 3; right_click $PX $PY; wait_for 0.3 "save"; dk_settle
is "$(nth 3)" E06A20 "a right-click saves the color there"; is "$(nth 4)" 333333 "the next is its gray still"
put 35A0B5; press KEEP
is "$(mine | cut -d' ' -f1)" 1 "SAVE waits for a place"
screenshot "my-colors-save"
place 5; click $PX $PY; wait_for 0.3 "save"; dk_settle
is "$(mine | cut -d' ' -f1) $(nth 5)" "0 35A0B5" "the next click says where"
place 3; click $PX $PY; wait_for 0.3 "take"; dk_settle; is "$(fg)" E06A20 "a click takes it"

# ----- the window has the same -----
cl_open; is "$(cl_v CLWM)" "0 *E06A20*35A0B5*" "the color window has them too"
screenshot "my-colors-window"
cl_box HEX && { click $(( BX + BW / 2 )) $(( BY + BH / 2 )); key ctrl+a; type_text "C8371E"; wait_for 0.3 "typed"; }
cl_box KEEP && click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "SAVE"
is "$(cl_v CLWM)" "1 *" "SAVE waits"
cl_box MINE; click $(( BX + BW * 15 / 32 )) $(( BY + BH / 2 )); wait_for 0.3 "place 8"
is "$(cl_v CLWM)" "0 *,C8371E,888888*" "saved in place 8"
cl_box MINE; right_click $(( BX + BW * 17 / 32 )) $(( BY + BH / 2 )); wait_for 0.3 "place 9"
is "$(cl_v CLW) $(cl_v CLWM)" "1* 0 *,C8371E,C8371E,*" "a right-click saves too, no menu opens"
key Escape; cl_until 0; dk_settle
is "$(fg)" E06A20 "Esc: the foreground stayed"; is "$(nth 8)" C8371E "what was saved stayed too"

# ----- after a restart -----
cl_open; cl_box HEX && { click $(( BX + BW / 2 )) $(( BY + BH / 2 )); key ctrl+a; type_text "123ABC"; wait_for 0.3 "typed"; }
key Return; wait_for 0.3 "Enter"; key Return; cl_until 0
WAS="$(mine)"
draw_quit; grep -q "^LAST_COLORS=123ABC" "$QA_CFG" && pass "LAST USED is in the config" || fail "config: $(grep '^LAST_COLORS' "$QA_CFG")"
rm -f "$DK_DUMP" "$CF"; draw_launch 15; dk_begin; dk_settle
is "$(mine)" "$WAS" "MY COLORS after a restart"
box LAST && click $(( BX + 4 )) $(( BY + BH / 2 )); wait_for 0.3 "LAST USED"; dk_settle
is "$(fg)" 123ABC "LAST USED after a restart"
assert_no_crash
info "=== MY COLORS: done ==="
