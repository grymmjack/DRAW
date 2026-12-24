#!/bin/bash
# =============================================================================
# dirs-settings-markup.sh — QA test: Settings > DIRECTORIES drawn from markup
# (ASSETS/UI/settings-dirs.html + GUI/SETTINGS-UX). Settings opens with Ctrl+,
# and the test clicks its DIRECTORIES tab (SETTAB boxes in the dump):
#   - the page shows the cfg's paths (SETUXV DIRS KEY=value) and DRAW's own
#     folders as text ({DIR_CFG} ... from UXD_dir$), each with an OPEN button
#   - OPEN shows for a path only while it has one (show-if=): none for the empty
#     SAVE folder, one for TEMPLATES
#   - a folder typed into SAVE is the value, and its OPEN button shows
#   - the browse button opens DRAW's folder dialog; Esc there: the path as it was
#   - Esc = CANCEL: every change dropped; a path typed, then OK: saved
# (OPEN itself is not clicked: it starts the file manager)
#
# Dump: <dump>.settings (SETTINGS tab ..., SETTAB n x y w h, SETUXV DIRS
# KEY=value, SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no DIRECTORIES keys here: an --option is never saved, and the test checks what OK saves -
#  the values come from QA/DRAW.qa.cfg: SAVE / OPEN empty, TEMPLATES ASSETS/TEMPLATES)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > DIRECTORIES from markup (ASSETS/UI) ==="

DR_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
DR_TAB_N=7

dr_read() { # the .settings dump -> S, DR_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$DR_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$DR_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ DR_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
dr_v() { grep -m1 "^SETUXV DIRS $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
dr_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
dr_again() { # X Y: hover there, the dump again
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT='^SETUXV DIRS ' dr_read
}
dr_click() { rm -f "$DR_DUMPF.settings"; click "$1" "$2"; wait_for 0.5 "click"; dr_again "$1" "$2"; }
dr_wheel() { # up|down X Y
    rm -f "$DR_DUMPF.settings"
    if [[ "$1" == up ]]; then scroll_up "$2" "$3"; else scroll_down "$2" "$3"; fi
    wait_for 0.4 "wheel"; dr_again "$2" "$3"
}
dr_middle() { rm -f "$DR_DUMPF.settings"; middle_click "$1" "$2"; wait_for 0.4 "middle"; dr_again "$1" "$2"; }
dr_show() { # KEY [up]: scroll the tab (the wheel over its left column - labels, checkboxes) until KEY's box is in the dump (wholly in view)
    local i hx hy
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
        dr_box "$1" && return 0
        read -r hx hy <<< "$(awk '/^SETTMB /{ if (x == "" || $3 < x) x = $3; if (t == "" || $4 < t) t = $4; if ($4 + $6 > b) b = $4 + $6 } END { print x + 2, int((t + b) / 2) }' <<< "$S")"
        [[ -n "$hx" && "$hx" != 2 ]] || return 1
        dr_wheel "${2:-down}" "$hx" "$hy"
    done
    dr_box "$1"
}
dr_open() { # Settings (Ctrl+,), then its DIRECTORIES tab
    rm -f "$DR_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    dr_read
    local l t
    for t in 1 2 3; do
        l=$(grep -m1 "^SETTAB $DR_TAB_N " <<< "$S") || { fail "no SETTAB $DR_TAB_N (DIRECTORIES) in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        dr_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$DR_TAB" == "$DR_TAB_N" ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$DR_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); dr_read
    done
}
dr_dlg() { tr -d '\r' < "$DR_DUMPF.dialog" 2>/dev/null; }
cfgv() { tr -d '\r' < "$QA_CFG" | grep -m1 "^$1=" | cut -d= -f2-; } # (DRAW writes it CRLF)

dr_type() { # KEY TEXT: click KEY's path field, type TEXT, Tab away
    dr_show "$1" || return 1
    dr_click $(( BX + BW - 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "$2"; key Tab; wait_for 0.6 "typed"
    local i
    for i in 1 2 3 4 5; do # (a long path: its keys can still be coming in)
        rm -f "$DR_DUMPF.settings"; dr_again $(( BX + 3 + i )) $(( BY + 3 ))
        [[ "$(dr_v "$1")" == "$2" ]] && break
        info "  $1 is '$(dr_v "$1")' so far"; wait_real 0.5
    done
}

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_TPL=$(cfgv TEMPLATE_DIR); Q_BR=$(cfgv DEFAULT_DSET_BRUSHES_FILE)
NEWDIR=$(command -v cygpath >/dev/null 2>&1 && cygpath -m "$DRAW_ROOT/QA" || echo "$DRAW_ROOT/QA")   # DRAW shows Windows paths

# -- the page --
dr_open
screenshot "dirs-settings-markup"
[[ "$DR_TAB" == "$DR_TAB_N" ]] && pass "the DIRECTORIES tab (a click on its SETTAB box)" || fail "settings tab '$DR_TAB' [$(head -2 <<< "$S")]"
[[ "$(dr_v TEMPLATE_DIR)" == "$Q_TPL" && "$(dr_v DEFAULT_DSET_BRUSHES_FILE)" == "$Q_BR" && -z "$(dr_v DEFAULT_SAVE_DIR)" ]] && pass "the page shows the cfg's paths (TEMPLATES $Q_TPL, SAVE empty)" || fail "values: $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
dr_box OPEN_DIR_CFG && pass "DRAW's own folders: CONFIG has an OPEN button" || fail "no OPEN_DIR_CFG box [$(grep '^SETTMB' <<< "$S" | tr '\n' ' ')]"
dr_box OPEN_TEMPLATE_DIR && ! dr_box OPEN_DEFAULT_SAVE_DIR && pass "OPEN shows for a path that is set (TEMPLATES), not for an empty one (SAVE)" || fail "OPEN boxes: $(grep '^SETTMB OPEN' <<< "$S" | cut -d' ' -f2 | tr '\n' ' ')"

# -- a folder typed into SAVE --
if dr_type DEFAULT_SAVE_DIR "$NEWDIR"; then
    [[ "$(dr_v DEFAULT_SAVE_DIR)" == "$NEWDIR" ]] && pass "SAVE: a folder typed is the value" || fail "save dir '$(dr_v DEFAULT_SAVE_DIR)' (want $NEWDIR)"
    dr_box OPEN_DEFAULT_SAVE_DIR && pass "... and its OPEN button shows" || fail "no OPEN_DEFAULT_SAVE_DIR after typing"
else fail "no DEFAULT_SAVE_DIR box"; fi
park_mouse; key Escape; wait_for 0.8 "leave the field"

# -- the browse button: DRAW's folder dialog; Esc there = the path as it was --
if dr_show TEMPLATE_DIR; then
    click $(( BX + BW + 12 )) $(( BY + BH / 2 )); wait_for 1.5 "the folder dialog"
    screenshot "dirs-settings-browse"
    key Escape; wait_for 1.0 "the folder dialog cancelled"
    rm -f "$DR_DUMPF.settings"; hover $(( BX + 3 )) $(( BY + 3 )); wait_for 0.5 "redraw"; dr_read
    [[ "$(dr_dlg)" == "DLG 1"* && "$DR_TAB" == "$DR_TAB_N" ]] && pass "browse, then Esc in the folder dialog: back on the DIRECTORIES tab" || fail "after the folder dialog: [$(dr_dlg)] tab '$DR_TAB'"
    [[ "$(dr_v TEMPLATE_DIR)" == "$Q_TPL" ]] && pass "... TEMPLATES as it was" || fail "templates '$(dr_v TEMPLATE_DIR)' after a cancelled browse"
    assert_no_crash
else fail "no TEMPLATE_DIR box"; fi

# -- Esc = CANCEL: the typed SAVE folder dropped --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(dr_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(dr_dlg)]" || pass "Esc: Settings closed (CANCEL)"
dr_open
[[ -z "$(dr_v DEFAULT_SAVE_DIR)" ]] && pass "opened again: SAVE empty (the change dropped)" || fail "after Esc: save dir '$(dr_v DEFAULT_SAVE_DIR)'"

# -- OPEN typed, then OK: saved --
dr_type DEFAULT_OPEN_DIR "$NEWDIR" || fail "no DEFAULT_OPEN_DIR box"
park_mouse; key Escape; wait_for 0.8 "leave the field"
[[ "$(dr_dlg)" == "DLG 1"* ]] && pass "Esc in a typing field: leaves the field, Settings stays" || fail "the Esc closed Settings [$(dr_dlg)]"
key Return; wait_for 1.5 "OK"
[[ "$(dr_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(dr_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
cfg_has "^DEFAULT_OPEN_DIR=$NEWDIR" && pass "saved: DEFAULT_OPEN_DIR=$NEWDIR" || fail "saved: $(grep '^DEFAULT_OPEN_DIR' "$QA_CFG")"
[[ -z "$(cfgv DEFAULT_SAVE_DIR)" && "$(cfgv TEMPLATE_DIR)" == "$Q_TPL" ]] && pass "... SAVE still empty, TEMPLATES $Q_TPL" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep -E '^(DEFAULT_SAVE_DIR|TEMPLATE_DIR)=' | tr '\n' ' ')"
assert_no_crash
