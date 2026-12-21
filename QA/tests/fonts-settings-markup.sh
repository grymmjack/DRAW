#!/bin/bash
# =============================================================================
# fonts-settings-markup.sh — QA test: Settings > FONTS & TEXT drawn from markup
# (ASSETS/UI/settings-fonts.html + GUI/SETTINGS-UX). Settings opens with Ctrl+,
# and the test clicks its FONTS & TEXT tab (SETTAB boxes in the dump):
#   - the page shows the cfg's values (SETUXV FONTS KEY=value), the char grid's
#     "0 = theme" opacity as the 80 it means
#   - a preset row (id p_FONT_PREVIEW_SIZE, a second control on the key): its
#     last button sets PREVIEW SIZE 32
#   - the wheel over MAX WIDTH +1, a middle-click: its factory 256
#   - the wheel over the char grid's OPACITY -1, a middle-click: 80
#   - + DRAW SOMETHING adds "DRAW SoMeThiNG!" to the sample text
#   - Esc = CANCEL: every change dropped; previews off, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTINGS tab ..., SETTAB n x y w h, SETUXV FONTS
# KEY=value, SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no FONTS keys here: an --option is never saved, and the test checks what OK saves -
#  the values come from QA/DRAW.qa.cfg: preview size 8, max 256 x 16, sample "{Font} ABCabc123")
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > FONTS & TEXT from markup (ASSETS/UI) ==="

FT_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
FT_TAB_N=5

ft_read() { # the .settings dump -> S, FT_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$FT_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$FT_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ FT_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
ft_v() { grep -m1 "^SETUXV FONTS $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
ft_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
ft_again() { # X Y: hover there, the dump again
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT='^SETUXV FONTS ' ft_read
}
ft_click() { rm -f "$FT_DUMPF.settings"; click "$1" "$2"; wait_for 0.5 "click"; ft_again "$1" "$2"; }
ft_wheel() { # up|down X Y
    rm -f "$FT_DUMPF.settings"
    if [[ "$1" == up ]]; then scroll_up "$2" "$3"; else scroll_down "$2" "$3"; fi
    wait_for 0.4 "wheel"; ft_again "$2" "$3"
}
ft_middle() { rm -f "$FT_DUMPF.settings"; middle_click "$1" "$2"; wait_for 0.4 "middle"; ft_again "$1" "$2"; }
ft_show() { # KEY [up]: scroll the tab (the wheel over its left column - labels, checkboxes) until KEY's box is in the dump (wholly in view)
    local i hx hy
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
        ft_box "$1" && return 0
        read -r hx hy <<< "$(awk '/^SETTMB /{ if (x == "" || $3 < x) x = $3; if (t == "" || $4 < t) t = $4; if ($4 + $6 > b) b = $4 + $6 } END { print x + 2, int((t + b) / 2) }' <<< "$S")"
        [[ -n "$hx" && "$hx" != 2 ]] || return 1
        ft_wheel "${2:-down}" "$hx" "$hy"
    done
    ft_box "$1"
}
ft_open() { # Settings (Ctrl+,), then its FONTS & TEXT tab
    rm -f "$FT_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    ft_read
    local l t
    for t in 1 2 3; do
        l=$(grep -m1 "^SETTAB $FT_TAB_N " <<< "$S") || { fail "no SETTAB $FT_TAB_N (FONTS & TEXT) in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        ft_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$FT_TAB" == "$FT_TAB_N" ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$FT_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); ft_read
    done
}
ft_dlg() { tr -d '\r' < "$FT_DUMPF.dialog" 2>/dev/null; }
cfgv() { tr -d '\r' < "$QA_CFG" | grep -m1 "^$1=" | cut -d= -f2-; } # (DRAW writes it CRLF)

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_SAMPLE=$(cfgv FONT_PREVIEW_SAMPLE)

# -- the page --
ft_open
screenshot "fonts-settings-markup"
[[ "$FT_TAB" == "$FT_TAB_N" ]] && pass "the FONTS & TEXT tab (a click on its SETTAB box)" || fail "settings tab '$FT_TAB' [$(head -2 <<< "$S")]"
V="$(ft_v FONT_DEFAULT_SIZE) $(ft_v FONT_PREVIEW_ENABLED) $(ft_v FONT_PREVIEW_SIZE) $(ft_v FONT_PREVIEW_MAX_W) $(ft_v FONT_PREVIEW_MAX_H) $(ft_v FONT_PREVIEW_FG) $(ft_v CHAR_GRID_OPACITY)"
[[ "${V^^}" == "8 -1 8 256 16 #FFFFFF 80" ]] && pass "the page shows the cfg's values (size 8, previews on at 8, max 256 x 16, text white, grid opacity 0 shown as 80)" || fail "values: [$V] $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
[[ "$(ft_v FONT_PREVIEW_SAMPLE)" == "$Q_SAMPLE" ]] && pass "SAMPLE TEXT: '$Q_SAMPLE' (its braces kept)" || fail "sample '$(ft_v FONT_PREVIEW_SAMPLE)' (want '$Q_SAMPLE')"

# -- OPACITY (the char grid): wheel down -1, a middle-click = 80 (its 0 = 80) --
if ft_show CHAR_GRID_OPACITY; then
    ft_wheel down $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v CHAR_GRID_OPACITY)" == 79 ]] && pass "GRID OPACITY: the wheel down = 79" || fail "grid opacity '$(ft_v CHAR_GRID_OPACITY)' (want 79)"
    ft_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v CHAR_GRID_OPACITY)" == 80 ]] && pass "... a middle-click: 80 (the factory 0 means 80)" || fail "grid opacity '$(ft_v CHAR_GRID_OPACITY)' after a middle-click (want 80)"
else fail "no CHAR_GRID_OPACITY box [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"; fi

# -- PREVIEW SIZE's preset row: its last button = 32 --
if ft_show p_FONT_PREVIEW_SIZE; then
    ft_click $(( BX + BW - 5 )) $(( BY + BH / 2 ))
    [[ "$(ft_v FONT_PREVIEW_SIZE)" == 32 ]] && pass "PREVIEW SIZE's preset row: 32" || fail "preview size '$(ft_v FONT_PREVIEW_SIZE)' after the preset (want 32)"
else fail "no p_FONT_PREVIEW_SIZE box [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"; fi

# -- MAX WIDTH: wheel up +1, a middle-click = 256 --
if ft_show FONT_PREVIEW_MAX_W; then
    ft_wheel up $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v FONT_PREVIEW_MAX_W)" == 257 ]] && pass "MAX WIDTH: the wheel up = 257" || fail "max width '$(ft_v FONT_PREVIEW_MAX_W)' (want 257)"
    ft_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v FONT_PREVIEW_MAX_W)" == 256 ]] && pass "... a middle-click: its factory 256" || fail "max width '$(ft_v FONT_PREVIEW_MAX_W)' after a middle-click (want 256)"
else fail "no FONT_PREVIEW_MAX_W box"; fi

# -- + DRAW SOMETHING: on the end of the sample text --
if ft_show FP_INS_DRAW; then
    ft_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v FONT_PREVIEW_SAMPLE)" == "$Q_SAMPLE DRAW SoMeThiNG!" ]] && pass "+ DRAW SOMETHING: the sample is '$Q_SAMPLE DRAW SoMeThiNG!'" || fail "sample '$(ft_v FONT_PREVIEW_SAMPLE)' after the button"
else fail "no FP_INS_DRAW box [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"; fi
[[ "$(ft_dlg)" == "DLG 1"* ]] && pass "Settings still up" || fail "Settings closed [$(ft_dlg)]"

# -- Esc = CANCEL: every change above dropped --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(ft_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(ft_dlg)]" || pass "Esc: Settings closed (CANCEL)"
ft_open
V="$(ft_v FONT_PREVIEW_SIZE) $(ft_v FONT_PREVIEW_MAX_W) $(ft_v CHAR_GRID_OPACITY)"
[[ "$V" == "8 256 80" && "$(ft_v FONT_PREVIEW_SAMPLE)" == "$Q_SAMPLE" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$V] '$(ft_v FONT_PREVIEW_SAMPLE)'"

# -- ENABLE FONT PREVIEWS off, then Enter = OK: saved --
if ft_show FONT_PREVIEW_ENABLED || ft_show FONT_PREVIEW_ENABLED up; then
    ft_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ft_v FONT_PREVIEW_ENABLED)" == 0 ]] && pass "ENABLE FONT PREVIEWS off in the copy" || fail "previews '$(ft_v FONT_PREVIEW_ENABLED)' (want 0)"
else fail "no FONT_PREVIEW_ENABLED box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(ft_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(ft_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
cfg_has '^FONT_PREVIEW_ENABLED=FALSE' && pass "saved: FONT_PREVIEW_ENABLED=FALSE" || fail "saved: $(grep '^FONT_PREVIEW_ENABLED' "$QA_CFG")"
cfg_has '^FONT_PREVIEW_SIZE=8' && [[ "$(cfgv FONT_PREVIEW_SAMPLE)" == "$Q_SAMPLE" ]] && pass "... and the cancelled size / sample stayed 8 / '$Q_SAMPLE'" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep -E '^FONT_PREVIEW_(SIZE|SAMPLE)=' | tr '\n' ' ')"
assert_no_crash
