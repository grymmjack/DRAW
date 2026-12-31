#!/bin/bash
# =============================================================================
# settings-frame.sh - QA test: the tabs and the foot of SETTINGS are one UX form
# (GUI/SETTINGS SETFR_)
#   - every tab opens its page with a click; the foot says what is under the mouse
#   - a press that began on the page and ends on a tab does not switch
#   - CANCEL closes and drops the changes
#   - RESET ALL TO DEFAULT changes the copy only: CANCEL keeps the old values
#   - APPLY saves and the window stays (last: it drops the DISPLAY_SCALE the runs pin, so the
#     window can take another size and clicks would miss); OK: settings-frame-ok.sh
# Dump: <dump>.settings (SETTAB n x y w h, SETBTN name x y w h, SETHINT text).
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== SETTINGS: its tabs and its foot ==="
su_init GENERAL 0

btn() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^SETBTN $1 " <<< "$S")"; [[ -n "$BH" ]] || { fail "no button $1"; return 1; }; }
mid() { MX=$(( BX + BW / 2 )); MY=$(( BY + BH / 2 )); }
tabm() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^SETTAB $1 " <<< "$S")"; mid; }
hint() { grep -m1 '^SETHINT' <<< "$S" | cut -d' ' -f2-; }
up() { [[ "$(su_dlg)" == "DLG 1"* ]]; }
press() { btn "$1" || return; mid; click $MX $MY; wait_for 1.2 "$1"; }
num() { # TEXT: into FPS LIMIT's number box (the slider is c_, the box p_)
    local i hx hy
    read -r hx hy <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 24 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
    for i in $(seq 1 40); do su_box p_FPS_LIMIT && break; su_wheel down "$hx" "$hy"; done
    su_click $(( BX + 8 )) $(( BY + BH / 2 )); key ctrl+a; key BackSpace; type_text "$1"; key Tab; wait_for 0.6 "typed"
    rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 )) $(( BY + 3 ))
    [[ "$(su_v FPS_LIMIT)" == "$1" ]] || fail "typed $1: the box has '$(su_v FPS_LIMIT)'"
}
fps() { cfgv FPS_LIMIT; }

su_open; up && pass "SETTINGS is open" || fail "SETTINGS did not open"
screenshot "settings-frame"
# --- the tabs ---
OK=0; for t in $(seq 14 -1 0); do tabm $t; su_click $MX $MY; [[ "$SU_TAB" == "$t" ]] && OK=$(( OK + 1 )) || fail "tab $t: '$SU_TAB'"; done
[[ $OK == 15 ]] && pass "all 15 tabs open with a click"
# --- the hints ---
btn APPLY; mid; hover $MX $MY; wait_for 0.3 "hover"; su_again $MX $MY
[[ "$(hint)" == *"THIS WINDOW STAYS"* ]] && pass "over APPLY: $(hint)" || fail "over APPLY the foot says '$(hint)'"
btn RESET; mid; hover $MX $MY; wait_for 0.3 "hover"; su_again $MX $MY
[[ "$(hint)" == *"UNTIL OK"* ]] && pass "over RESET ALL: $(hint)" || fail "over RESET ALL the foot says '$(hint)'"
# --- a drag from the page onto a tab ---
read -r X Y <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 4 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
tabm 3; drag $X $Y $MX $MY; wait_for 0.5 "dragged"; su_again $MX $MY
[[ "$SU_TAB" == 0 ]] && pass "a press that began on the page does not switch the tab" || fail "dragged from the page: tab '$SU_TAB'"
# --- CANCEL ---
WAS="$(fps)"; num 77; press CANCEL
up && fail "CANCEL left it open" || pass "CANCEL closes it"
[[ "$(fps)" == "$WAS" ]] && pass "CANCEL: 77 is dropped ($WAS)" || fail "after CANCEL the config has '$(fps)', not '$WAS'"
# --- RESET ALL, CANCEL ---
su_open; num 78; press RESET; rm -f "$SU_DUMPF.settings"; su_again $(( TX + 2 )) $(( TY + 2 ))
V="$(su_v FPS_LIMIT)"; [[ -n "$V" && "$V" != 78 ]] && pass "RESET ALL TO DEFAULT: FPS LIMIT is $V" || fail "after RESET ALL: '$V'"
press CANCEL; up && fail "CANCEL after RESET ALL left it open"; [[ "$(fps)" == "$WAS" ]] && pass "... and CANCEL keeps $WAS" || fail "RESET then CANCEL: '$(fps)'"
# --- APPLY ---
su_open; num 79; press APPLY
up && pass "APPLY: the window stays" || fail "APPLY closed it"
[[ "$(fps)" == 79 ]] && pass "APPLY: saved" || fail "after APPLY the config has '$(fps)'"
for i in 1 2 3; do key Escape; wait_real 0.8 "Esc"; up || break; done   # (a window taking its new size drops the keys of that moment)
up && fail "Esc left it open" || pass "Esc closes it"
assert_no_crash
