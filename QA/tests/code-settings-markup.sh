#!/bin/bash
# =============================================================================
# code-settings-markup.sh — QA test: Settings > CODE drawn from markup
# (ASSETS/UI/settings-code.html + GUI/SETTINGS-UX):
#   - the page shows the cfg's values (SETUXV CODE KEY=value)
#   - OPEN WITH (not a key: lit by CODE_EDITOR): SYSTEM empties the editor, its
#     note says YOUR SYSTEM'S TEXT EDITOR; an editor typed (QA-NO-SUCH-EDITOR) lights
#     none (-1) and its note says NOT FOUND
#   - a change after that (REFRESH: EVERY) keeps the typed editor (SETUX_push
#     sends only what the user changed - OPEN WITH's old value is not sent back)
#   - LIMIT (KB): 99999 typed, Tab: its limit 32767 in the field
#   - an empty COMPILER: the note under it says what DRAW found (or NOT FOUND)
#   - the VARS listing (DRAW's own: <!--#OPTIONS CODE_VARS-->) opens
#   - Esc = CANCEL: the changes dropped; then EMBED: MANUAL, Enter = OK: saved
#
# Dump: <dump>.settings (SETTAB, SETUXV CODE KEY=value, SETTMB key x y w h).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# (no CODE_* here: an --option is never saved - OK would not write CODE_EMBED)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > CODE from markup (ASSETS/UI) ==="
su_init CODE 12

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash
Q_ED=$(cfgv CODE_EDITOR); Q_SECS=$(cfgv CODE_REFRESH_SECS); Q_QB=$(cfgv CODE_QB64PE)
case "$(cfgv CODE_REFRESH)" in MANUAL|0) Q_REF=0 ;; EVERY|2) Q_REF=2 ;; *) Q_REF=1 ;; esac
[[ "$(cfgv CODE_EMBED)" == MANUAL ]] && Q_EMB=0 || Q_EMB=1

su_open
screenshot "code-settings-markup"
[[ "$SU_TAB" == 12 ]] && pass "the CODE tab (a click on its SETTAB box)" || fail "settings tab '$SU_TAB'"
[[ "$(su_v CODE_REFRESH) $(su_v CODE_EMBED) $(su_v CODE_REFRESH_SECS)|$(su_v CODE_EDITOR)" == "$Q_REF $Q_EMB $Q_SECS|$Q_ED" ]] && pass "the page shows the cfg's values (refresh $Q_REF, embed $Q_EMB, every $Q_SECS s)" || fail "values: $(grep '^SETUXV' <<< "$S" | tr '\n' ' ')"
N=$(su_v CODE_QB64PE_NOTE)
if [[ -z "$Q_QB" ]]; then
    [[ "$N" == "FOUND: "* || "$N" == "NOT FOUND"* ]] && pass "an empty COMPILER: the note under it [$N]" || fail "compiler note '$N'"
else
    [[ -z "$N" ]] && pass "a COMPILER set ($Q_QB): no note" || fail "compiler note '$N' (a compiler is set)"
fi

# -- OPEN WITH: SYSTEM (its first segment) --
if su_show CODE_OPEN_WITH; then
    su_click $(( BX + 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v CODE_OPEN_WITH)|$(su_v CODE_EDITOR)|$(su_v CODE_EDITOR_NOTE)" == "0||YOUR SYSTEM'S TEXT EDITOR" ]] && pass "OPEN WITH: SYSTEM - no editor, YOUR SYSTEM'S TEXT EDITOR" || fail "after SYSTEM: with '$(su_v CODE_OPEN_WITH)' editor '$(su_v CODE_EDITOR)' note '$(su_v CODE_EDITOR_NOTE)'"
else fail "no CODE_OPEN_WITH box"; fi

# -- an editor typed: OPEN WITH lights none --
su_type CODE_EDITOR "QA-NO-SUCH-EDITOR"
[[ "$(su_v CODE_EDITOR)|$(su_v CODE_OPEN_WITH)|$(su_v CODE_EDITOR_NOTE)" == "QA-NO-SUCH-EDITOR|-1|NOT FOUND ON THIS COMPUTER" ]] && pass "an editor typed: OPEN WITH none (-1), NOT FOUND" || fail "after typing: editor '$(su_v CODE_EDITOR)' with '$(su_v CODE_OPEN_WITH)' note '$(su_v CODE_EDITOR_NOTE)'"

# -- another change keeps it (OPEN WITH's stale SYSTEM is not pushed back) --
if su_show CODE_REFRESH up; then
    su_click $(( BX + BW - 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v CODE_REFRESH)|$(su_v CODE_EDITOR)" == "2|QA-NO-SUCH-EDITOR" ]] && pass "REFRESH: EVERY - and the typed editor kept" || fail "after EVERY: refresh '$(su_v CODE_REFRESH)' editor '$(su_v CODE_EDITOR)'"
else fail "no CODE_REFRESH box"; fi

# -- LIMIT (KB): 99999 -> 32767 --
if su_show CODE_EMBED_KB; then
    su_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    key ctrl+a; key BackSpace; type_text "99999"; key Tab; wait_for 0.8 "typed"
    rm -f "$SU_DUMPF.settings"; su_again $(( BX + 3 )) $(( BY + 3 ))
    [[ "$(su_v CODE_EMBED_KB)" == 32767 ]] && pass "LIMIT (KB): 99999 typed, Tab: 32767 (the limit)" || fail "KB '$(su_v CODE_EMBED_KB)' (want 32767)"
else fail "no CODE_EMBED_KB box"; fi

# -- the VARS listing: its summary opens it (taller: the page grows) --
if su_show VARS; then
    H0=$(grep -m1 '^SETUXH ' <<< "$S" | cut -d' ' -f2); su_click $(( BX + 20 )) $(( BY + 6 ))
    H1=$(grep -m1 '^SETUXH ' <<< "$S" | cut -d' ' -f2)
    (( ${H1:-0} > ${H0:-0} + 200 )) && pass "VARS opens: the listing (the page $H0 -> $H1 px)" || fail "VARS did not open (the page $H0 -> $H1 px)"
    for _ in 1 2 3 4 5 6; do su_wheel down $(( BX + 20 )) $(( BY + 6 )); done
    screenshot "code-settings-markup-vars"
else fail "no VARS box [$(grep "^SETTMB\|^SETTINGS \|^SETCLIP\|^SETUXH" <<< "$S" | tr "\n" " ")]"; fi

# -- Esc = CANCEL --
park_mouse; key Escape; wait_for 1.0 "cancel"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(su_dlg)]" || pass "Esc: Settings closed (CANCEL)"
su_open
[[ "$(su_v CODE_REFRESH)|$(su_v CODE_EDITOR)" == "$Q_REF|$Q_ED" ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: refresh '$(su_v CODE_REFRESH)' editor '$(su_v CODE_EDITOR)'"

# -- EMBED: MANUAL, then OK --
if su_show CODE_EMBED; then
    su_click $(( BX + 6 )) $(( BY + BH / 2 ))
    [[ "$(su_v CODE_EMBED)" == 0 ]] && pass "EMBED: MANUAL in the copy" || fail "embed '$(su_v CODE_EMBED)' (want 0)"
else fail "no CODE_EMBED box"; fi
park_mouse; key Return; wait_for 1.5 "OK"
[[ "$(su_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(su_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
cfg_has "^CODE_EMBED=MANUAL" && pass "saved: CODE_EMBED=MANUAL" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^CODE_EMBED=')"
assert_no_crash
