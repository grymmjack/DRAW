#!/bin/bash
# =============================================================================
# settings-frame-ok.sh - QA test: SETTINGS' OK button saves and closes (GUI/SETTINGS SETFR_;
# the rest of its frame: settings-frame.sh)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== SETTINGS: OK ==="
su_init GENERAL 0

btn() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^SETBTN $1 " <<< "$S")"; [[ -n "$BH" ]] || { fail "no button $1"; return 1; }; }
mid() { MX=$(( BX + BW / 2 )); MY=$(( BY + BH / 2 )); }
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

su_open; num 66; press OK
up && fail "OK left it open" || pass "OK closes it"
[[ "$(fps)" == 66 ]] && pass "OK: saved" || fail "after OK the config has '$(fps)'"
assert_no_crash
