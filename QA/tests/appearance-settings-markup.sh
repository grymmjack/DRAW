#!/bin/bash
# =============================================================================
# appearance-settings-markup.sh — QA test: Settings > APPEARANCE drawn from markup
# (ASSETS/UI/settings-appearance.html + GUI/SETTINGS-UX). Settings opens with
# Ctrl+, and the test clicks its APPEARANCE tab (SETTAB boxes in the dump):
#   - the page shows the cfg's values (SETUXV APPEARANCE KEY=value) and the
#     controls in view are in the dump (SETTMB)
#   - THEME's list is the installed themes (<!--#OPTIONS THEME--> filled by
#     SETUX_options$): the wheel over it steps to the first of the others, A to Z
#   - the wheel over CHECK STRENGTH -1; a middle-click on it: its factory 255
#   - the loupe's ZOOM LEVEL: wheel +1, a middle-click = the THEME's zoom (3),
#     not the page's value="8" (SETUX_defaults -> UX_set_default)
#   - a colour typed with alpha (#RRGGBBAA) into LAYER BG COLOR is kept
#   - Esc = CANCEL: every change dropped; SHOW CHECKS off, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTINGS tab ..., SETTAB n x y w h, SETUXV APPEARANCE
# KEY=value, SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no APPEARANCE keys here: an --option is never saved, and the test checks what OK saves -
#  the values come from QA/DRAW.qa.cfg: theme DEFAULT, checks on at 255, loupe zoom 3)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > APPEARANCE from markup (ASSETS/UI) ==="

AP_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
AP_TAB_N=6

ap_read() { # the .settings dump -> S, AP_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$AP_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$AP_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ AP_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
ap_v() { grep -m1 "^SETUXV APPEARANCE $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
ap_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
ap_again() { # X Y: hover there, the dump again
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT='^SETUXV APPEARANCE ' ap_read
}
ap_click() { rm -f "$AP_DUMPF.settings"; click "$1" "$2"; wait_for 0.5 "click"; ap_again "$1" "$2"; }
ap_wheel() { # up|down X Y
    rm -f "$AP_DUMPF.settings"
    if [[ "$1" == up ]]; then scroll_up "$2" "$3"; else scroll_down "$2" "$3"; fi
    wait_for 0.4 "wheel"; ap_again "$2" "$3"
}
ap_middle() { rm -f "$AP_DUMPF.settings"; middle_click "$1" "$2"; wait_for 0.4 "middle"; ap_again "$1" "$2"; }
ap_show() { # KEY: scroll the tab (the wheel over its labels' column) until KEY's box is in the dump
    local i hx hy
    for (( i = 0; i < 40; i++ )); do
        ap_box "$1" && return 0
        read -r hx hy <<< "$(awk '/^SETTAB 0 /{ x = $3 + $5 + 24 } /^SETCLIP /{ y = int(($2 + $3) / 2) } END { print x, y }' <<< "$S")"
        [[ -n "$hx" && -n "$hy" ]] || return 1
        ap_wheel down "$hx" "$hy"
    done
    ap_box "$1"
}
ap_open() { # Settings (Ctrl+,), then its APPEARANCE tab
    rm -f "$AP_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    ap_read
    local l t
    for t in 1 2 3; do
        l=$(grep -m1 "^SETTAB $AP_TAB_N " <<< "$S") || { fail "no SETTAB $AP_TAB_N (APPEARANCE) in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        ap_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$AP_TAB" == "$AP_TAB_N" ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$AP_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); ap_read
    done
}
ap_dlg() { tr -d '\r' < "$AP_DUMPF.dialog" 2>/dev/null; }
cfgv() { tr -d '\r' < "$QA_CFG" | grep -m1 "^$1=" | cut -d= -f2; } # (DRAW writes it CRLF)

T_ZOOM=$(tr -d '\r' < "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/THEME.CFG" | grep -m1 '^PICKER_LOUPE_ZOOM_LEVEL' | sed 's/.*= *//')
draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash

# -- the page --
ap_open
screenshot "appearance-settings-markup"
[[ "$AP_TAB" == "$AP_TAB_N" ]] && pass "the APPEARANCE tab (a click on its SETTAB box)" || fail "settings tab '$AP_TAB' [$(head -2 <<< "$S")]"
Q_THEME=$(cfgv THEME); Q_ZOOM=$(ap_v PICKER_LOUPE_ZOOM_LEVEL) # (the zoom: the cfg's, or the theme's where the cfg has none)
V="$(ap_v THEME) $(ap_v TRANSPARENCY_SHOW) $(ap_v TRANSPARENCY_OPACITY) $(ap_v PICKER_LOUPE_ZOOM_LEVEL) $(ap_v DEFAULT_LAYER_BG_COLOR)"
[[ "${V^^}" == "${Q_THEME^^} -1 255 $Q_ZOOM #00000000" ]] && pass "the page shows the cfg's values (theme $Q_THEME, checks on at 255, loupe zoom $Q_ZOOM, layer BG clear)" || fail "values: [$V] $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
N=$(grep -c '^SETTMB ' <<< "$S")
(( N >= 10 )) && pass "the form's controls in view in the dump ($N boxes)" || fail "boxes: $N [$(grep '^SETTMB ' <<< "$S" | head -3)]"

# -- THEME: the installed themes; DEFAULT, then A to Z --
if ap_box THEME; then
    ap_wheel down $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    NEXT=$(cd "$DRAW_ROOT/ASSETS/THEMES" && for d in */; do echo "${d%/}"; done | grep -vx DEFAULT | LC_ALL=C sort | head -1)
    [[ "$(ap_v THEME)" == "$NEXT" ]] && pass "THEME: DEFAULT, then the others A to Z - the wheel steps to $NEXT" || fail "theme '$(ap_v THEME)' after the wheel (want $NEXT)"
else fail "no THEME box"; fi

# -- CHECK STRENGTH: wheel down -1, a middle-click = the factory 255 --
if ap_box TRANSPARENCY_OPACITY; then
    ap_wheel down $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ap_v TRANSPARENCY_OPACITY)" == 254 ]] && pass "CHECK STRENGTH: the wheel down = 254" || fail "check strength '$(ap_v TRANSPARENCY_OPACITY)' (want 254)"
    ap_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ap_v TRANSPARENCY_OPACITY)" == 255 ]] && pass "... a middle-click: its factory 255" || fail "check strength '$(ap_v TRANSPARENCY_OPACITY)' after a middle-click (want 255)"
else fail "no TRANSPARENCY_OPACITY box"; fi

# -- the loupe's ZOOM LEVEL: wheel up +1, a middle-click = the theme's zoom, not value="8" --
if ap_show PICKER_LOUPE_ZOOM_LEVEL; then # (below the first view since the sliders' values are number boxes)
    ap_wheel up $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ap_v PICKER_LOUPE_ZOOM_LEVEL)" == $(( Q_ZOOM + 1 )) ]] && pass "ZOOM LEVEL: the wheel up = $(( Q_ZOOM + 1 ))" || fail "zoom '$(ap_v PICKER_LOUPE_ZOOM_LEVEL)' (want $(( Q_ZOOM + 1 )))"
    ap_middle $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ap_v PICKER_LOUPE_ZOOM_LEVEL)" == "$T_ZOOM" ]] && pass "... a middle-click: the theme's zoom ($T_ZOOM), not the page's value=8" || fail "zoom '$(ap_v PICKER_LOUPE_ZOOM_LEVEL)' after a middle-click (want the theme's $T_ZOOM)"
else fail "no PICKER_LOUPE_ZOOM_LEVEL box"; fi

# -- LAYER BG COLOR: a colour with alpha, typed --
if ap_box DEFAULT_LAYER_BG_COLOR; then
    ap_click $(( BX + BW - 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "#ff000080"; key Tab; wait_for 0.6 "typed"
    rm -f "$AP_DUMPF.settings"; ap_again $(( BX + BW - 8 )) $(( BY + 3 ))
    V="$(ap_v DEFAULT_LAYER_BG_COLOR)"
    [[ "${V^^}" == "#FF000080" ]] && pass "LAYER BG COLOR: #ff000080 typed - the alpha kept" || fail "layer bg '$V' (want #FF000080)"
    [[ "$(ap_dlg)" == "DLG 1"* ]] && pass "... Settings still up after typing" || fail "Settings closed while typing [$(ap_dlg)]"
else fail "no DEFAULT_LAYER_BG_COLOR box"; fi

# -- Esc = CANCEL: every change above dropped (Tab took the keyboard on to ZOOM LEVEL's field:
#    the first Esc leaves that field, the second cancels) --
park_mouse; key Escape; wait_for 0.8 "leave the field"
[[ "$(ap_dlg)" == "DLG 1"* ]] && pass "Esc in a typing field: leaves the field, Settings stays" || fail "the first Esc closed Settings [$(ap_dlg)]"
key Escape; wait_for 1.0 "cancel"
[[ "$(ap_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(ap_dlg)]" || pass "Esc again: Settings closed (CANCEL)"
ap_open
V="$(ap_v THEME) $(ap_v TRANSPARENCY_OPACITY) $(ap_v PICKER_LOUPE_ZOOM_LEVEL) $(ap_v DEFAULT_LAYER_BG_COLOR)"
[[ "${V^^}" == "${Q_THEME^^} 255 $Q_ZOOM #00000000" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$V]"

# -- SHOW CHECKS off, then Enter = OK: saved --
if ap_box TRANSPARENCY_SHOW; then
    ap_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ap_v TRANSPARENCY_SHOW)" == 0 ]] && pass "SHOW CHECKS off in the copy" || fail "show checks '$(ap_v TRANSPARENCY_SHOW)' (want 0)"
else fail "no TRANSPARENCY_SHOW box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(ap_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(ap_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
# (OK clears the pinned DISPLAY_SCALE: the window may rescale - the save is read from the cfg)
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
cfg_has '^TRANSPARENCY_SHOW=FALSE' && pass "saved: TRANSPARENCY_SHOW=FALSE" || fail "saved: $(grep '^TRANSPARENCY_SHOW' "$QA_CFG")"
cfg_has "^THEME=$Q_THEME" && cfg_has "^PICKER_LOUPE_ZOOM_LEVEL=$Q_ZOOM" && pass "... and the cancelled THEME / ZOOM stayed $Q_THEME / $Q_ZOOM" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep -E '^(THEME|PICKER_LOUPE_ZOOM_LEVEL)=' | tr '\n' ' ')"
assert_no_crash
