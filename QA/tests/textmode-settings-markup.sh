#!/bin/bash
# =============================================================================
# textmode-settings-markup.sh — QA test: Settings > TEXTMODE drawn from markup
# (ASSETS/UI/settings-textmode.html + GUI/SETTINGS-UX):
#   - two editors (TEXTMODE_EDITORS): rows ED1 + ED2 show, ED3 hides (SETUXV
#     TEXTMODE ED<n>=1 / ""); a name typed into ED2's row goes into the list
#   - an editor's name left empty is refused: the field gets its name back
#   - ED1's X deletes it (ED2 moves up, its row hides)
#   - the colour rows: PETSCII FG swatch 5, ANSI BG KEEP (-1)
#   - CELLS PER ROW: the wheel -1, a middle-click DRAW's default
#   - Esc = CANCEL: the editors back; then 9PX toggled, Enter = OK: saved
#
# Dump: <dump>.settings (SETTAB, SETUXV TEXTMODE KEY=value, SETTMB key x y w h,
# SETTM author|group|bools|colours|editors).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_PETSCII_FG=-1 TEXTMODE_ANSI_BG=1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > TEXTMODE from markup (ASSETS/UI) ==="
su_init TEXTMODE 11
eds() { grep -m1 '^SETTM ' <<< "$S" | sed 's/^SETTM //' | cut -d'|' -f5-; }

draw_quit
draw_settle
DRAW_EXTRA_ARGS="--option TEXTMODE_EDITORS=ONE|/bin/true;TWO|/bin/false"; draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_9=$(cfgv TEXTMODE_9PX)

su_open
screenshot "textmode-settings-markup"
[[ "$SU_TAB" == 11 ]] && pass "the TEXTMODE tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
[[ "$(su_v ED1)|$(su_v ED2)|$(su_v ED3)|$(su_v ED1NAME)|$(su_v ED2PATH)" == "1|1||ONE|/bin/false" ]] && pass "two editors: rows ED1 + ED2 (ONE, /bin/false), ED3 hidden" || fail "editor rows: $(grep '^SETUXV TEXTMODE ED[123]' <<< "$S" | tr '\n' ' ')"
su_box ED3NAME && fail "ED3's row shows (no third editor)" || pass "... no ED3NAME box"

# -- a name typed into ED2's row --
su_type ED2NAME "SECOND"
[[ "$(eds)" == "ONE|/bin/true;SECOND|/bin/false" ]] && pass "ED2's name typed: the list has SECOND" || fail "editors [$(eds)]"

# -- a name left empty: refused, the field gets it back --
if su_show ED1NAME; then
    su_click $(( BX + BW - 8 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; key Tab; wait_for 0.6 "emptied"
    rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 )) $(( BY + 3 ))
    [[ "$(su_v ED1NAME)|$(eds)" == "ONE|ONE|/bin/true;SECOND|/bin/false" ]] && pass "an empty name refused: ED1 still ONE" || fail "after emptying: ED1NAME '$(su_v ED1NAME)' editors [$(eds)]"
else fail "no ED1NAME box"; fi

# -- X: ED1 goes, ED2 moves up --
if su_show ED1DEL; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(eds)|$(su_v ED1NAME)|$(su_v ED2)" == "SECOND|/bin/false|SECOND|" ]] && pass "ED1's X: deleted, SECOND is ED1 now, ED2 hidden" || fail "after X: editors [$(eds)] ED1NAME '$(su_v ED1NAME)' ED2 '$(su_v ED2)'"
else fail "no ED1DEL box"; fi
su_box ADD && pass "the ADD button (QA name ADD)" || fail "no ADD box"

# -- the colour rows --
if su_show PFG5; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v TEXTMODE_PETSCII_FG)" == 5 ]] && pass "PETSCII FG: swatch 5" || fail "PETSCII FG '$(su_v TEXTMODE_PETSCII_FG)' (want 5)"
else fail "no PFG5 box"; fi
if su_show ABGK; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$(su_v TEXTMODE_ANSI_BG)" == -1 ]] && pass "ANSI BG: KEEP (-1)" || fail "ANSI BG '$(su_v TEXTMODE_ANSI_BG)' (want -1)"
else fail "no ABGK box"; fi
screenshot "textmode-settings-markup-colors"

Q_CM=$(su_v CHARMAP_CELLS_PER_ROW)
su_wheel_middle CHARMAP_CELLS_PER_ROW down $(( Q_CM - 1 )) 16 "CELLS PER ROW"

# -- Esc = CANCEL --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
[[ "$(eds)|$(su_v TEXTMODE_PETSCII_FG)" == "ONE|/bin/true;TWO|/bin/false|-1" ]] && pass "opened again: the editors and colours as they were" || fail "after Esc: editors [$(eds)] PETSCII FG $(su_v TEXTMODE_PETSCII_FG)"

# -- 9PX toggled, then OK --
if su_show TEXTMODE_9PX; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    W9=$([[ "$Q_9" == TRUE || "$Q_9" == -1 ]] && echo 0 || echo -1)
    [[ "$(su_v TEXTMODE_9PX)" == "$W9" ]] && pass "9PX toggled in the copy ($W9)" || fail "9PX '$(su_v TEXTMODE_9PX)' (want $W9)"
else fail "no TEXTMODE_9PX box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
W9C=$([[ "$W9" == -1 ]] && echo TRUE || echo FALSE)
cfg_has "^TEXTMODE_9PX=$W9C" && pass "saved: TEXTMODE_9PX=$W9C" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^TEXTMODE_9PX')"
assert_no_crash
DRAW_EXTRA_ARGS=""
