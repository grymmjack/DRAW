#!/bin/bash
# =============================================================================
# controls-edit.sh - QA test: CUSTOMIZE CONTROLS (GUI/CONTROLS, CTLW_): a key is set right in its
#   row, a taken one asks SWAP / TAKE IT / ANOTHER KEY, NONE, a double-click brings DRAW's own back,
#   FIND by name and by key, BY KEY, ONLY CHANGED, categories, a mouse button and the wheel, a
#   preset, RESET ALL; CANCEL takes everything back, OK writes DRAW.bindings and the key works.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-OS: !windows   # QA_CONFIG_DIR, the scratch config folder, is made on Linux + macOS only
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== CUSTOMIZE CONTROLS ==="
if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR)"; exit 0; fi
dk_begin
CT="$DK_DUMP.ctl"; BF="$QA_CONFIG_DIR/DRAW.bindings"
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: [$1], not [$2]"; }
ct_tool() { grep -m1 '^VIEW ' "$DK_DUMP" | cut -d' ' -f5; }
ct_open() { rm -f "$CT"; park_mouse; key question; wait_for 0.6 "palette"; type_text "customize controls"; wait_for 0.4 "filter"; key Return; wait_for 0.8 "CUSTOMIZE CONTROLS"; ct_w; is "$W_ON" 1 "the window is open"; }
ct_w() { read -r _ W_ON W_SHOWN W_ALL W_CH W_GRAB W_CAT <<< "$(grep -m1 '^CTLW ' "$CT")"; HINT="$(sed -n 's/^CTLH //p' "$CT")"; }
ct_box() { read -r _ _ X Y W H <<< "$(grep -m1 "^CTLB $1 " "$CT")"; [[ -n "$H" ]]; }
ct_click() { ct_box "$1" || { fail "no $1"; return 1; }; click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.3 "$1"; ct_w; }
ct_row() { IFS='|' read -r R_N R_NAME R_KEY R_BOX R_NBOX <<< "$(grep -m1 "^CTLR [0-9]*|$1|" "$CT" | cut -d' ' -f2-)"; [[ -n "$R_N" ]]; } # NAME
ct_set() { ct_row "$1" || { fail "no row $1"; return 1; }; read -r X Y W H <<< "$R_BOX"; click $(( X + 6 )) $(( Y + H / 2 )); wait_for 0.3 "the key box of $1"; ct_w; }
ct_find() { ct_box FIND; click $(( X + 20 )) $(( Y + H / 2 )); wait_for 0.2 "FIND"; key ctrl+a; key BackSpace; [[ -n "$1" ]] && type_text "$1"; wait_for 0.4 "found"; ct_w; }
ct_key() { ct_row "$1"; echo "$R_KEY"; }
[[ -f "$BF" ]] && fail "a DRAW.bindings from before: $BF"

ct_open; ALL=$W_ALL; is "$W_SHOWN" "$W_ALL" "all of them"; (( ALL > 250 )) && pass "$ALL bindings" || fail "only $ALL bindings"
screenshot "controls-all"
ct_box ROWS; B=$(( Y + H )); ct_box OK; (( B <= Y )) && pass "the list ends above the buttons" || fail "the list ($B) reaches under OK ($Y)"
info "--- a new key, right in the row ---"
type_text "slice tool"; wait_for 0.4 "found"; ct_w; ct_row "SLICE TOOL" || fail "no SLICE TOOL"; WAS="$R_KEY"
ct_set "SLICE TOOL"; is "$W_GRAB" "$R_N" "its box waits for a key"; key ctrl+alt+j; wait_for 0.4 "pressed"; ct_w
is "$(ct_key "SLICE TOOL")" "CTRL+ALT+J" "the row has it (was $WAS)"; is "$W_CH" 1 "1 changed"
[[ -f "$BF" ]] && fail "written before OK" || pass "nothing is written before OK"
info "--- a taken one ---"
ct_set "SLICE TOOL"; key alt+w; wait_for 0.4 "Alt+W"; ct_w; ct_box SWAP && ct_box TAKE && ct_box OTHERKEY && pass "the row asks: $HINT" || fail "no SWAP / TAKE IT / ANOTHER KEY"
screenshot "controls-clash"
is "$(ct_key "SLICE TOOL")" "CTRL+ALT+J" "nothing happened yet"
ct_click SWAP; is "$(ct_key "SLICE TOOL")" "ALT+W" "SWAP: this one has it"; ct_find "warp tool"; is "$(ct_key "WARP TOOL")" "CTRL+ALT+J" "... and the other one this one's"
ct_set "WARP TOOL"; key alt+w; wait_for 0.4 "Alt+W"; ct_click TAKE; is "$(ct_key "WARP TOOL")" "ALT+W" "TAKE IT"; ct_find "slice tool"; is "$(ct_key "SLICE TOOL")" "(UNBOUND)" "... the other one has none"
info "--- back to DRAW's own ---"
ct_row "SLICE TOOL"; read -r X Y W H <<< "$R_NBOX"; double_click $(( X + 10 )) $(( Y + H / 2 )); wait_for 0.4 "twice"; ct_w
is "$(ct_key "SLICE TOOL")" "$WAS" "a double-click on the name"; is "$W_CH" 0 "nothing changed any more"
info "--- Esc and NONE ---"
ct_set "SLICE TOOL"; key Escape; wait_for 0.3 "Esc"; ct_w; is "$W_ON $W_GRAB $(ct_key "SLICE TOOL")" "1 0 $WAS" "Esc leaves the key as it is"
ct_set "SLICE TOOL"; ct_row "SLICE TOOL"; read -r X Y W H <<< "$R_BOX"; ct_box FIND; ct_none() { read -r X Y W H <<< "$(grep -m1 "^CTLX " "$CT" | cut -d' ' -f2-)"; click $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.3 "NONE"; ct_w; }; ct_none
is "$(ct_key "SLICE TOOL")" "(UNBOUND)" "NONE"
info "--- FIND, BY KEY, ONLY CHANGED, a category ---"
ct_find "ctrl+z"; ct_row "UNDO" && pass "FIND takes a key as it is written: $R_NAME $R_KEY ($W_SHOWN)" || fail "ctrl+z did not find UNDO"
ct_find ""; ct_click BYKEY; key ctrl+l; wait_for 0.4 "Ctrl+L"; ct_w; (( W_SHOWN > 0 && W_SHOWN < 6 )) && pass "BY KEY: $HINT" || fail "BY KEY showed $W_SHOWN: $HINT"
ct_click BYKEY; key ctrl+alt+9; wait_for 0.4 "a free one"; ct_w; is "$W_SHOWN" 0 "a free key: $HINT"
ct_find ""; ct_click ONLY; is "$W_SHOWN" "$W_CH" "ONLY CHANGED"; ct_click ONLY; ct_click C5; (( W_SHOWN > 5 && W_SHOWN < ALL )) && pass "a category: $W_SHOWN" || fail "TOOLS shows $W_SHOWN"; ct_click C0
info "--- a mouse button, the wheel ---"
ct_find "background color"; ct_row "PAINT WITH BACKGROUND COLOR"; M="$R_NAME"; MK="$R_KEY"; ct_set "$M"; ct_row "$M"; read -r X Y W H <<< "$R_BOX"; right_click $(( X + 6 )) $(( Y + H / 2 )); wait_for 0.4 "right button"; ct_w; is "$(ct_key "$M") $W_GRAB" "RIGHT BUTTON 0" "$M: the right button (was $MK)"
ct_find "wheel up"; R="$(grep -m1 '^CTLR ' "$CT")"; if [[ -n "$R" ]]; then IFS='|' read -r _ M MK _ <<< "$R"; ct_set "$M"; ct_row "$M"; read -r X Y W H <<< "$R_BOX"; scroll_down $(( X + 6 )) $(( Y + H / 2 )); wait_for 0.4 "wheel"; ct_w; is "$W_GRAB" 0 "$M: the wheel was taken"; fi
info "--- a preset, RESET ALL, CANCEL ---"
ct_find ""; ct_box PRESET; click $(( X + 10 )) $(( Y + H / 2 )); wait_for 0.4 "the list"; key Down; key Down; key Down; key Return; wait_for 0.6 "ASEPRITE"; ct_w; (( W_CH > 5 )) && pass "a preset: $HINT" || fail "the preset changed $W_CH: $HINT"
screenshot "controls-preset"
ct_click RESETALL; is "$W_CH" 0 "RESET ALL"; ct_find "slice tool"; ct_set "SLICE TOOL"; key ctrl+alt+j; wait_for 0.4 "pressed"; ct_click CANCEL; ct_w; is "$W_ON" 0 "CANCEL closes it"
[[ -f "$BF" ]] && fail "CANCEL wrote DRAW.bindings" || pass "CANCEL wrote nothing"
ct_open; is "$W_CH" 0 "every key is as it was"
info "--- OK ---"
type_text "slice tool"; wait_for 0.4 "found"; ct_set "SLICE TOOL"; key ctrl+alt+j; wait_for 0.4 "pressed"; ct_click OK; ct_w; is "$W_ON" 0 "OK closes it"
[[ -s "$BF" ]] && pass "DRAW.bindings: $(grep -vc '^#' "$BF") row" || fail "OK wrote no DRAW.bindings ($BF)"
dk_park; key b; wait_for 0.3 "Brush"; dk_settle; T0="$(ct_tool)"; key ctrl+alt+j; wait_for 0.5 "the new key"; dk_settle; T1="$(ct_tool)"
[[ "$T0" != "$T1" ]] && pass "the new key picks the Slice tool ($T0 -> $T1)" || fail "Ctrl+Alt+J did nothing ($T1)"
ct_open; ct_click RESETALL; ct_click OK; [[ -f "$BF" ]] && fail "RESET ALL + OK left DRAW.bindings" || pass "RESET ALL + OK: the file is gone"
assert_no_crash
