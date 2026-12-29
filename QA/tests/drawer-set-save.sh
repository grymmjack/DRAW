#!/bin/bash
# =============================================================================
# drawer-set-save.sh - QA test: right-click a bin > SAVE DRAWER SET goes to the sets folder.
# It suggested the folder of the last picture: the set was saved, but it was in neither the
# menu's list of sets nor on the wheel (2026-12-29).
# Dump: DRAWERMI <x> <y> <label> (the rows of the open menu and of the sets beside it)
# QA-LAUNCH: self   (its own data folder, and a picture from another one)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== SAVE DRAWER SET ==="
DS="$DRAW_ROOT/QA/.drawer-set-$$"; mkdir -p "$DS/data" "$DS/pictures"
cp "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/ADVANCEDBAR/"*.png "$DS/pictures/" 2>/dev/null
PIC="$(/usr/bin/find "$DS/pictures" -name '*.png' | sort | head -1)"
export DRAW_DATA_DIR="$DS/data"; [[ "${QA_OS:-}" == Windows ]] && DRAW_DATA_DIR="$(cygpath -m "$DS/data")"
DRAW_EXTRA_ARGS="--option LAST_DIR_EXPORT_BRUSH=$DS/pictures $PIC"; draw_launch 15; DRAW_EXTRA_ARGS=""
row() { awk -v t="$1" '$1 == "DRAWERMI" && index(toupper($0), t) { print $2, $3; exit }' "$DK_DUMP"; }
bin() { read -r _ _ _ _ _ _ _ BX BY BW BH _ <<< "$(grep '^DRAWERL ' "$DK_DUMP")"; right_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "the bin's menu"; dk_settle; }

dk_begin
key F1; dk_settle; bin
read -r X Y <<< "$(row 'SAVE DRAWER SET')"
[[ -n "$X" ]] && pass "SAVE DRAWER SET is in the menu" || { fail "no SAVE DRAWER SET in the menu"; exit 0; }
click "$X" "$Y"; wait_for 1.2 "SAVE AS"; screenshot "save-set"
key ctrl+a; type_text "GARDEN"; wait_for 0.4 "typed"; key Return; wait_for 0.8 "the name"; key Return; wait_for 1.0 "saved"
[[ -s "$DS/data/DRAWER-SETS/GARDEN.dset" ]] && pass "the set is in the sets folder" || fail "not in the sets folder: $(/usr/bin/find "$DS" -name '*.dset' | tr '\n' ' ')"
bin; [[ -n "$(row GARDEN)" ]] && pass "and in the menu's list of sets" || fail "GARDEN is not in the list: $(grep '^DRAWERMI' "$DK_DUMP" | cut -d' ' -f4- | tr '\n' ',')"
key Escape; assert_no_crash
case "$DS" in "$DRAW_ROOT"/QA/.drawer-set-*) rm -rf "$DS" ;; esac
unset DRAW_DATA_DIR
