#!/bin/bash
# =============================================================================
# thedraw-window.sh - THEDRAW FONTS (GUI/TDF-BROWSER, TDFB_): FIND, SHOW, the list by keys,
# click and wheel, favorites, the settings change the picture, presets (save, take, replace,
# delete asks), CANCEL puts the settings back, a double-click uses the font, it opens on it.
# Dump: <dump>.artw (art-window-lib); ARTWX face row rows top zoom presets preset
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== THEDRAW FONTS ==="
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
td() { aw_read; read -r _ FACE ROW N TOP ZOOM PN PS <<< "$(grep -m1 '^ARTWX ' <<< "$AW")"; }
td_open() { rm -f "$AW_DUMPF"; aw_cmd "browse thedraw"; aw_wait THEDRAW_FONTS; td; }
td_view() { aw_box VIEW; snap_region $BX $BY $BW $BH "td-$1"; }
dk_begin
td_open; ALL=$N; is "$(aw_v SHOW)" A "opens on ALL"; (( N > 100 && FACE >= 0 )) && pass "$N fonts" || fail "fonts: $N, face $FACE"; screenshot "thedraw-window"

info "--- FIND, the keys, SHOW ---"
key Down; wait_for 0.3 "Down"; td; is "$ROW" 1 "Down, with the keyboard in FIND"; key Next; wait_for 0.3 "PgDn"; td; (( ROW > 5 )) && pass "PgDn ($ROW)" || fail "PgDn: $ROW"
key Up; wait_for 0.3 "Up"; R=$ROW; td; is "$ROW" $(( R - 1 )) "Up"
type_text "star"; wait_for 0.5 "typed"; td; (( N > 0 && N < ALL )) && pass "FIND star: $N" || fail "FIND: $N"; is "$(aw_v COUNT)" "$N OF $ALL" "it says how many"
aw_click SHOW_B; td; NB=$N; aw_click SHOW_C; td; NC=$N; aw_click SHOW_O; td; (( NB + NC + N > 0 && NB != NC )) && pass "SHOW: $NB / $NC / $N" || fail "SHOW: $NB / $NC / $N"
aw_type FIND "zzqqxx"; td; is "$N $(aw_err)" "0 NO FONT LIKE THAT" "nothing found: said, USE waits"; key Return; wait_for 0.3 "Enter"; aw_read; is "$AW_ON" 1 "Enter does nothing then"
aw_click SHOW_O; aw_box FIND; click $(( BX + 20 )) $(( BY + BH / 2 )); key ctrl+a; key BackSpace; wait_for 0.4 "empty"; td; NO=$N; (( NO > 1 )) && pass "$NO outline fonts" || fail "outline: $NO"

info "--- the settings change the picture ---"
td_view a; A="$SNAP_RESULT"; aw_type N_STYLE 6; td_view b; assert_regions_differ "$A" "$SNAP_RESULT" "OUTLINE 6"
B="$SNAP_RESULT"; aw_type N_SPACING 12; td_view c; assert_regions_differ "$B" "$SNAP_RESULT" "SPACING 12"
C="$SNAP_RESULT"; aw_type N_SCALE 50; td_view d; assert_regions_differ "$C" "$SNAP_RESULT" "SCALE 50"; is "$(aw_v SCALE)" 50 "SCALE"
D="$SNAP_RESULT"; aw_type SAMPLE "AB"; td_view e; assert_regions_differ "$D" "$SNAP_RESULT" "WORDS"; screenshot "thedraw-window-outline"

info "--- the list: click, wheel, favorites ---"
aw_click SHOW_A; aw_box FACES; click $(( BX + 40 )) $(( BY + 2 + 13 * 3 + 6 )); wait_for 0.4 "the 4th row"; td; is "$ROW" $(( TOP + 3 )) "a click takes a row"
scroll_down $(( BX + 40 )) $(( BY + 60 )); wait_for 0.3 "wheel"; T=$TOP; R=$ROW; td; is "$TOP $ROW" "$(( T + 3 )) $R" "the wheel scrolls it, the picked one stays"
FV="$(aw_v ISFAV)"; key F2; wait_for 0.3 "F2"; aw_read; [[ "$(aw_v ISFAV)" != "$FV" ]] && pass "F2: a favorite" || fail "F2: $(aw_v ISFAV)"; FAVF=$FACE
aw_click SHOW_F; td; is "$N $FACE" "1 $FAVF" "FAVORITES has it"; aw_click FAV; td; is "$N" 0 "not any more"; aw_click SHOW_A
aw_box FIND; click $(( BX + 20 )) $(( BY + BH / 2 )); wait_for 0.2 "FIND"; aw_read; FV="$(aw_v ISFAV)"; key F2; wait_for 0.3 "F2"; aw_read
[[ "$(aw_v ISFAV)" != "$FV" ]] && pass "F2 with the caret in FIND" || fail "F2 in FIND: $(aw_v ISFAV)"; key F2; wait_for 0.3 "F2"
aw_click ANYONE; td; pass "RANDOM: row $ROW"; F1=$FACE

info "--- presets ---"
P0=$PN; aw_type PNAME "qa one"; is "$(aw_v CANSAVE) $(aw_v HAVE)" "1 0" "a new name: SAVE"; aw_click PSAVE; td; is "$PN" $(( P0 + 1 )) "saved"; is "$(aw_v HAVE)" 1 "the same name: REPLACE"
aw_click RESET; is "$(aw_v SCALE) $(aw_v SPACING) $(aw_v STYLE)" "100 0 1" "RESET"; aw_click SHOW_O
aw_box PRESETS; click $(( BX + 30 )) $(( BY + 2 + (PN - 1) * 13 + 6 )); wait_for 0.5 "the preset"; td; is "$FACE $(aw_v SCALE) $(aw_v SPACING) $(aw_v STYLE) $(aw_v SHOW)" "$F1 50 12 6 A" "a click takes it: its font (out of the filter), its settings"; screenshot "thedraw-window-preset"
aw_click PDEL; wait_for 0.5 "asked"; screenshot "thedraw-window-delete"; key Escape; wait_for 0.5 "KEEP IT"; td; is "$PN" $(( P0 + 1 )) "DELETE asks: kept"
aw_click PDEL; wait_for 0.5 "asked"; key d; wait_for 0.5 "DELETE"; td; is "$PN" "$P0" "deleted"

info "--- CANCEL, a double-click, opened again ---"
key Escape; wait_for 0.5 "Esc"; aw_read; is "$AW_ON" 0 "Esc closes it"
td_open; is "$(aw_v SCALE) $(aw_v SPACING)" "100 0" "CANCEL: the settings as they were"
aw_type N_SPACING 3; aw_box FACES; X=$(( BX + 40 )); Y=$(( BY + 2 + 13 * 5 + 6 )); double_click $X $Y; wait_for 1.0 "two clicks"; aw_read; is "$AW_ON $AW_OK" "0 1" "a double-click uses it"
td_open; is "$ROW $(aw_v SPACING)" "5 3" "it opens on the font in use, with its settings"
aw_click RESET; key Return; wait_for 0.5 "Enter"; aw_read; is "$AW_ON $AW_OK" "0 1" "Enter uses it"
assert_no_crash
assert_window_exists
