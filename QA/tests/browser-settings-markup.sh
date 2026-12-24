#!/bin/bash
# =============================================================================
# browser-settings-markup.sh — QA test: Settings > BROWSER drawn from markup
# (ASSETS/UI/settings-browser.html + GUI/SETTINGS-UX). Settings opens with Ctrl+,
# and the test clicks its BROWSER tab (SETTAB boxes in the dump):
#   - the page shows the cfg's values (SETUXV BROWSER KEY=value), no places
#   - THUMB SIZE: the wheel +1, a middle-click its factory 2
#   - WIDTH: 9999 typed: the field shows the limit 2000 after Tab (SETUX_push's pull-back)
#   - DEFAULT VIEW's first segment LIST (0), its last THUMBS (2)
#   - PLACES: a folder typed into ADD FOLDER, then ADD: it is PLACE_1 ("LABEL -
#     path"), the field empties, its X shows; X takes it off again
#   - RESET TO DEFAULTS: the tab's values back (view THUMBS, preview on), a place
#     added before it stays
#   - Enter = OK: saved, the place too (BROWSER_PLACE_1=LABEL|path)
#
# Dump: <dump>.settings (SETTINGS tab ..., SETTAB n x y w h, SETUXV BROWSER
# KEY=value, SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no BROWSER keys here: an --option is never saved, and the test checks what OK saves -
#  the start values are read from the config the run primed - it is not always the factory one)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > BROWSER from markup (ASSETS/UI) ==="

BR_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
BR_TAB_N=8

br_read() { # the .settings dump -> S, BR_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$BR_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$BR_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ BR_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
br_v() { grep -m1 "^SETUXV BROWSER $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
br_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
br_again() { # X Y: hover there, the dump again
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT='^SETUXV BROWSER ' br_read
}
br_click() { rm -f "$BR_DUMPF.settings"; click "$1" "$2"; wait_for 0.5 "click"; br_again "$1" "$2"; }
br_wheel() { # up|down X Y
    rm -f "$BR_DUMPF.settings"
    if [[ "$1" == up ]]; then scroll_up "$2" "$3"; else scroll_down "$2" "$3"; fi
    wait_for 0.4 "wheel"; br_again "$2" "$3"
}
br_middle() { rm -f "$BR_DUMPF.settings"; middle_click "$1" "$2"; wait_for 0.4 "middle"; br_again "$1" "$2"; }
br_show() { # KEY [up]: scroll the tab (the wheel over its left column - labels, checkboxes) until KEY's box is in the dump (wholly in view)
    local i hx hy
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
        br_box "$1" && return 0
        read -r hx hy <<< "$(awk '/^SETTMB /{ if (x == "" || $3 < x) x = $3; if (t == "" || $4 < t) t = $4; if ($4 + $6 > b) b = $4 + $6 } END { print x + 2, int((t + b) / 2) }' <<< "$S")"
        [[ -n "$hx" && "$hx" != 2 ]] || return 1
        br_wheel "${2:-down}" "$hx" "$hy"
    done
    br_box "$1"
}
br_open() { # Settings (Ctrl+,), then its BROWSER tab
    rm -f "$BR_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    br_read
    local l t
    for t in 1 2 3; do
        l=$(grep -m1 "^SETTAB $BR_TAB_N " <<< "$S") || { fail "no SETTAB $BR_TAB_N (BROWSER) in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        br_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$BR_TAB" == "$BR_TAB_N" ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$BR_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); br_read
    done
}
br_dlg() { tr -d '\r' < "$BR_DUMPF.dialog" 2>/dev/null; }
cfgv() { tr -d '\r' < "$QA_CFG" | grep -m1 "^$1=" | cut -d= -f2-; } # (DRAW writes it CRLF)

br_type() { # KEY TEXT: click KEY's path field, type TEXT, Tab away
    br_show "$1" || return 1
    br_click $(( BX + BW - 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "$2"; key Tab; wait_for 0.6 "typed"
    local i
    for i in 1 2 3 4 5; do # (a long path: its keys can still be coming in)
        rm -f "$BR_DUMPF.settings"; br_again $(( BX + 3 + i )) $(( BY + 3 ))
        [[ "$(br_v "$1")" == "$2" ]] && break
        info "  $1 is '$(br_v "$1")' so far"; wait_real 0.5
    done
}


draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
NEWDIR="$DRAW_ROOT/QA/tests"
command -v cygpath >/dev/null 2>&1 && NEWDIR=$(cygpath -m "$NEWDIR") # [Windows] as DRAW is given it

# -- the page --
br_open
screenshot "browser-settings-markup"
[[ "$BR_TAB" == "$BR_TAB_N" ]] && pass "the BROWSER tab (a click on its SETTAB box)" || fail "settings tab '$BR_TAB' [$(head -2 <<< "$S")]"
# (the start values: the config the run primed - DRAW's load fixes a view outside 0-2 / thumbs outside 1-8 to 2)
Q_VIEW=$(cfgv BROWSER_DEFAULT_VIEW_MODE); [[ "$Q_VIEW" =~ ^[0-2]$ ]] || Q_VIEW=2
Q_ZOOM=$(cfgv BROWSER_DEFAULT_ZOOM_LEVEL); [[ "$Q_ZOOM" =~ ^[1-8]$ ]] || Q_ZOOM=2
Q_PREV=$(cfgv BROWSER_DEFAULT_PREVIEW_OPEN); [[ "${Q_PREV:-0}" == 0 ]] && Q_PREV=0 || Q_PREV=-1
V="$(br_v BROWSER_WIDTH) $(br_v BROWSER_DEFAULT_VIEW_MODE) $(br_v BROWSER_DEFAULT_ZOOM_LEVEL) $(br_v BROWSER_DEFAULT_PREVIEW_OPEN) $(br_v BROWSER_DEFAULT_SORT_TYPE)"
[[ "$V" == "$(cfgv BROWSER_WIDTH) $Q_VIEW $Q_ZOOM $Q_PREV $(cfgv BROWSER_DEFAULT_SORT_TYPE)" ]] && pass "the page shows the cfg's values (width, view $Q_VIEW, thumbs $Q_ZOOM, preview $Q_PREV, sort)" || fail "values: [$V] want [$(cfgv BROWSER_WIDTH) $Q_VIEW $Q_ZOOM $Q_PREV $(cfgv BROWSER_DEFAULT_SORT_TYPE)]"
[[ -z "$(br_v PLACE_1)" ]] && pass "no places yet" || fail "PLACE_1 '$(br_v PLACE_1)'"

# -- THUMB SIZE: wheel up +1, a middle-click = 2 --
if br_show BROWSER_DEFAULT_ZOOM_LEVEL; then
    br_wheel up $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(br_v BROWSER_DEFAULT_ZOOM_LEVEL)" == $(( Q_ZOOM + 1 )) ]] && pass "THUMB SIZE: the wheel up = $(( Q_ZOOM + 1 ))" || fail "thumb size '$(br_v BROWSER_DEFAULT_ZOOM_LEVEL)' (want $(( Q_ZOOM + 1 )))"
    br_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(br_v BROWSER_DEFAULT_ZOOM_LEVEL)" == 2 ]] && pass "... a middle-click: its factory 2" || fail "thumb size '$(br_v BROWSER_DEFAULT_ZOOM_LEVEL)' after a middle-click (want 2)"
else fail "no BROWSER_DEFAULT_ZOOM_LEVEL box"; fi

# -- WIDTH: 9999 typed, then Tab - the setter's limit (2000) comes back into the field --
if br_show BROWSER_WIDTH; then
    br_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "9999"; key Tab; wait_for 0.8 "typed"
    rm -f "$BR_DUMPF.settings"; br_again $(( BX + 3 )) $(( BY + 3 ))
    [[ "$(br_v BROWSER_WIDTH)" == 2000 ]] && pass "WIDTH: 9999 typed, Tab: 2000 (the limit, shown in the field)" || fail "width '$(br_v BROWSER_WIDTH)' after 9999 (want 2000)"
    park_mouse; key Escape; wait_for 0.6 "leave the field"
else fail "no BROWSER_WIDTH box"; fi

# -- DEFAULT VIEW: its first segment = LIST (0), its last THUMBS (2) --
if br_show BROWSER_DEFAULT_VIEW_MODE; then
    br_click $(( BX + 5 )) $(( BY + BH / 2 ))
    [[ "$(br_v BROWSER_DEFAULT_VIEW_MODE)" == 0 ]] && pass "DEFAULT VIEW: LIST (0)" || fail "view '$(br_v BROWSER_DEFAULT_VIEW_MODE)' (want 0)"
    br_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(br_v BROWSER_DEFAULT_VIEW_MODE)" == 2 ]] && pass "... THUMBS (2)" || fail "view '$(br_v BROWSER_DEFAULT_VIEW_MODE)' (want 2)"
    br_click $(( BX + 5 )) $(( BY + BH / 2 )) # (LIST again: RESET below has something to put back)
else fail "no BROWSER_DEFAULT_VIEW_MODE box"; fi

# -- PLACES: type a folder, ADD; then X --
br_add() { # the folder typed into ADD FOLDER, then its ADD button
    br_type PLACE_ADD "$NEWDIR" || return 1
    br_show PLACE_ADD_GO || return 2
    br_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
}
br_add; R=$?
if (( R == 0 )); then
    [[ "$(br_v PLACE_1)" == *" - $NEWDIR" ]] && pass "ADD: the folder is PLACE_1 ('$(br_v PLACE_1)')" || fail "PLACE_1 '$(br_v PLACE_1)' (want '... - $NEWDIR')"
    [[ -z "$(br_v PLACE_ADD)" ]] && ! br_box PLACE_ADD_GO && pass "... the field empties, ADD hides" || fail "after ADD: field '$(br_v PLACE_ADD)'"
    if br_show PLACE_DEL_1; then
        br_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
        [[ -z "$(br_v PLACE_1)" ]] && pass "X: the place is gone" || fail "PLACE_1 '$(br_v PLACE_1)' after X"
    else fail "no PLACE_DEL_1 box after ADD [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"; fi
else fail "ADD FOLDER: no $( (( R == 1 )) && echo PLACE_ADD || echo PLACE_ADD_GO) box [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"; fi

# -- RESET TO DEFAULTS: the values back, a place stays --
br_add || fail "ADD again failed"
if br_show BROWSER_RESET; then
    br_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    V="$(br_v BROWSER_DEFAULT_VIEW_MODE) $(br_v BROWSER_DEFAULT_PREVIEW_OPEN) $(br_v BROWSER_POS_X)"
    [[ "$V" == "2 -1 -1" && "$(br_v BROWSER_WIDTH)" == 320 ]] && pass "RESET TO DEFAULTS: view THUMBS, preview on, left -1, width 320" || fail "after RESET: [$V]"
    [[ "$(br_v PLACE_1)" == *" - $NEWDIR" ]] && pass "... the place stays" || fail "PLACE_1 '$(br_v PLACE_1)' after RESET"
else fail "no BROWSER_RESET box"; fi

# -- Enter = OK: saved --
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(br_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(br_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
cfg_has '^BROWSER_DEFAULT_VIEW_MODE=2' && cfg_has '^BROWSER_DEFAULT_PREVIEW_OPEN=-1' && pass "saved: view 2, preview on" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep -E '^BROWSER_DEFAULT_(VIEW_MODE|PREVIEW_OPEN)=' | tr '\n' ' ')"
cfg_has "^BROWSER_PLACE_1=.*|$NEWDIR" && pass "saved: the place (BROWSER_PLACE_1=...|$NEWDIR)" || fail "saved places: $(tr -d '\r' < "$QA_CFG" | grep '^BROWSER_PLACE_[0-9]' | tr '\n' ' ')"
assert_no_crash
