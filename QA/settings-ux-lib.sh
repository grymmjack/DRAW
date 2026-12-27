#!/bin/bash
# =============================================================================
# settings-ux-lib.sh — helpers for the tests of Settings tabs drawn from markup
# (ASSETS/UI/settings-<page>.html + GUI/SETTINGS-UX). Source it, then:
#   su_init PAGE TAB_N     PAGE as the dump names it (SETUXV <PAGE> KEY=value), the tab's index
#   su_open                Settings (Ctrl+,) and a click on the tab's SETTAB box -> SU_TAB
#   su_v KEY               the Settings copy's value of KEY (from the last read dump)
#   su_box KEY             BX BY BW BH of KEY's control / button (only when wholly in view)
#   su_show KEY [up]       wheel the tab (over its labels' column) until KEY's box is in view
#   su_click X Y / su_wheel up|down X Y / su_middle X Y   act, then read the dump again
#   su_type KEY TEXT       click KEY's field, type TEXT, Tab away (waits until the value is TEXT)
#   su_wheel_middle KEY up|down WANT_AFTER_WHEEL WANT_AFTER_MIDDLE LABEL   both, with pass / fail
#   su_dlg                 the .dialog dump ("DLG 1 ..." while a dialog is up)
#   cfgv KEY / cfg_has RE  the config file (DRAW writes it CRLF)
# A test starting DRAW itself (QA-LAUNCH: self) begins from the config the run primed, not
# always the factory one: read start values with cfgv, never hard-code them.
# =============================================================================

SU_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
SU_PAGE=""; SU_TAB_N=0

su_init() { SU_PAGE="$1"; SU_TAB_N="$2"; }
su_read() { # the .settings dump -> S, SU_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (read until two reads agree: DRAW may be writing the file again mid-read)
        S="$(tr -d '\r' < "$SU_DUMPF.settings" 2>/dev/null)"; sleep 0.05
        S2="$(tr -d '\r' < "$SU_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ SU_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
su_v() { grep -m1 "^SETUXV $SU_PAGE $1=" <<< "$S" | sed 's/^[^=]*=//'; }
su_box() {
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
su_again() { # X Y: hover there, the dump again
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT="^SETUXV $SU_PAGE " su_read
}
su_click() { rm -f "$SU_DUMPF.settings"; click "$1" "$2"; wait_for 0.5 "click"; su_again "$1" "$2"; }
su_wheel() { # up|down X Y
    rm -f "$SU_DUMPF.settings"
    if [[ "$1" == up ]]; then scroll_up "$2" "$3"; else scroll_down "$2" "$3"; fi
    wait_for 0.4 "wheel"; su_again "$2" "$3"
}
su_middle() { rm -f "$SU_DUMPF.settings"; middle_click "$1" "$2"; wait_for 0.4 "middle"; su_again "$1" "$2"; }
su_show() { # KEY [up]: scroll the tab (the wheel over its left column) until KEY's box is in the dump
    local i hx hy
    for (( i = 0; i < 100; i++ )); do # (a wheel step is a row: a long page - PANELS - takes ~80)
        su_box "$1" && return 0
        # (over the labels' column - just right of the tab buttons - mid-view: never over a control the wheel would step)
        read -r hx hy <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 24 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
        [[ -n "$hx" && -n "$hy" ]] || return 1
        su_wheel "${2:-down}" "$hx" "$hy"
    done
    su_box "$1"
}
su_open() { # Settings (Ctrl+,), then the tab
    rm -f "$SU_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    su_read
    local l t
    for t in 1 2 3; do
        l=$(grep -m1 "^SETTAB $SU_TAB_N " <<< "$S") || { fail "no SETTAB $SU_TAB_N in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        su_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$SU_TAB" == "$SU_TAB_N" ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$SU_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); su_read
    done
}
su_type() { # KEY TEXT: click KEY's field, type TEXT, Tab away
    su_show "$1" || return 1
    su_click $(( BX + BW - 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "$2"; key Tab; wait_for 0.6 "typed"
    local i
    for i in $(seq 1 20); do # (a long text: its keys can still be coming in)
        rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 + i % 5 )) $(( BY + 3 ))
        [[ "$(su_v "$1")" == "$2" ]] && break
        wait_real 0.5
    done
}
su_wheel_middle() { # KEY up|down WANT_WHEEL WANT_MIDDLE LABEL
    if su_show "$1"; then
        su_wheel "$2" $(( BX + BW / 2 )) $(( BY + BH / 2 ))
        [[ "$(su_v "$1")" == "$3" ]] && pass "$5: the wheel $2 = $3" || fail "$5: '$(su_v "$1")' after the wheel $2 (want $3)"
        su_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
        [[ "$(su_v "$1")" == "$4" ]] && pass "... a middle-click: its default $4" || fail "$5: '$(su_v "$1")' after a middle-click (want $4)"
    else fail "no $1 box [$(grep '^SETTMB' <<< "$S" | cut -d' ' -f2 | tr '\n' ' ')]"; fi
}
su_blur() { # a click on the content's left margin (off the form): a field being typed in is left -
    # Enter is then OK, not the field's (Enter in a field only puts its value in, 2026-12-21)
    local x y
    read -r x y <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 4 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
    [[ -n "$x" && -n "$y" ]] && { click "$x" "$y"; wait_for 0.4 "the field left"; }
}
su_dlg() { tr -d '\r' < "$SU_DUMPF.dialog" 2>/dev/null; }
cfgv() { tr -d '\r' < "$QA_CFG" | grep -m1 "^$1=" | cut -d= -f2- | sed 's/[[:space:]]*;.*$//; s/[[:space:]]*$//'; }
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
