#!/bin/bash
# =============================================================================
# palette-settings-markup.sh — QA test: Settings > PALETTE drawn from markup
# (ASSETS/UI/settings-palette.html + GUI/SETTINGS-UX). Settings opens with
# Ctrl+, and the test clicks its PALETTE tab (SETTAB boxes in the dump):
#   - the page shows the cfg's values (SETUXV PALETTE KEY=value) and its
#     controls are in the dump (SETTMB, one box per bound input)
#   - STRIP EDGE's LEFT, CHIP WIDTH stepped with Up in its field, a typed MAX
#     ROWS past its limit (kept at 8), SHOW LOSPEC PALETTES off: the Settings copy
#   - the value keys on a number box: the wheel steps PICKER COLUMNS, a middle-click
#     puts its factory default back (DRAW.cfg.default's, which the page's value= is)
#   - Esc = CANCEL: every change dropped; a change, then Enter = OK: saved
#
# Dump: <dump>.settings (SETTINGS tab ..., SETTAB n x y w h, SETUXV PALETTE
# KEY=value, SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no PALETTE_* here: an --option is never saved, and the test checks what OK saves -
#  the values come from QA/DRAW.qa.cfg: chips 16, 3 rows, Lospec on, strip at the bottom)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > PALETTE from markup (ASSETS/UI) ==="

PS_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"

ps_read() { # the .settings dump -> S, PS_TAB (WANT: a line that must be there)
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$PS_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$PS_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q "${WANT:-^SETTINGS }" <<< "$S" && break; sleep 0.15
    done
    read -r _ PS_TAB _ <<< "$(grep -m1 '^SETTINGS ' <<< "$S")"
}
ps_v() { grep -m1 "^SETUXV PALETTE $1=" <<< "$S" | sed 's/^[^=]*=//'; } # KEY -> its value
ps_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
ps_click() { # X Y: a click, then the dump again
    rm -f "$PS_DUMPF.settings"
    click "$1" "$2"; wait_for 0.5 "click"
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    WANT='^SETUXV PALETTE ' ps_read
}
ps_open() { # Settings (Ctrl+,), then its PALETTE tab
    rm -f "$PS_DUMPF.settings"
    park_mouse; key ctrl+comma; wait_for 1.5 "Settings"
    ps_read
    local l t
    for t in 1 2 3; do # (after OK the window may rescale: a stale tab box misses - read it again)
        l=$(grep -m1 '^SETTAB 2 ' <<< "$S") || { fail "no SETTAB 2 (PALETTE) in the dump [$(head -3 <<< "$S")]"; return 1; }
        read -r _ _ TX TY TW TH <<< "$l"
        ps_click $(( TX + TW / 2 )) $(( TY + TH / 2 ))
        [[ "$PS_TAB" == 2 ]] && return 0
        wait_for 0.5 "the window settles"; rm -f "$PS_DUMPF.settings"; hover $(( TX + 2 )) $(( TY + 2 )); ps_read
    done
}
ps_dlg() { tr -d '\r' < "$PS_DUMPF.dialog" 2>/dev/null; }

QC_W=$(tr -d '\r' < "$QA_CFG" | grep -m1 '^PALETTE_CHIP_WIDTH=' | cut -d= -f2) # (DRAW writes it CRLF)
QC_R=$(tr -d '\r' < "$QA_CFG" | grep -m1 '^PALETTE_MAX_ROWS=' | cut -d= -f2)
[[ "$QC_W" =~ ^[0-9]+$ && "$QC_R" =~ ^[0-9]+$ && "$QC_W" -lt 32 && "$QC_R" -lt 8 ]] || info "QA cfg palette values unexpected: width '$QC_W' rows '$QC_R'"
draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash

# -- the page --
ps_open
screenshot "palette-settings-markup"
[[ "$PS_TAB" == 2 ]] && pass "the PALETTE tab (a click on its SETTAB box)" || fail "settings tab '$PS_TAB' [$(head -2 <<< "$S")]"
V="$(ps_v PALETTE_STRIP_EDGE) $(ps_v PALETTE_CHIP_WIDTH) $(ps_v PALETTE_MAX_ROWS) $(ps_v PALETTE_SHOW_LOSPEC)"
[[ "$V" == "0 $QC_W $QC_R -1" ]] && pass "the page shows the cfg's values (bottom, chips $QC_W px, $QC_R rows, Lospec on)" || fail "values: [$V] $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
N=$(grep -c '^SETTMB ' <<< "$S")
(( N >= 13 )) && pass "the form's controls in the dump ($N boxes)" || fail "boxes: $N [$(grep '^SETTMB ' <<< "$S" | head -3)]"

# -- STRIP EDGE: its third quarter = LEFT --
if ps_box PALETTE_STRIP_EDGE; then
    ps_click $(( BX + BW * 5 / 8 )) $(( BY + BH / 2 ))
    [[ "$(ps_v PALETTE_STRIP_EDGE)" == 2 ]] && pass "STRIP EDGE: LEFT (2)" || fail "strip edge '$(ps_v PALETTE_STRIP_EDGE)' (want 2)"
else fail "no PALETTE_STRIP_EDGE box"; fi

# -- CHIP WIDTH: Up in its field = one step --
if ps_box PALETTE_CHIP_WIDTH; then
    ps_click $(( BX + 6 )) $(( BY + BH / 2 ))
    rm -f "$PS_DUMPF.settings"; key Up; wait_for 0.5 "Up"; hover $(( BX + 7 )) $(( BY + 3 )); wait_for 0.4 "redraw"; WANT='^SETUXV PALETTE ' ps_read
    [[ "$(ps_v PALETTE_CHIP_WIDTH)" == $(( QC_W + 1 )) ]] && pass "CHIP WIDTH: Up in the field = $(( QC_W + 1 ))" || fail "chip width '$(ps_v PALETTE_CHIP_WIDTH)' (want $(( QC_W + 1 )))"
else fail "no PALETTE_CHIP_WIDTH box"; fi

# -- MAX ROWS: 99 typed, kept at its max 8; Tab leaves the field --
if ps_box PALETTE_MAX_ROWS; then
    ps_click $(( BX + 6 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "99"; key Tab; wait_for 0.6 "typed"
    rm -f "$PS_DUMPF.settings"; hover $(( BX + 7 )) $(( BY + 3 )); wait_for 0.4 "redraw"; WANT='^SETUXV PALETTE ' ps_read
    [[ "$(ps_v PALETTE_MAX_ROWS)" == 8 ]] && pass "MAX ROWS: 99 typed, kept at its max 8" || fail "max rows '$(ps_v PALETTE_MAX_ROWS)' (want 8)"
    [[ "$(ps_dlg)" == "DLG 1"* ]] && pass "... Settings still up after typing" || fail "Settings closed while typing [$(ps_dlg)]"
else fail "no PALETTE_MAX_ROWS box"; fi

# -- the value keys on a number box: wheel down = -1, a middle-click = the factory default --
if ps_box PALETTE_PICKER_COLUMNS; then
    PC0=$(ps_v PALETTE_PICKER_COLUMNS)
    PCD=$(tr -d '\r' < "$DRAW_ROOT/DRAW.cfg.default" | grep -m1 '^PALETTE_PICKER_COLUMNS=' | cut -d= -f2)
    rm -f "$PS_DUMPF.settings"; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "wheel"
    hover $(( BX + BW / 2 + 1 )) $(( BY + BH / 2 )); wait_for 0.4 "redraw"; WANT='^SETUXV PALETTE ' ps_read
    [[ "$(ps_v PALETTE_PICKER_COLUMNS)" == $(( PC0 - 1 )) ]] && pass "PICKER COLUMNS: the wheel down = $(( PC0 - 1 ))" || fail "picker columns '$(ps_v PALETTE_PICKER_COLUMNS)' after a wheel down (want $(( PC0 - 1 )))"
    rm -f "$PS_DUMPF.settings"; middle_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.4 "middle"
    hover $(( BX + BW / 2 + 1 )) $(( BY + BH / 2 )); wait_for 0.4 "redraw"; WANT='^SETUXV PALETTE ' ps_read
    [[ "$(ps_v PALETTE_PICKER_COLUMNS)" == "$PCD" ]] && pass "... a middle-click: its factory default ($PCD)" || fail "picker columns '$(ps_v PALETTE_PICKER_COLUMNS)' after a middle-click (want $PCD)"
else fail "no PALETTE_PICKER_COLUMNS box"; fi

# -- SHOW LOSPEC PALETTES off --
if ps_box PALETTE_SHOW_LOSPEC; then
    ps_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ps_v PALETTE_SHOW_LOSPEC)" == 0 ]] && pass "SHOW LOSPEC PALETTES off (0)" || fail "show lospec '$(ps_v PALETTE_SHOW_LOSPEC)' (want 0)"
else fail "no PALETTE_SHOW_LOSPEC box"; fi

# -- Esc = CANCEL: every change above dropped --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(ps_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(ps_dlg)]" || pass "Esc: Settings closed (CANCEL)"
ps_open
V="$(ps_v PALETTE_STRIP_EDGE) $(ps_v PALETTE_CHIP_WIDTH) $(ps_v PALETTE_MAX_ROWS) $(ps_v PALETTE_SHOW_LOSPEC)"
[[ "$V" == "0 $QC_W $QC_R -1" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$V]"

# -- a change, then Enter = OK: saved --
if ps_box PALETTE_SHOW_LOSPEC; then
    ps_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(ps_v PALETTE_SHOW_LOSPEC)" == 0 ]] && pass "Lospec off again in the copy" || fail "show lospec '$(ps_v PALETTE_SHOW_LOSPEC)' (want 0)"
else fail "no PALETTE_SHOW_LOSPEC box (2nd time)"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(ps_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(ps_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
# (OK clears the pinned DISPLAY_SCALE override - Settings owns the scale - so the window may
#  rescale and the harness's clicks no longer land: the save is read from the cfg instead)
cfg_has() { local i; for i in 1 2 3 4 5 6 7 8 9 10; do tr -d '\r' < "$QA_CFG" | grep -q "$1" && return 0; sleep 0.2; done; return 1; }
cfg_has '^PALETTE_SHOW_LOSPEC=0' && pass "saved: PALETTE_SHOW_LOSPEC=0" || fail "saved: $(grep '^PALETTE_SHOW_LOSPEC' "$QA_CFG")"
cfg_has "^PALETTE_CHIP_WIDTH=$QC_W\$" && cfg_has "^PALETTE_MAX_ROWS=$QC_R\$" && pass "... and the cancelled CHIP WIDTH / MAX ROWS stayed $QC_W / $QC_R" || fail "saved: $(grep -E '^PALETTE_(CHIP_WIDTH|MAX_ROWS)=' "$QA_CFG" | tr '\n' ' ')"
